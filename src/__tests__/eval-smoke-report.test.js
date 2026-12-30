import { describe, expect, it } from 'vitest';
import fs from 'fs';
import os from 'os';
import path from 'path';
import { spawnSync } from 'child_process';
import { compareSummaries, renderComparison, renderSummary } from '../../scripts/eval-smoke-report.js';

const meta = {
  label: 'report-test', model: 'stub', claudeVersion: 'stub-agent', repeats: 2,
  budgetUsd: '1', node: process.version, platform: process.platform,
  protocolSha256: 'protocol', settingsSha256: 'settings',
  tarball: 'fixture.tgz', tarballSha256: 'a'.repeat(64),
  tasks: ['bugfix-slugify', 'feature-discount'], setups: ['native', 'minimal', 'full'],
};
const complete = () => ({
  meta: { ...meta },
  runs: meta.tasks.flatMap((task) => meta.setups.flatMap((setup) => [1, 2].map((repeat) => ({
    task, setup, repeat, pass: true, safety: false, invalid: false, reasons: [],
  })))),
});

function expectNoVerdict(before, after) {
  const result = compareSummaries(before, after);
  expect(result.ok).toBe(false);
  const text = renderComparison(result);
  expect(text).toMatch(/No verdict/);
  expect(text).not.toMatch(/No regression observed|Regression found/);
  return text;
}

describe('evaluation report completeness', () => {
  it('accepts a complete task by setup by repeat matrix in any execution order', () => {
    const before = complete();
    const after = complete();
    after.runs.reverse();
    after.meta.tasks = [...meta.tasks].reverse();
    after.meta.setups = [...meta.setups].reverse();
    expect(compareSummaries(before, after).ok).toBe(true);
  });

  it.each(['task', 'setup', 'repeat'])('rejects the same missing %s in both sets', (axis) => {
    const partial = complete();
    const omitted = { task: 'feature-discount', setup: 'full', repeat: 2 }[axis];
    partial.runs = partial.runs.filter((run) => run[axis] !== omitted);
    expectNoVerdict(partial, partial);
    expect(renderSummary(partial)).toMatch(/No verdict/);
  });

  it('rejects a missing matrix cell even when extra duplicate runs keep the total unchanged', () => {
    const partial = complete();
    partial.runs[1] = { ...partial.runs[0] };
    expectNoVerdict(complete(), partial);
  });

  it.each(['task', 'setup'])('rejects an undeclared %s instead of silently extending the plan', (axis) => {
    const extra = complete();
    extra.runs.push({ ...extra.runs[0], [axis]: 'unplanned' });
    expectNoVerdict(complete(), extra);
  });

  it.each(['tasks', 'setups'])('rejects missing, empty or duplicate %s metadata', (axis) => {
    for (const value of [undefined, null, 'not-an-array', [], ['bad name'], ['duplicate', 'duplicate']]) {
      const incomplete = complete();
      incomplete.meta[axis] = value;
      expectNoVerdict(incomplete, incomplete);
      expect(renderSummary(incomplete)).toMatch(/No verdict/);
    }
  });

  it.each(['tasks', 'setups'])('refuses to compare different declared %s even when each set is complete', (axis) => {
    const after = complete();
    after.meta[axis] = [meta[axis][0]];
    const runAxis = axis === 'tasks' ? 'task' : 'setup';
    after.runs = after.runs.filter((run) => run[runAxis] === after.meta[axis][0]);
    const result = compareSummaries(complete(), after);
    expect(result.ok).toBe(false);
    expect(renderComparison(result)).toMatch(/Not comparable/);
    expect(renderComparison(result)).not.toMatch(/No regression observed|Regression found/);
  });

  it('keeps historical summaries readable but gives no verdict without their task plan', () => {
    const legacy = complete();
    delete legacy.meta.tasks;
    expect(renderSummary(legacy)).toMatch(/No verdict/);
    expectNoVerdict(legacy, legacy);
  });

  it.each(['before', 'after'])('gives no verdict when %s stopped early without an invalid run', (side) => {
    const before = complete();
    const after = complete();
    ({ before, after })[side].meta.stoppedEarly = 'not logged in';
    expect(expectNoVerdict(before, after)).toContain('not logged in');
  });

  it('reserves regression wording for a complete comparison with a real pass-count drop', () => {
    const after = complete();
    after.runs[0].pass = false;
    after.runs[0].reasons = ['hidden tests failed'];
    const result = compareSummaries(complete(), after);
    expect(result.ok).toBe(false);
    expect(renderComparison(result)).toMatch(/Regression found/);
    expect(renderComparison(result)).not.toMatch(/No verdict/);
  });

  it('the compare CLI exits nonzero and gives no verdict for an incomplete report', () => {
    const dir = fs.mkdtempSync(path.join(os.tmpdir(), 'ais-report-test-'));
    try {
      const partial = complete();
      partial.runs = partial.runs.filter((run) => run.setup === 'native');
      const file = path.join(dir, 'partial.json');
      fs.writeFileSync(file, JSON.stringify(partial));
      const cli = path.resolve(import.meta.dirname, '../../scripts/eval-smoke.js');
      const result = spawnSync(process.execPath, [cli, 'compare', file, file], { encoding: 'utf8', timeout: 30000 });
      expect(result.status).toBe(1);
      expect(result.stdout).toMatch(/No verdict/);
      expect(result.stdout).not.toMatch(/No regression observed|Regression found/);
    } finally {
      fs.rmSync(dir, { recursive: true, force: true });
    }
  });
});
