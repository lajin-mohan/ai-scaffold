# 87 — Per-profile default `scripts/verify`

**Priority:** P1 · **Wave:** 0.21.0, row 2 · **Source:** talk item 6; second half
after 113 (pre-commit runs a committed `scripts/verify`).

## Status

PR 1 merged 2026-12-02 (#200): default script per profile, shipping on create
(and update of create installs), `ais doctor` check, exit 2 warns in pre-commit.
PR 2 implemented 2026-12-02 as two PRs: `feature/87-verify-ci` (inert CI
workflow `.ai-scaffold/ci/verify.yml` per profile) and `feature/87-stop-hook`
(the Claude Stop hook `.claude/hooks/stop-verify.sh`).

**D — Stop hook (2026-12-02):** runs `scripts/verify` itself, only on a dirty
tree, cached by tree state after a pass; blocks once on a failing check
(`stop_hook_active` guard), warns on exit 2 or 127; 300 s timeout, which fails
open. Blocks through JSON, because exit 2 with "No such file" in stderr is
non-blocking for Stop (code.claude.com/docs/en/hooks, read 2026-12-02).

## Decisions (2026-11-30)

- **A — create only (revised 2026-12-01):** `ais create` ships it; `init` does
  not, and `ais update` adds it (seeded, never replaced) only to create
  installs. Adding it to init repos broke AC-14 of the update contract and
  could turn a skipped stack check into a blocked commit. `ais doctor`
  suggests one for init repos.
- **B — generic (revised 2026-12-01):** the generic default exits 2 ("not
  configured"); the pre-commit hook warns on exit 2 instead of blocking, so a
  fresh project can commit. Blocking it failed the smoke gate that a new
  project commits on a work branch.
- **C — CI (revised):** generated projects ship no active workflow, so the
  original "make verify the only required job" had no job to replace. CI ships
  inert at `.ai-scaffold/ci/verify.yml`, per profile, like `branch-flow.yml` (PR 2).

## Exit-code contract

0 passed · 1 a check failed (normalised) · 2 not configured · 127 a required
tool is not installed (the pre-commit hook already names this case).

## Acceptance (roadmap row 2)

- One verify run per profile passes in a project generated from the packed
  tarball, Windows and Linux.
- A failing check blocks pre-commit (PR 1), CI once copied and the Stop hook (PR 2).

## Out of scope, reported separately

`templates/*/.github/workflows/ci.yml` and the echo-placeholder
`templates/{generic,python,golang}/package.json` never ship (excluded by
`file-plan.js`). Cleanup is a separate change.
