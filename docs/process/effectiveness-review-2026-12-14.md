# Effectiveness review — 2026-12-14

AI-assisted audit run with `/ais-effectiveness`. It is not a certification or a
benchmark. It compares against the
[2026-11-04 review](effectiveness-review-2026-11-04.md). The next wave it
proposes is **pending maintainer acceptance**; the 2026-11-19 wave plan in
[`pre-npm-publish-todo.md`](pre-npm-publish-todo.md) stands until then.

## Evidence boundary

| | |
|---|---|
| Date | 2026-12-14, Windows 11, Git Bash, Node 24.20 |
| Revision audited | `origin/dev` @ `11e5498`, extracted with `git archive` and packed with `npm pack`. The local checkout (`762a247`, an old item 25 branch) was not used. |
| npm | `0.20.1` (`latest`, published 2026-11-20). Open PRs: #186 (draft, UX docs only). |
| Probes | All five profiles created with `create` from the packed tarball, plus one `init` into a seeded repository. `scripts/verify`, the Stop hook and pre-commit tested with passing and failing trees. `token-report` and `npm audit --omit=dev` run. Item 99 baseline `evals/smoke/results/baseline-2026-11-26` read. |
| Not run | Full suite, interactive `/context` sessions, Codex/Cursor/Copilot sessions, paid evaluations |

## External sources (retrieved 2026-12-14)

