// Real-git behaviour of the shipped Claude Code Stop hook (item 87): it runs
// scripts/verify on a changed tree and keeps Claude working when a check fails.
import { describe, it, expect, beforeEach, afterEach } from 'vitest';
import { spawnSync } from 'child_process';
import { fileURLToPath } from 'url';
import os from 'os';
import path from 'path';
import fs from 'fs-extra';

const REPO_ROOT = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const PROFILES = ['generic', 'golang', 'laravel', 'node', 'python'];
const hookOf = (profile) => path.join(REPO_ROOT, 'templates', profile, '.claude', 'hooks', 'stop-verify.sh');

let repo;
let runs;

const git = (args) => spawnSync('git', args, { cwd: repo, encoding: 'utf-8' });
const write = (rel, content) => fs.outputFileSync(path.join(repo, rel), content);
const runCount = () => (fs.existsSync(runs) ? fs.readFileSync(runs, 'utf8').length : 0);

// Counts runs in a file outside the repository, so counting changes no tree.
const verifyExiting = (code, output = '') =>
  `printf x >> "$AIS_RUNS"\nprintf '%s\\n' '${output}'\nexit ${code}\n`;

const runHook = (payload = { hook_event_name: 'Stop', stop_hook_active: false }, env = {}) => {
  const result = spawnSync('bash', [hookOf('node')], {
    cwd: repo,
    input: JSON.stringify(payload),
    encoding: 'utf-8',
    env: { ...process.env, AIS_RUNS: runs, ...env },
  });
  return { status: result.status, stdout: result.stdout.trim() };
};

beforeEach(() => {
  repo = fs.mkdtempSync(path.join(os.tmpdir(), 'stop-verify-'));
  runs = path.join(fs.mkdtempSync(path.join(os.tmpdir(), 'stop-verify-runs-')), 'runs');
  git(['init', '-q', '-b', 'feature/stop-fixture']);
  git(['config', 'user.email', 'fixture@example.invalid']);
  git(['config', 'user.name', 'fixture']);
  write('README.md', 'fixture\n');
});

afterEach(() => {
  fs.removeSync(repo);
  fs.removeSync(path.dirname(runs));
});

const commitAll = () => {
  git(['add', '-A']);
  git(['commit', '-q', '--no-verify', '-m', 'chore: fixture']);
};

describe('stop-verify hook: shipping', () => {
  it('is byte-identical across all five profiles', () => {
    const node = fs.readFileSync(hookOf('node'));
    for (const profile of PROFILES) expect(fs.readFileSync(hookOf(profile)).equals(node), profile).toBe(true);
  });

  it('is wired into Stop in every profile settings.json', () => {
    for (const profile of PROFILES) {
      const settings = fs.readJsonSync(path.join(REPO_ROOT, 'templates', profile, '.claude', 'settings.json'));
      const commands = settings.hooks.Stop.flatMap((group) => group.hooks.map((hook) => hook.command));
      expect(commands.some((command) => command.includes('.claude/hooks/stop-verify.sh')), profile).toBe(true);
    }
  });
});

describe('stop-verify hook: behaviour', { timeout: 60_000 }, () => {
  it('does nothing without scripts/verify', () => {
    write('src.txt', 'changed\n');
    expect(runHook()).toEqual({ status: 0, stdout: '' });
  });

  it('does not run verify on a clean tree', () => {
    write('scripts/verify', verifyExiting(1));
    commitAll();
    expect(runHook()).toEqual({ status: 0, stdout: '' });
    expect(runCount()).toBe(0);
  });

  it('blocks with the failing output as valid JSON, even when it holds quotes and "No such file"', () => {
    write('scripts/verify', verifyExiting(3, 'cat: "a\\\\b": No such file or directory'));
    const { status, stdout } = runHook();
    expect(status).toBe(0);
    const decision = JSON.parse(stdout);
    expect(decision.decision).toBe('block');
    expect(decision.reason).toContain('scripts/verify failed (exit 3)');
    expect(decision.reason).toContain('cat: "a\\\\b": No such file or directory');
  });

  it('never blocks when Claude is already continuing because of a stop hook', () => {
    write('scripts/verify', verifyExiting(1));
    expect(runHook({ hook_event_name: 'Stop', stop_hook_active: true })).toEqual({ status: 0, stdout: '' });
    expect(runCount()).toBe(0);
  });

  it('skips the run while the tree is unchanged since a pass, and reruns after an edit', () => {
    write('scripts/verify', verifyExiting(0));
    write('src.txt', 'one\n');
    expect(runHook().stdout).toBe('');
    expect(runHook().stdout).toBe('');
    expect(runCount()).toBe(1);
    write('src.txt', 'two\n');
    runHook();
    expect(runCount()).toBe(2);
  });

  it('reruns after a failure instead of caching it', () => {
    write('scripts/verify', verifyExiting(1));
    runHook();
    runHook();
    expect(runCount()).toBe(2);
  });

  it.each([
    [2, 'not configured'],
    [127, 'not installed'],
  ])('warns without blocking when verify exits %i', (code, text) => {
    write('scripts/verify', verifyExiting(code));
    const message = JSON.parse(runHook().stdout);
    expect(message.decision).toBeUndefined();
    expect(message.systemMessage).toContain(text);
  });

  it('is disabled by ECC_STOP_VERIFY_DISABLED=1', () => {
    write('scripts/verify', verifyExiting(1));
    expect(runHook(undefined, { ECC_STOP_VERIFY_DISABLED: '1' })).toEqual({ status: 0, stdout: '' });
  });
});
