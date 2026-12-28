import { describe, it, expect, afterEach } from 'vitest';
import { mkdtempSync, mkdirSync, writeFileSync, copyFileSync, rmSync, readFileSync } from 'node:fs';
import path from 'node:path';
import os from 'node:os';
import { spawnSync } from 'node:child_process';
import { buildFilePlan } from '../cli/core/file-plan.js';
import { classifyPath } from '../cli/core/ownership.js';
import { templatePath, SUPPORTED_PROFILES } from '../cli/core/paths.js';
import { checkVerifyScript, VERIFY_REL } from '../cli/core/verify-script.js';

const dirs = [];
function tempDir() {
  const dir = mkdtempSync(path.join(os.tmpdir(), 'ais-verify-'));
  dirs.push(dir);
  return dir;
}
afterEach(() => {
  while (dirs.length) rmSync(dirs.pop(), { recursive: true, force: true });
});

const verifySource = (profile) => path.join(templatePath(profile), 'scripts', 'verify');

describe('scripts/verify shipping', () => {
  it.each(SUPPORTED_PROFILES)('create puts %s scripts/verify at the root and no other script', async (profile) => {
    const plan = await buildFilePlan(templatePath(profile), tempDir());
    const scripts = plan.copy.map((f) => f.rel).filter((rel) => rel.startsWith('scripts/'));
    expect(scripts).toEqual([VERIFY_REL]);
  });

  it.each(SUPPORTED_PROFILES)('init never adds %s scripts/verify to an existing repository', async (profile) => {
    const plan = await buildFilePlan(templatePath(profile), tempDir(), { existingTarget: true });
    const written = [...plan.copy, ...plan.skipProtected].map((f) => f.rel);
    expect(written.filter((rel) => rel.endsWith('scripts/verify'))).toEqual([]);
  });

  it('init leaves an existing scripts/verify out of its plan', async () => {
    const target = tempDir();
    mkdirSync(path.join(target, 'scripts'));
    writeFileSync(path.join(target, VERIFY_REL), 'make check\n');
    const plan = await buildFilePlan(templatePath('node'), target, { existingTarget: true });
    expect([...plan.copy, ...plan.skipProtected].map((f) => f.rel)).not.toContain(VERIFY_REL);
  });

  it('update classifies scripts/verify as seeded: added if rendered and missing, never replaced', () => {
    for (const installMode of ['create', 'init', 'unknown']) {
      expect(classifyPath(VERIFY_REL, { installMode, recorded: false })).toBe('seeded');
    }
  });

  it.each([
    ['generic', null],
    ['node', 'actions/setup-node@v4'],
    ['python', 'actions/setup-python@v5'],
    ['golang', 'actions/setup-go@v5'],
    ['laravel', 'shivammathur/setup-php@v2'],
  ])('ships %s CI for scripts/verify inert under .ai-scaffold/ci/', async (profile, setup) => {
    const plan = await buildFilePlan(templatePath(profile), tempDir());
    const rels = plan.copy.map((f) => f.rel);
    expect(rels).toContain('.ai-scaffold/ci/verify.yml');
    expect(rels.filter((rel) => rel.startsWith('.github/workflows/'))).toEqual([]);
    const workflow = readFileSync(path.join(templatePath(profile), 'ci', 'verify.yml'), 'utf8');
    expect(workflow).toContain('- run: bash scripts/verify\n');
    for (const other of ['setup-node', 'setup-python', 'setup-go', 'setup-php']) {
      expect(workflow.includes(other)).toBe(Boolean(setup?.includes(other)));
    }
  });

  it('ships the stack command for each profile', () => {
    const expected = {
      node: 'run npm test',
      python: 'run pytest',
      golang: 'run go test ./...',
      laravel: 'run vendor/bin/phpunit',
      generic: 'exit 2',
    };
    for (const [profile, line] of Object.entries(expected)) {
      expect(readFileSync(verifySource(profile), 'utf8')).toContain(`\n${line}\n`);
    }
  });
});

// Runs a shipped script in a scratch project. With `tools`, PATH holds only
// wrappers for bash, dirname and those tools, so anything else is missing.
const ISOLATED_RUN = `set -e
mkdir .testbin
B=$(command -v bash)
for t in bash dirname $TOOLS; do
  p=$(command -v "$t") || continue
  printf '#!%s\nexec "%s" "$@"\n' "$B" "$p" > ".testbin/$t"
  chmod +x ".testbin/$t"
done
PATH="$PWD/.testbin" exec bash scripts/verify`;

function runVerify(profile, setup, tools) {
  const project = tempDir();
  mkdirSync(path.join(project, 'scripts'));
  copyFileSync(verifySource(profile), path.join(project, VERIFY_REL));
  setup?.(project);
  const args = tools ? ['-c', ISOLATED_RUN] : [VERIFY_REL];
  return spawnSync('bash', args, {
    cwd: project,
    encoding: 'utf8',
    env: { ...process.env, TOOLS: (tools ?? []).join(' ') },
  });
}

// npm starts slowly when the whole suite runs in parallel.
const NPM_TIMEOUT_MS = 30_000;
const hasNode = spawnSync('bash', ['-c', 'command -v npm'], { encoding: 'utf8' }).status === 0;

describe('scripts/verify exit codes', () => {
  it('generic exits 2 until configured', () => {
    const result = runVerify('generic', null, []);
    expect(result.status).toBe(2);
    expect(result.stderr).toContain('no checks configured');
  });

  it('exits 127 and names the tool when it is not installed', () => {
    const result = runVerify('python', null, []);
    expect(result.status).toBe(127);
    expect(result.stderr).toContain("'pytest' is not installed");
  });

  it('laravel exits 127 before composer install', () => {
    const result = runVerify('laravel', null, ['php']);
    expect(result.status).toBe(127);
  });

  it.skipIf(!hasNode)('node passes when the tests pass', () => {
    const result = runVerify('node', (dir) => {
      writeFileSync(path.join(dir, 'package.json'), JSON.stringify({ scripts: { test: 'node -e ""' } }));
    });
    expect(result.status).toBe(0);
  }, NPM_TIMEOUT_MS);

  it.skipIf(!hasNode)('node exits 1 when a test fails, whatever its own code', () => {
    const result = runVerify('node', (dir) => {
      writeFileSync(path.join(dir, 'package.json'), JSON.stringify({ scripts: { test: 'node -e "process.exit(2)"' } }));
    });
    expect(result.status).toBe(1);
  }, NPM_TIMEOUT_MS);
});

describe('ais doctor scripts/verify check', () => {
  it('fails when the script is missing', async () => {
    const check = await checkVerifyScript(tempDir());
    expect(check.passed).toBe(false);
    expect(check.message).toContain('ais create');
  });

  it('fails while the generic default is unconfigured', async () => {
    const target = tempDir();
    mkdirSync(path.join(target, 'scripts'));
    copyFileSync(verifySource('generic'), path.join(target, VERIFY_REL));
    const check = await checkVerifyScript(target);
    expect(check.passed).toBe(false);
    expect(check.message).toContain('not configured');
  });

  it('passes for a configured script', async () => {
    const target = tempDir();
    mkdirSync(path.join(target, 'scripts'));
    copyFileSync(verifySource('node'), path.join(target, VERIFY_REL));
    expect((await checkVerifyScript(target)).passed).toBe(true);
  });

  it('reports an unreadable path instead of throwing', async () => {
    const target = tempDir();
    mkdirSync(path.join(target, VERIFY_REL), { recursive: true });
    const check = await checkVerifyScript(target);
    expect(check.passed).toBe(false);
    expect(check.message).toContain('could not be read');
  });
});
