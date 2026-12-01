# 87 — Per-profile default `scripts/verify`

**Priority:** P1 · **Wave:** 0.21.0, row 2 · **Source:** talk item 6; second half
after 113 (pre-commit runs a committed `scripts/verify`).

## Status

PR 1 implemented 2026-11-30 on `feature/87-verify`: default script per profile,
shipping on create (and update of create installs), `ais doctor` check.
PR 2: inert CI workflow `.ai-scaffold/ci/verify.yml` per profile (drafted, split
out to keep PR 1 under 400 lines) and the Claude Stop hook.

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
