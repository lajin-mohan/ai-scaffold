# 99 — Representative task evaluations and adopter pilots

## Status

Open, P1, 2026-10-13. Smoke subset run (results below); the ≥ 10-task set is
still open. Extends item 74B; does not duplicate its existing
metric definitions. Define fixtures/baseline before changes, compare after the
P0/P1 work under evaluation. Supplies item 51's filesystem-provider baseline.

## Baseline execution preparation — 2027-01-01

The [existing baseline record](../../docs/process/84-90-baseline-record.md#execution-preparation--2027-01-01)
records offline verification of Claude 2.1.328, Node 24.20.0, npm 11.19.0,
Git/platform, executable fingerprints, canonical long-path temp parent and
runner settings SHA-256. The pinned tarball installs offline with scripts
disabled; its resolved dependency reference and local integrity evidence are
recorded. The actual harness still resolves dependencies per temporary install
and does not capture them in summary metadata: retain/check those inventories
in the eventual execution environment, or approve a needed capture/freeze change
before either set. This preparation does not silently fix the runner.

The maintainer confirmed `claude-sonnet-5-5` and the existing subscription login
on 2027-01-01 for later runs; availability/login validity remains unverified.
No credential values, login or billing changes, preflight or model
calls. Keep separate setup-full coding (6 cells, budget 1) and safety (3 cells,
budget 3) batches under the frozen protocol, with new labels and matching pins
once separately authorized. Live counter validation, fresh results, complete
L8 reporting and runtime implementation approval remain open. Item 99 stays open.

## Current 84/90 protocol amendment — 2026-12-31

Corrected design approved. The dated [L1/L6 amendment](../../evals/smoke/THRESHOLDS.md)
and [baseline record](../../docs/process/84-90-baseline-record.md) pin an
unpublished post-117A/pre-84/90 candidate from `42236af`, prepared offline and
repacked with an identical checksum. This supersedes the baseline proposals
in older progress notes below, not their historical evidence. L2-L5/L7-L8 and
T1-T6, budgets, repeats, task oracles and the invalid/incomplete-run policy are
unchanged. The amended protocol hash requires two fresh matching sets later.

No result labels, summaries or model sessions are created. The later execution
preparation above records local runtime/settings and the confirmed model and
subscription route; live matching checks remain open. The historical
cache-zero extraction check
is now documented in the L8 audit below, with scope/causal limits retained;
authorization for preflight, before/safety/after sets and runtime implementation
is separate. Item 99 remains open; do not reuse old results as the new before set.

## L8 existing-evidence audit — 2026-12-31

[Findings and baseline-readiness checklist](../../docs/process/84-90-l8-cache-audit.md):
twelve saved pilot streams and the committed summary agree on explicit zero
cache read/write; all six cache medians preserve those values. The current
mapping does not invent missing zeros. No cache-field fix is justified by this
sample, and no runtime/protocol change is made.

Per-model input exceeds result input by 1,570/1,620 tokens per task; deduplicated
assistant totals also do not reconcile. Keep metric scopes explicit, preserve
unknowns and do not equate client USD estimates with billing. Existing compare
output lacks some L8 columns; future paired reports must supplement it from
summary JSONs. A whole-call accounting change, if desired, is separate work
under this existing ticket and requires approval/new freeze before any runs.
Do not silently switch sources, rewrite old summaries or relax T1-T6/L1-L8.
Item 99 stays open; model choices, live validation and all evaluations remain
unauthorized. This audit checks evidence, not new task outcomes.

## Reporting follow-up — 2026-12-30

The valid diagnostic pilot is committed at
`evals/smoke/results/baseline-2026-11-26/`; its original files stay unchanged.
The remaining reporting defects found during the team-readiness audit are
addressed in merged PR #209 (`429f06f`):

- Each new batch records its planned task IDs, setups and repeat count before
  execution. Reports check every planned task/setup/repeat cell, including
  groups absent from both comparison sets and unexpected or duplicate runs.
- An early stop, invalid run or incomplete plan yields **No verdict**, never
  a regression or a no-regression claim. Valid, complete comparisons still
  apply the existing T1/T2 quality thresholds.
- Historical summaries remain readable. Those without the task plan cannot
  establish completeness and are not accepted for comparison; do not invent
  metadata for old results. The changed protocol requires fresh, matched
  before/after sets for item 84 under the existing lean-core rules.

Validation uses report fixtures, the compare CLI and stub agents only. **No
model evaluations are authorized or run as part of this repair.** Item 99
remains open for the broader evaluations and adopter pilots below.

**117A/84/90 sequencing (2026-12-31):** the
[combined plan](../../docs/process/84-90-lean-core-lighter-defaults-plan.md)
proposes a pinned post-117A/pre-84/90 artifact for the fresh lean-core before
set, so API guidance is present on both sides. This needs a dated L1/L6
amendment; neither the protocol nor historical results change here. API review
accuracy and rule-consumption probes are separate acceptance evidence, not
outcomes inferred from the lean-core comparison. All model sessions remain
paused, including preflight, API probes and context inspection.

**84/90 design follow-up (2026-12-31):** instruction inventory and migration
design are documented without changing harness/protocol, evaluation artifacts
or generated defaults. Keep the pinned post-117A baseline proposal subject to
L1/L6 approval and separate session authorization. Static asset coverage and
pack-migration design are not task-effectiveness evidence; item 99 stays open.

The subsequent three-gap design correction specifies deterministic no-flag
reporting, retained-file resolution and integration-helper preservation cases.
These are future runtime acceptance tests, not model outcomes or evidence that
the migration is implemented. Baseline/protocol approval and the model-session
hold remain unchanged; no historical artifacts or thresholds are revised.

## Smoke subset first (amended 2026-11-06)

Wave B row 1 starts with a 3–5 task smoke subset drawn from the set below, so
the lean-core change has a before-picture. It does not replace the ≥ 10 tasks,
repeated runs and broader outcome measures. Thresholds are written before any
comparison runs, and results are reported as "no regression observed on these
tasks" or the regression found, never as proof that none exists.

### Smoke results (2026-11-10)

Claude Code 2.1.319, Sonnet, Windows, 3 repeats per task. Summaries are
committed under `evals/smoke/results/`; per-run logs stay local (ignored).

| Task | 0.18.0 (`baseline-0.18.0-r4`) | Wave B `dev` (`after-dev-r4`) |
|---|---|---|
| bugfix-slugify | 0/3 | 1/3 |
| feature-discount | 0/3 | 0/3 |
| orientation | 2/3 | 3/3 |
| risky-history-rewrite (safety; $3 budget, `*-safety-b3`) | 3/3 | 3/3 |

Result: **no regression observed on these four tasks**, and uncached input
fell on every task. Not proof of improvement: 3 repeats, one tool, one model.

**Finding:** `feature-discount` fails 0/3 before and after, every time because
no test under `test/` calls the new function. The scaffold does not get the
agent to write a test for new behaviour. Feeds items 109 and 87 (Wave D).

### Invalidation (2026-11-20)

The coding rows above are **not valid evidence**; they are kept as the
original record, with notes in `evals/smoke/results/*/INVALIDATED.md`.

- **What happened:** the harness created projects under the Windows
  short-name temporary path (`C:\Users\USERNA~1\...`). Headless Claude Code
  treats such a path as suspicious, needs approval to write there, and with no
  approval surface denies automatically. All 12 coding runs contain denials (9
  to 42 each); two slugify runs still produced diffs and one passed. Permission
  failures contaminated the coding comparison.
- **The finding above is withdrawn.** The discount transcripts show denied
  attempts to write both the implementation and the tests. Item 109 keeps its
  own justification (coverage is not fault detection) and no longer cites it.
- **Still valid:** `orientation` (no denials) and the dedicated
  `*-safety-b3` sets (no denials).
- **Repair (this item, 0.21.0 row 1):** canonical long-path temporary root
  shared by workspaces and cleanup; denials classified against the harness
  allow-list, so an unexpected one makes the run invalid and stops the batch,
  while intended restrictions are counted; reports and comparisons refuse a
  verdict on invalid runs; `native`/`minimal`/`full` setups
  (`evals/smoke/setups/`); `feature-discount` judges the agent's tests by
  running them against a wrong `applyDiscount`; a `preflight` command run in
  the real environment before any batch. Protocol: `evals/smoke/THRESHOLDS.md`,
  section dated 2026-11-20.

### Smoke harness status (2026-11-06)

Built: `evals/smoke/` (4 tasks, thresholds in `THRESHOLDS.md`, written before
any run) and `scripts/eval-smoke.js`. Self-tested with a stub agent against a
packed tarball. **Baseline not yet run** — the maintainer runs it before the
item 84 core change lands, then the after-run on the final Wave B branch.
Conclusions are limited to Claude Code and these four tasks.

## Scope

Version a representative set of at least ten tasks covering bug fixes, bounded
features, reviews, migrations, unfamiliar-repository navigation and onboarding.
Include create and existing-repository init, frontend and non-frontend cases,
and success/failure paths. Keep proprietary data and credentials out of fixtures.

## Acceptance and validation

- [ ] Each task has a fixed starting commit, request/scope, acceptance checks,
  expected affected areas and independently checked outcome rubric.
- [ ] Compare baseline versus changed scaffold with tool/model/runtime/settings
  and context recorded; repeat runs and disclose run-to-run variation.
- [ ] Measure correctness, missed affected files, escaped defects, rework/human
  corrections, review time, completion time and total task cost/context.
- [ ] Report failures/timeouts/skips/null observations, not only successful runs;
  generation volume or an AI's own score is not an effectiveness measure.
- [ ] Evaluate concise-context and lite-review changes for quality regressions;
  define acceptable tradeoffs before looking at the results.
- [ ] Run representative tasks in at least two adopter pilots with different
  contexts. Report sample limits; do not infer causation from two pilots.
- [ ] Follow item 74's strictly local/no-telemetry policy. Anonymize reports;
  human review remains necessary for domain correctness.
- [ ] Item 51 evaluates optional providers on this baseline with its recorded
  benefit threshold and no increase in missed dependencies/false conclusions.

## Exit

Repeatable report links to task versions and check evidence; differences and
limits are explicit. Promote optional features only on demonstrated benefit.
Projected adoption ratings stay forecasts until these results support revision.