- [Claude Code hooks](https://code.claude.com/docs/en/hooks):
  - On `Stop`, `decision: "block"` with a `reason` keeps Claude working, and
    `stop_hook_active` is true when Claude is already continuing because of a
    Stop hook.
  - Exit 2 with blank stdout and stderr containing "No such file" is treated as
    a non-blocking error.
  - After eight consecutive blocks, Claude Code ends the turn anyway.
  - Command hooks time out after 600 s by default.
  - `onFailure: "block"` (v2.1.295+) has no effect on `Stop`.
- [Claude Code memory](https://code.claude.com/docs/en/memory):
  - Rules without `paths` load at launch.
  - Claude Code reads `AGENTS.md` natively only when no `CLAUDE.md` exists
    (v2.1.277+), unless the `claude-md-and-agents-md` setting is on.
  - Target under 200 lines per `CLAUDE.md`.
- [Codex AGENTS.md](https://learn.chatgpt.com/docs/agent-configuration/agents-md):
  one file per directory from root to cwd; `project_doc_max_bytes` limits the
  combined size (32 KiB per the page summary; not confirmed verbatim).
- [Codex hooks](https://learn.chatgpt.com/docs/hooks):
  - A `Stop` event exists, and `decision: "block"` continues the turn.
  - Project hooks run only after the user trusts them, recorded per hook hash.
  - Detail came mostly from a model summary; treat it as unverified.

## Findings

| Sev | Class | Finding | Evidence | Action |
|---|---|---|---|---|
| P1 | Confirmed | **The verify contract is unreleased.** `scripts/verify`, the Stop hook and the opt-in CI workflow (#200–#202) have been on `dev` since 2026-12-10; npm is still 0.20.1, so pilot projects don't have them. | `git log v0.20.1..origin/dev`; `npm view` | Release 0.21.0 |
| P1 | Measured (n=2) | **The full scaffold uses 2.3–3.9× the native input at an equal pass rate.** bugfix 2/2 in every setup; feature 2/2 native and full, 1/2 minimal. Full made fewer tool calls (5 vs 6–7), so the overhead is paid per model call, not in extra reads. Static startup is only about 4K est-tokens, which does not explain about 10K extra per call. | baseline `summary.json`; `token-report` | Locate the overhead before row 3 |
| P2 | Unverified | **`cacheRead` is 0 on all 12 baseline runs.** The harness reads `cache_read_input_tokens` correctly, so either headless caching is off or it isn't reported. Token medians may overstate the real cost. | `scripts/eval-smoke.js:110` | Check before trusting token ratios |
| P2 | Hypothesis | **The two coding tasks can show only cost.** `bugfix-slugify` and `feature-discount` need no governance, so a benefit cannot appear on them. | `evals/smoke/THRESHOLDS.md` | Add tasks where governance should help |
| P2 | Confirmed | **`scripts/verify` checks the whole working tree.** An untracked failing test blocked a commit that did not include it. | probe | Document it, or verify only staged changes |
| P2 | By design | **`init` installs the Stop hook but no `scripts/verify`,** so the hook does nothing for `init` adopters. | packed `init` probe | Opt-in `init` flag |
| P2 | Time-bound | **The picomatch audit exception has `reviewBy` 2026-12-18.** `npm audit --omit=dev` now reports 0 vulnerabilities (installed picomatch 4.0.4). | `scripts/audit-exceptions.json`; probe | Re-run the gate; likely remove the exception |
| — | Supported | **Codex has a `Stop` hook,** but only after trust per hook hash. The same verify hook could cover Codex. | Codex hooks docs | Fold into 104/98 |
| — | Supported | **The shipped `CLAUDE.md` imports `@AGENTS.md`,** which is correct given native `AGENTS.md` loading only without a `CLAUDE.md`. `constitution.md` (62 lines) is a third entry point that nothing loads automatically. | generated `CLAUDE.md:3` | Candidate: merge precedence into `AGENTS.md` |

Probe results (packed `0.20.1`-versioned tarball from `dev` @ `11e5498`):
- **`create`:** succeeds for all five profiles, and each ships `scripts/verify`.
- **`init`:** keeps the existing README and adds no `scripts/verify`.
- **Stop hook:**
  - clean tree: skipped
  - passing change: exit 0 in about 4.7 s; the same tree again is cached, about 1.8 s
  - failing change: valid `{"decision":"block"}` JSON
  - `stop_hook_active: true`: exit 0, so it cannot loop
- **Pre-commit:** blocked a failing commit.
- **Pilot issue 7** (`git -C` bypassing the gate): effectively closed. The gate
  now relies on git's own hooks, which fire on every commit form.

## Ratings (subjective, 2026-12-14)

Judgments, not measurements.

| Dimension | 2026-11-04 | Now | Confidence |
|---|---:|---:|---|
| Weight and day-to-day experience | 4.5 | 6 | medium; startup load is down, but measured cost is still about 2.5× |
| Evidence of effectiveness | 2 | 3 | high; first valid baseline, n=2, cost only |

## Keep / simplify / defer

- **Keep:**
  - the verify contract on all three paths (pre-commit, Stop hook, CI)
  - safe updates
  - thresholds written before runs
  - packed-artifact checks
- **Simplify:**
  - the default tool surface: 17 agents, 21 commands, 13 skills
  - `constitution.md`, as a candidate to merge into `AGENTS.md`
- **Defer:** Cursor, Copilot and Antigravity adapters, the UX add-on (114) and
  context providers, until measured.

## Proposed next wave

| # | Work | Value | Effort | Acceptance |
|---|---|---|---|---|
| 1 | **Release 0.21.0 now:** rows 1–2 as they are, row 5, and the picomatch exception | Pilots get the verify contract and Stop hook; resolves the 2026-12-18 review date | Small, high confidence | `npm view` shows 0.21.0; one pilot upgrade's M-02 conflict count recorded |
| 2 | **Locate the overhead with `/context`, then row 3 lean core plus the item 90 surface cut** | The one measured cost problem; hypothesis: the tool surface, not the instruction text | Medium | `/context` split recorded per setup; T1/T2 hold on re-run; full/native ratio reported lower |
| 3 | **Add 2 evaluation tasks where governance should help** (for example a hidden security requirement, or a change that needs a test); thresholds first | Without them, runs can only measure overhead | Medium; outcome unknown | Tasks and thresholds committed before any run; ≥ 3 repeats |
| 4 | **Codex parity:** 104 skills in `.agents/skills`, plus `stop-verify` as a Codex `Stop` hook (98) | Codex is the second supported tool and has no verify path | Medium | Codex lists a shipped skill and is blocked by a failing verify in a packed project; version recorded |
| 5 | **109** test-quality guidance | Grounds "done" in tests that catch faults | Small–medium | Target set from the valid baseline |

## Delta from 2026-11-04

- **Resolved:**
  - M-08 measured the wrong corpus (fixed by the per-tool report)
  - instruction weight (about 37K → about 4K static est-tokens)
  - measurement had not started (a first valid baseline now exists)
  - pilot issue 7
- **Unchanged:**
  - Codex and Cursor not tested at runtime
  - no subprocess secret protection on native Windows
  - no quality benefit measured
- **New:**
  - the measured cost gap
  - cache reads possibly unrecorded
  - evaluation tasks that can show only cost
  - release lag

## Next review triggers

- 0.21.0 published (confirmed with `npm view`);
- the row 3 re-run or any new item 99 result;
- a Claude Code or Codex release that changes hooks or instruction loading.

## Addendum — 2026-12-15

A recurring `/ais-effectiveness` run on `origin/dev` @ `11e5498` (npm 0.20.1)
found no merged change since this review and two corrections to it:

- **Picomatch exception: P2 → P3.** GHSA-fc5q-39xc-vjpf was withdrawn on
  2026-11-18 (`gh api advisories/GHSA-fc5q-39xc-vjpf`). `scripts/audit-gate.js`
  fails an expired exception only while npm still reports the advisory; for an
  unmatched one it prints a "no longer matches … remove it" notice. The
  2026-12-18 `reviewBy` therefore cannot break CI. Remove the exception in
  0.21.0 as cleanup.
- **Eval version pinning (new, P2).** The baseline `summary.json` records
  Claude Code 2.1.328, and threshold T6 (`evals/smoke/THRESHOLDS.md`) makes
  `--compare` refuse runs on a different version. Releases since then change
  behaviour the harness relies on: headless `acceptEdits` asks before every
  `mv` (2.1.340), and `claude -p` exits 1 when a command cannot build its
  prompt (2.1.346). Before the row 3 re-run, keep eval shells on 2.1.328 or
  re-baseline on the current version.

Also checked, no action: the native `rm` check in 2.1.347 covers only macOS,
Linux and WSL, so `pre-dangerous-bash-guard.sh` stays for native Windows. The
other 2.1.340–2.1.347 breaking changes do not touch shipped files. Codex CLI
0.174–0.177.4 release notes were not read; check them during Codex parity.
Source: https://code.claude.com/docs/en/changelog, read 2026-12-15.
