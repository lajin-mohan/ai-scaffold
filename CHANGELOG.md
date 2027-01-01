# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

This file is the **permanent record of what shipped**. In-flight working state lives in `tasks/todo/` (per-ticket files) and `.claude/work/` (gitignored AI ephemera). Each merging PR adds an entry here.

This file is configured with `merge=union` in `.gitattributes` so parallel additions from multiple branches do not conflict.

---

## [Unreleased]

### Changed
- **L8 cache-accounting audit (maintainer evidence):** check saved pilot cache
  zeros, document usage/cost scope limits and add a baseline-readiness checklist.
  Existing todos updated; no runtime/protocol changes or model evaluations.
- **84/90 L1/L6 protocol amendment:** pin the post-117A before artifact and
  static-comparison reference while preserving task, safety and quality gates.
  Documentation/artifact preparation only; no model runs or runtime changes.
- **84/90 design review:** specify unresolved-state reporting on ordinary
  same-version updates and deliberate retained-file resolution; keep integration
  helpers in core for V1. Documentation only; runtime behavior is unchanged.
- **84/90 planning:** document the shared instruction inventory and proposed
  pack/migration contract; preserve existing defaults and the evaluation hold.

### Fixed
- **117A API guidance:** all five profiles direct endpoint work to the API
  rule and approved contract, preserve established project conventions, and
  cover additional Python, Go, Java and C# endpoint layouts. Backend review
  reports an unavailable contract explicitly. Static path coverage is tested;
  live Claude/Codex acceptance remains pending, with no model evaluations run.
- **Item 99 evaluation reporting (maintainer tooling, not shipped):** new
  batches record the planned task/setup/repeat matrix before execution.
  Missing or duplicate runs, undeclared tasks/setups and stopped batches now
  produce **No verdict** rather than an effectiveness claim. Historical
  summaries without a recorded task plan remain viewable but are rejected for
  comparison. Original results are unchanged; no model evaluations were run.

## [0.21.0] - 2026-12-25

### Added
- **Every profile ships a default `scripts/verify` (item 87).** It is the one
  check contract: the pre-commit hook already runs it in place of the stack's
  test step, and agents are told to run it before calling work done. node runs
  `npm test`, python `pytest`, golang `go vet` and `go test`, laravel
  `vendor/bin/phpunit`; generic exits 2 until the team configures it. Exit
  codes: 0 passed, 1 a check failed, 2 not configured, 127 a required tool is
  missing. **`ais create` ships it; `ais init` does not**, because it would
  change what an existing repository's commits must pass. `ais update` adds it
  only to projects made with `create`, and never replaces it.
- **The pre-commit hook treats `scripts/verify` exit 2 as a warning.** A fresh
  generic project can commit before its checks are configured; real failures
  and missing tools still block.
- **`ais doctor` reports whether `scripts/verify` exists and is configured.**
  It reads the file and never runs it; an init repository without one gets a
  suggestion, not a failure.
- **A Claude Code Stop hook runs `scripts/verify` before Claude finishes a
  turn (item 87).** `.claude/hooks/stop-verify.sh` runs only when the working
  tree has uncommitted changes, skips a tree unchanged since the last pass,
  and sends Claude back to work once when a check fails (never twice in a row).
  Exit 2 or 127 only warns. A run longer than its 300-second timeout lets
  Claude stop; pre-commit and CI remain the controls.
  `ECC_STOP_VERIFY_DISABLED=1` turns it off. `ais update` adds it to existing
  installs through the `settings.json` merge.
- **An opt-in CI workflow runs `scripts/verify` on every pull request (item
  87).** Each profile ships `.ai-scaffold/ci/verify.yml` with that stack's
  setup steps. Like `branch-flow.yml`, it does nothing until copied into
  `.github/workflows/`; `controls.md` and the branching rules say how to
  activate it and require **Verify**.

### Removed
- **`token-budget-guard.sh` (item 83).** It estimated session tokens as the
  transcript file's bytes ÷ 4 and blocked `Read`, `Grep`, `Glob`, `Edit`,
  `Write` and `MultiEdit` above 500K. The transcript is the session's whole
  append-only history and **compaction does not shrink it**, so the estimate
  only ever rose: a long session blocked those tools permanently, and the
  `/compact` the block message advised could not clear it. Measured in a real
  session: a 33 MB transcript read as 8.26M est-tokens, about 16× the context
  actually in use. `Bash` was never on the matcher, so a shell `cat` always
  bypassed it — the control blocked the observable read and allowed the opaque
  one. **No replacement:** no documented hook input reports context fill
  (`context_window` gives the window's size, not its usage), so the hook was
  removed rather than retuned. `ais update` removes it from existing installs
  and leaves the other two hooks on that matcher in place. The advisory 300K
  guidance in `token-usage-rules.md` is unchanged.

### Fixed
- `.ai-scaffold/controls.md` no longer claims generated projects run a CI
  workflow with lint, audit, gitleaks and Semgrep. No profile ships an active
  workflow; the page now names the opt-in branch-flow one.
- **Evaluation harness (maintainer tooling, not shipped): invalid runs are no
  longer scored as agent failures.** The item 99 smoke runner worked under a
  Windows short-name temporary path, where headless Claude Code denies writes,
  so every earlier coding run (`bugfix-slugify`, `feature-discount`) measured
  the sandbox. Workspaces now use the canonical long path; each permission
  denial is classified, an unexpected one makes the run invalid and stops the
  batch, and reports refuse a verdict on invalid runs. Added a `preflight`
  command, `native`/`minimal`/`full` setups, and a mutation-based check of the
  agent's tests in `feature-discount`. The earlier coding results are kept with
  invalidation notes, and the finding that the agent does not write tests is
  withdrawn.

## [0.20.1] - 2026-11-20

### Fixed
- **`ais doctor` no longer fails a fresh clone or git worktree.**
  `.claude/MEMORY.md` and `.claude/settings-overrides.json` are generated per
  checkout and listed in `.gitignore`, so a clone never has them, and doctor
  reported two HIGH failures and exit 1 on a healthy install. When one is
  absent and gitignored, the check is now `unavailable` (reason
  `local-file-absent`), with the remedy to copy it from the main checkout; it
  still fails HIGH when the file is absent and not gitignored. The setup-values
  check says when it could check `.ai-scaffold.json` only. Found upgrading a
  pilot to 0.20.0.
- **The setup-values finding names the bad value and the allowed set.** It
  used to print only the field name, for example `risk.complianceScope`; it now
  prints `.ai-scaffold.json risk.complianceScope="BOGUSSCOPE" (allowed: …)`.
- **`ais update` no longer rewrites a file whose only difference is line
  endings.** On Windows, git `autocrlf` checks files out with CRLF. A managed
  file identical to the new version apart from line endings was planned as a
  `replace` and rewritten with LF; it is now `unchanged` and left alone. What
  the manifest records does not change.
- **Exit code 2 is documented everywhere it can occur.** The general exit-code
  table in `docs/cli-reference.md` listed only `0` and `1`, contradicting the
  `update` section; it now lists `2` (update only: something to merge, not an
  error), and `ais update` prints the same in its last line.

### Added
- A test that fails if the maintainer-only `/ais-effectiveness` command or the
  effectiveness reports appear in any template or in the packed tarball. They
  were not shipped before; the test keeps it that way.

## [0.20.0] - 2026-11-19

### Changed
- **The Claude Code quality gate checks that git's hooks are installed
  instead of running them (item 98, C1c).** `pre-bash-quality-gate.sh` used to
  run the whole pre-commit hook, tests included, before `git commit` and
  `git push`, under a 60-second hook timeout. A Claude Code hook that times out
  does not block, and git runs the same pre-commit itself on every commit, so
  the gate duplicated work and proved nothing when slow. It now blocks
  `git commit` only when the `pre-commit` or `commit-msg` git hook is missing
  or not executable (honouring `core.hooksPath`), finishes in about a
  second, and is wired with a 10-second timeout.
  `git push` is no longer gated here; CI checks what is pushed. The command is
  matched as text, so `git -C <dir> commit` and `cd <dir> && git commit` are not
  checked; the git hooks and CI remain the controls. `ais update`
  updates the hook and its settings entry where they are unmodified.
- **The runtime dependency audit in CI, release and publish now runs
  `scripts/audit-gate.js`.** It still blocks any high or critical advisory in
  the published dependencies, but accepts advisories listed in
  `scripts/audit-exceptions.json` with a reason and a review date. The one
  entry is GHSA-fc5q-39xc-vjpf (picomatch ReDoS, no patched release): the CLI
  passes picomatch only fixed patterns with no extglob syntax, and a test fails
  if that changes. The exception expires on 2026-12-18. Maintainer tooling
  only; nothing shipped to generated projects changes.

### Added
- **Project content survives upgrades: `PROJECT.md` and `.claude/rules/project/`
  (item 112, C4).** `create`, `init` and `update` add a `PROJECT.md` starter at
  the root when it is missing and never change it afterwards. The template
  `CLAUDE.md` imports it with `@PROJECT.md`, `AGENTS.md` points Codex, Cursor
  and Copilot to it, and `init` appends the import to an existing `CLAUDE.md`
  alongside the shared-rules import, once. Files under `.claude/rules/project/`
  are the project's: `ais update` never lists, writes or removes them, even
  where an older manifest recorded one. Replacing a scaffold rule uses Claude
  Code's own `claudeMdExcludes`, which update leaves in place; an `overrides:`
  frontmatter line is documentation only. `ais doctor` prints the exact
  `@PROJECT.md` line when `CLAUDE.md` lacks it, fails when `claudeMdExcludes`
  (project, local or user settings) removes `AGENTS.md`,
  `security-rules.md` or `branching-rules.md`, warns when it removes any
  other scaffold rule, and points edited core files to `PROJECT.md`. New
  section "Where project content goes" in the command guide, including what
  enforces each floor rule (tenant isolation: review and tests only). The
  starter adds about 230 tokens to Claude Code's startup context.
- **`.ai-scaffold/controls.md`: what each guard stops, per AI tool (item 97,
  C1d).** Generated projects now get a page, rendered from `docs/controls.md`
  like the command guide, that separates the controls every tool is subject to
  (git hooks, CI, branch protection) from the Claude Code-only settings and
  hooks, and says what each does not stop: subprocesses reading `.env`, native
  Windows having no sandbox, command-text matching in the guards and the
  quality gate (`git -C <dir> commit`), the fact check being advisory, and
  hooks failing open. Every shipped `permissions.deny` and `permissions.ask`
  entry is listed with why it is there, tested against "can it be undone?";
  a test fails if a profile ships an entry the page does not justify. It names
  the credential files no deny rule covers (`.netrc`, `.git-credentials`,
  `.docker/config.json`, `.kube/config`). No settings change; the opt-in
  sandbox stays item 86. `ais update` adds the page to existing projects.
- **`ais init` connects to an existing `CLAUDE.md` and `AGENTS.md` instead of
  skipping them** (item 84, Wave C PR C2). Before, `init` into a repository
  with its own `CLAUDE.md` kept that file unchanged, so nothing imported the
  shared instructions and Claude Code never loaded them. Now an existing
  `CLAUDE.md` gets a short `## AI Scaffold` section appended that imports them,
  once, in the file's own line endings. An existing `AGENTS.md` is kept; the
  shared instructions go to `.ai-scaffold/AGENTS.md`, recorded in
  `.ai-scaffold.json` as `install.agentsCore` so a repeat `init` and
  `ais update` keep that location. A symlinked `CLAUDE.md` is reported and left
  alone. `init --json` reports the decision as `claudeImport`.
- **A team-owned verify script for the pre-commit hook (item 113).** When a
  project commits `scripts/verify`, the git `pre-commit` hook runs it with
  `bash` in place of the stack's test step (`npm test`, `pytest`,
  `go test ./...`, PHPUnit, `dotnet test`); branch policy, lint, typecheck and
  the secrets scan still run. A monorepo whose root `test` needs a database no
  longer has to commit with `--no-verify`, which also skipped the security
  checks. The script is committed and reviewed, so the whole team runs the same
  gate; if it exists it must pass, and a missing command fails the commit.
  Without it the hook behaves as before. Failure messages now explain this
  instead of suggesting `--no-verify`. `ais update` refreshes the installed
  hook.
- Maintainer-only `/ais-effectiveness` command (repository root only) for
  recurring, evidence-backed audits of outdated guidance, harness controls,
  adoption friction and process weight. It is not part of the npm package and
  is never installed into generated projects.
- **A guide to every AI command, with usage and examples, in each project.**
  `create` and `init` install `.ai-scaffold/commands.md`, rendered from the new
  `docs/commands.md`, which covers all 21 `/ais-*` commands grouped by when
  you use them. The generated `README.md` lists the six everyday commands with
  an example each. Previously a generated project had no explanation of the
  commands beyond one line each in `CLAUDE.md`. `ais update` adds the guide to
  existing projects.
- **Quick Start and setup guide.** The README opens with a Quick Start, and
  `docs/setup/getting-started.md` walks through requirements, `create` versus
  `init`, `ais doctor`, `/ais-bootstrap`, a first change, other AI tools,
  updates and troubleshooting.
- **`npm run typecheck` checks the docs.** Every installed command must appear
  in the guide, and `README.md`, `HOW-TO-USE.md`, `docs/commands.md`, the setup
  guide and the CLI reference may not name a retired command.

### Changed
- **The secret and dangerous-command guards fail closed and run fast (item 97,
  C1b part 1).** Both guards now block a tool call they cannot read (empty
  input, invalid JSON, or no tool name) instead of allowing it. They read the
  hook input once in a single process, so a harmless call takes about 0.5–0.8 s
  on Windows instead of 3–5 s, which was close to the 5 s hook timeout. Without
  `jq` or a working Python they now read the input with bash alone.
- **The dangerous-command guard closes two bypasses and one false block (item
  81).** It now blocks force pushes written as a `+` refspec
  (`git push origin +main`) and downloads piped or substituted into a shell
  (`curl … | bash`, `bash -c "$(curl …)"`). It allows a recursive forced
  delete when every target is a regenerated build folder such as
  `node_modules`, `dist`, `build`, `.next`, `coverage`, `target` or `vendor`;
  any other recursive forced delete is still blocked. It matches the parsed
  command, never the raw hook input. Every allowed and blocked case is a fixture
  in `tests/fixtures/guards/`.
- **The two security guards block when they fail (item 97, C1b part 2).**
  `settings.json` sets `"onFailure": "block"` and a 15 s timeout on the secret
  and dangerous-command guards, so a guard that times out, crashes or is
  missing blocks the tool call instead of letting it through. The other hooks
  are unchanged: a broken budget guard or quality gate must not lock every
  edit. `ais update --apply` brings this to existing projects whose guard
  entries are unmodified, and reports modified ones instead.
  **Upgrade note:** `onFailure` needs Claude Code 2.1.295 or later. Older
  versions start normally with the field present but ignore it (checked on
  2.1.294): the guards still block what they match, but a guard that times
  out, crashes or is missing lets the call through. `ais doctor` warns when
  Claude Code is older than 2.1.295.
- **`ais doctor` checks the Claude Code version.** It reports a medium failure
  below 2.1.295 and does not change the exit code. Projects that do not use
  Claude Code get no line at all, since the scaffold works with any agent.
  Probes with a real signed-in Claude Code (2.1.319, Windows) confirmed that a
  guard that times out, crashes or is missing now blocks the tool call, and
  that without `onFailure` the same call goes through. Linux is not yet
  verified.
- **The docs now say plainly that shell commands can still read secrets.** The
  secret guard covers Claude's file tools only. Its tests and the pre-publish
  smoke check claimed it blocked `cat .env` through Bash, but the guard was
  never configured to run on Bash calls, so it never did in a real session.
  The unused Bash check is removed, and the setup guide,
  `docs/setup/claude-permissions.md` and the shipped `security-rules.md` point
  to sandboxing as the control for shell access.
- **`/ais-qa` reports first and fixes only what you approve.** It walks the
  feature in the browser and reports every finding at once. Each finding has an
  ID, a severity (impact), a priority (fix order), a root cause marked Confirmed
  or Suspected with `file:line`, and a fix plan. Then it stops. Reply `fix all`,
  `fix QA-1, QA-3` or `none`. It fixes only the findings you chose, tests again
  in the browser, and hands back each fix's status with the changed files left
  **uncommitted**, so you review and commit with `/ais-commit`. With three or
  more findings the report is also saved to
  `docs/qa/qa-report-<feature>-<date>.md`. Previously `/ais-qa` fixed issues
  and committed them without asking.
- **Upgrading:** `ais update` replaces an unedited `ais-qa.md`. An edited copy
  is kept with a notice; merge your changes into the new file.

### Removed
- **`/qa-only` and `/setup-browser-cookies` from `/ais-qa`.** Neither was a
  real command. Reporting is now the default, and testing behind a login uses
  your browser tool's own sign-in or cookie import.
- **The old-to-new command name table in `HOW-TO-USE.md`.** One line points to
  the 0.19.0 entry below, which keeps the full list.
- **`templates/*/HOW-TO-USE.md` from the package.** No install ever copied it,
  and it still described commands removed in 0.19.0.

### Fixed
- **The fact-check hook works on native Windows (item 98, C1e).**
  `pre-write-fact-check.sh` compared the `D:\...` paths Claude Code reports with
  the `/d/...` paths bash uses, so a Read never matched; and with only the
  Microsoft Store `python3` placeholder and no `jq` it silently did nothing. It
  now normalises drive letters and backslashes, compares case-insensitively on
  Windows, matches citations in drive-letter and JSON-escaped forms, tries
  `python` when `python3` fails, and resolves 8.3 short names in the working
  directory. Other platforms behave as before. The hook remains advisory unless
  `ECC_FACT_CHECK_STRICT=1`. Tests cover native paths, the python fallback and
  the no-parser case, and fail against the previous hook.
- **Running `ais init` twice no longer stops `AGENTS.md`, `CLAUDE.md` and
  `constitution.md` getting updates.** The second run skips protected files
  that already exist, but it also dropped their records from the manifest, so
  `ais update` then treated them as the project's own (`skip-unowned`) and
  never updated them. `CHANGELOG.md` and `tasks/lessons.md` lost their records
  the same way. A repeat `init` now keeps the existing record for each
  protected file it skips, with the hash the scaffold originally wrote, so an
  edit you made since is still detected. Files the scaffold never wrote stay
  unowned.
- **Broken links in the README that `ais init` installs.** On `init` the
  profile README goes to `.ai-scaffold/README.md`, because the adopter's own
  `README.md` is left alone, but its links to `constitution.md` and
  `AGENTS.md` were written for the project root and led nowhere from inside
  `.ai-scaffold/`. They now point back to the root (`../constitution.md`).
  `ais update` brings an unedited copy up to date. `create` output is
  unchanged. `npm run typecheck` (`check-governance`) now link-checks an
  `init` install of every profile as well as a `create` install; before, only
  `create` was checked, which is how this got through.

## [0.19.0] - 2026-11-10

### Changed
- **`npm run token-report` measures what each AI tool loads at session start**
  in projects generated by `ais create`, for all five profiles: Claude Code,
  Codex, Cursor and Copilot CLI, against a 5K est-token budget, with bytes
  shown against Codex's 32 KiB default instruction limit and duplicated lines
  across loaded files. Figures are labelled static estimates; observed context
  and billed cost are marked unavailable. Previously it measured the
  maintainer repository root and counted the wrong `CLAUDE.md` (item 74,
  M-08). The old corpus table is `--corpus`; `--profile`, `--project` and
  `--json` are new.
- **`AGENTS.md` is now the shared core every AI tool reads (item 84, part 1).**
  It holds the project table, the profile's own commands, code conventions,
  universal security boundaries, git rules and the actions that need approval.
  `CLAUDE.md` imports it with `@AGENTS.md` and adds only Claude Code notes;
  tenant isolation is worded conditionally. Codex previously saw a short
  pointer to `CLAUDE.md`; Cursor and Copilot loaded the full Claude operating
  guide. Commands, agents and rules that pointed at `CLAUDE.md` for identity or
  commands now point at `AGENTS.md`.
- **Rules load when relevant instead of at every session start (item 84,
  part 2).** Coding, security, compliance, testing, API, UX and branching rules
  declare `paths:` and load in Claude Code when matching files are touched.
  The Definition of Ready, Definition of Done, review rules, manual review
  checklist, governance and agent handoff protocol moved into the
  `project-delivery-workflow` skill's `references/`; the skill no longer
  triggers on its own (`disable-model-invocation: true`). Tenant isolation and
  compliance guidance now say when they apply. The governance token section
  describes what `token-budget-guard.sh` actually does (warn at 300K, block at
  500K) instead of an advisory process.
- **Upgrading:** `ais update` removes the old rule files only where they are
  unedited. An edited copy stays at `.claude/rules/` with a notice, still
  without `paths:`, so it keeps loading at every session start. Reconcile it
  by hand (move your edits into the relocated file, then delete the old one)
  before relying on the smaller startup context or the opt-in delivery skill.
- **BREAKING: scaffold commands are renamed `ais-*` (item 69).** The 21
  commands kept are `/ais-plan`, `/ais-debug`, `/ais-review`, `/ais-commit`,
  `/ais-gen-tests`, `/ais-lessons`, `/ais-bootstrap`, `/ais-health`,
  `/ais-what-next`, `/ais-kickoff`, `/ais-create-brd`, `/ais-api-spec`,
  `/ais-estimate`, `/ais-architecture-review`, `/ais-deployment-review`, the
  four `/ais-ux-*` commands, `/ais-qa` and `/ais-qa-plan`, so they cannot
  collide with an adopter's or a plugin's commands. Twelve commands are folded
  in with their modes kept:
  - `/investigate` → `/ais-debug`;
  - `/reflect` → `/ais-lessons --write`;
  - `/qa-auth` → `/ais-qa-plan --auth`;
  - `/qa-review` → `/ais-review` and the qa-reviewer agent;
  - `/ux-create` → `/ais-ux-analysis --quick`, which is routed before the
    staged analysis;
  - the four UX aliases → `/ais-ux-analysis` and `/ais-ux-design-prompt`;
  - `/settings` → editing `.claude/settings-overrides.json`, as documented in
    `/ais-bootstrap`.

  Constitution item 10 now describes the branch model the scaffold ships, and
  the governance pipeline names the fast lanes instead of saying no step can be
  skipped. HOW-TO-USE "Command names before 0.19" maps every old name.
- **Upgrading:** `ais update` removes an old command file you never edited and
  adds its renamed file. An edited old file is kept with a notice: move your
  changes into the new file, then delete the old one.

### Added
- **`npm run typecheck` checks what each profile ships (item 105).**
  `scripts/check-governance.js` generates every profile and fails on any of:
  - startup context over the 5K est-token budget for a tool, or `AGENTS.md`
    over Codex's 32 KiB limit;
  - broken links or unresolved placeholders;
  - a `/ais-*` command or `.claude/hooks/` path that does not exist;
  - a retired command name or a pinned model name outside history files;
  - a shipped rule missing from `docs/governance/rule-manifest.json`.

  Each rule in the manifest records what it prevents and when it applies. Each
  hook it claims needs a probe test, or a stated gap that is reported as a
  warning.

### Removed
- **`/ponytail-audit`, `/ponytail-debt`, the ponytail ladder rule,
  `/ais-plan --intensity` and the `ponytail:` marker convention.** They were an
  opt-in YAGNI layer that duplicated the existing simplicity rules.
  `TODO(<ticket>)` markers remain. Existing `ponytail:` comments and
  `tasks/ponytail-debt.md` are adopter data and are left alone.
- **`.claude/AGENTS.md`**, a byte-identical copy of the old root pointer.
  `ais update` removes it when unedited and keeps an edited copy with a notice.
- **`.claude/rules/token-usage-rules.md`.** Model-selection advice named
  specific models and went stale; the token thresholds it described are
  enforced by `token-budget-guard.sh`.

## [0.18.0] - 2026-10-30

### Changed
- **HOW-TO-USE has an upgrade walkthrough and a paste-ready agent prompt**:
  branch, preview, apply, merge `.ais-new` files while keeping
  project-specific choices, follow the apply notes, check with `ais doctor`.
- **CI actions moved off the deprecated Node 20 runtime (items 21, 22).**
  `checkout@v5`, `setup-node@v5`, `setup-python@v6`, `setup-go@v6` and
  `gitleaks-action@v3` run on Node 24, and Linux jobs pin `ubuntu-24.04`
  instead of tracking `ubuntu-latest` onto a new image unannounced.
- **Shipped guidance no longer demands what a project cannot run (items 87,
  102 part A).** No profile ships Playwright or a `test:e2e` script, yet the
  rules, `/qa-review`, `/what-next` and the debugging skill told agents to
  run `npm run test:e2e`. Those references are now conditional on the
  project adding an E2E harness. `/qa` checks for gstack's browser daemon
  before it starts and reports `not verified: no E2E harness` when it is
  missing. The DoD and review checklists accept that disclosure for the
  browser, mobile and theme checks; the token rules still apply.

### Security
- **Hook activation hardened (#168 review).** Its git calls disable
  `core.fsmonitor`, as the update's other git calls do, so a command named in
  the project's git config cannot run during `ais update --apply` or
  `ais doctor`. Hooks are written only into the repository's own hooks
  directory (a linked worktree's shared one included); a hooks directory or
  hook file that is a link, or a junction on Windows, is refused with a note.
- **The secret guard allowed everything on a stock Windows machine (item 81).**
  With no `jq`, the guards found the Microsoft Store `python3` alias, which
  fails and prints nothing, so `Read .env` was allowed. The secret,
  dangerous-command and governance guards now run each parser to check it
  works and otherwise fall back to plain text matching. The secret guard
  blocks a tool call it cannot read instead of allowing it, and matches
  Windows paths written with backslashes. Hook commands name their script
  through `${CLAUDE_PROJECT_DIR}`, so the script is found whatever the working
  directory; the guards still match the paths a tool call gives them. Probed
  with a failing `jq` and `python3` on `PATH`.

### Removed
- **`/compact` and `/loop` commands that shadowed Claude Code's own (item
  82).** A project command with a built-in's name replaces it, so these hid the
  native `/compact` and `/loop`. References now point at the built-ins, and
  `ais update --apply` removes the unedited files from existing projects.
- **The per-prompt `pre-review` hook (item 80).** `UserPromptSubmit` hooks take
  no matcher, so the `/review` matcher was ignored and the full lint, type
  and test suite ran on every prompt: a Go project ran `go build`, `vet` and
  `test` per message. Lint and tests run at commit time through
  `pre-commit`. `ais update --apply` removes the hook, its allow rules and
  the unedited script from existing projects.

### Fixed
- **Updating a 0.8.x generic project overwrote `.ai-scaffold/README.md`
  with the project README.** Those installs record no root file the update
  used to recognise `create` (their `.gitignore` was lost to `npm pack`),
  so it assumed `init`, where the project README is rendered under
  `.ai-scaffold/`. A recorded root `README.md` now marks a `create`
  install. Missing commands in old manifests also take the profile's values,
  as `create` gives them, instead of `none`. The compatibility matrix now
  covers 0.8.1 and 0.17.1 and the generic profile, the versions and profile
  real adopters run; it found this defect.
- **Upgraded projects did not run the git hooks the update delivered.**
  `ais update --apply` wrote `.claude/hooks/` but never the hooks directory
  git runs, so the new `commit-msg` check never ran and `pre-commit` stayed
  at its old version. After a successful apply it now installs a missing
  `pre-commit` or `commit-msg`, updates a copy of the previous scaffold
  version, and leaves a hook the project wrote itself in place with a note.
  With `core.hooksPath` set to `.claude/hooks` there is nothing to do; set
  anywhere else, it warns and writes nothing, as `create` does.
- **Hooks were committed without the executable bit**, so Linux and macOS
  clones skipped them. On Windows git records every new file without the bit,
  which is how an upgraded project shared a `commit-msg` its Linux
  teammates never ran. `create` now commits the hook scripts as executable,
  `update` writes them executable and says how to fix one committed without
  the bit, and `doctor` C-04 and C-05 fail on it with the fix.

## [0.17.1] - 2026-10-28

### Fixed
- **`ais update` refused projects installed with 0.8.1 on Windows.** That
  release recorded some files twice in `.ai-scaffold.json`, once with `/` and
  once with `\`, with the same hash. The update treated the pair as an
  ambiguous duplicate and stopped with `PATH_UNSAFE`, changing nothing. Two
  records for one file that agree on hash and class are now one record;
  records that disagree are still rejected. Found upgrading a real 0.8.1
  project; verified there with preview, apply and a second apply.

## [0.17.0] - 2026-10-28

### Added
- **`ais update --apply`** (item 25 slice 4). Applies the plan the preview
  shows. It replaces only scaffold files you have not edited; for a file you
  changed it keeps yours and writes the new version beside it as
  `<file>.ais-new`. It never touches project memory, lessons, settings
  overrides, setup context, application files or files the scaffold did not
  install, and merges `.claude/settings.json` rule by rule and hook by hook.
  Before writing it takes `.ai-scaffold/update.lock`, refuses uncommitted
  changes in the files it would change (`--allow-dirty` overrides; outside
  git, `--allow-no-git` is required), and copies every file it changes to
  `.ai-scaffold/backups/<timestamp>-<id>/`. Each file is re-checked
  immediately before its write; any failure rolls back exactly what the run
  wrote. An update killed part-way is reported on the next run and completed
  or abandoned only where every file's state can be proven. `--keep-removed`
  and `--restore-removed` are saved. `--json` prints one
  `ais-update-apply/1` document. Exit codes: `0` applied or already current,
  `2` applied with `.ais-new` files to merge, `1` error, refusal, lock held,
  interrupted update or rolled-back apply. A switch given a value
  (`--apply=foo`) exits 1 with `INVALID_OPTION` before anything runs.
  Verified against real installs from 0.7.0, 0.8.5, 0.14.0 and 0.16.1. A
  0.7.x install is re-baselined: docs, tasks and application files its
  manifest listed are recorded as unowned and left untouched (ADR-002).
- **`ais doctor` warns while `.ais-new` files remain** after an update.

### Fixed
- **`ais init` on Windows wrote the generic scaffold README to
  `.ai-scaffold/README.md` instead of the project README.** `buildFilePlan`
  joined that path with backslashes on Windows, so its duplicate check missed
  it and the file was planned twice; the generic README was written second.
  Plan paths are now always POSIX, matching Linux and macOS. Projects
  created with `ais create` are unaffected. Found by the item 25 render
  guard test.
- **The Windows item 94 exec-path tests timed out under load.** Each test
  launches a freshly copied `node.exe` as `gh.exe`, and the first launch of a
  new unsigned executable waits on the antivirus scan (3–7s measured, more
  under suite load). The block now carries an explicit 30s timeout; what it
  asserts is unchanged. Test-only; nothing shipped changes.
- **`ais doctor` and `ais status` reported the project's own files as
  modified managed files.** They checked every manifest record, so editing
  your `README.md`, project memory, `CHANGELOG.md` or `settings.json` showed
  as drift. Once records carry ownership classes (new installs, and any
  project after `ais update --apply`), only scaffold-managed files are
  verified. The `.ais-new` warning still covers every file.

### Changed
- **`{{YEAR}}` and every generated date now come from one UTC clock per
  run** (item 25, BRD NFR-07). Previously `{{YEAR}}` used local time while
  manifest dates used UTC, so the two could disagree within a few hours of
  New Year. Output is otherwise unchanged.
- **`ais update` is now a read-only preview** (item 25 slice 3). It shows,
  file by file, what updating to the running CLI's version would change:
  replacements, additions, removals, edits kept as conflicts, and the
  `.claude/settings.json` merge (rule strings and hook keys only). It writes
  nothing in any outcome, reads only paths that pass a containment check
  (no symlinks or junctions), and reports a held update lock or an
  interrupted apply instead of planning. `--json` prints exactly one
  `ais-update-preview/1` document on stdout. Exit codes: `0` no planning
  conflicts (a preview does not check git), `2` conflicts, `1` error,
  locked or interrupted. `--apply` applies the plan (see Added).
- **`ais create` and `ais init` write manifest schema 2** (item 25): each
  managed file's ownership class, the install mode, and the scaffold's own
  `.claude/settings.json` rules and hooks as `settingsBase`, so the first
  update needs no migration and can tell rules you removed from rules that
  are new. They also write `.ai-scaffold/.gitignore`, which keeps
  `update.lock` and `backups/` out of git, so a lock left by a crashed
  update cannot be committed and lock every clone; an existing project gets
  it from its next `ais update --apply`. Generated files are otherwise
  identical to 0.16.1, apart from the Windows `init` README fix under Fixed.
- **`ais doctor` no longer reports a line-ending-only difference as a
  modified managed file** (CRLF checkouts with `core.autocrlf=true`).

### Removed
- **`ais update --force`** (item 25, BRD FR-02). It bypassed the version
  checks. Passing it now fails with exit 1 and an explanation instead of
  being ignored.

## [0.16.1] - 2026-10-13

### Fixed
- **`npm run token-report` now reports what actually loads every session
  (backlog item 85).** It labelled all of `.claude/rules` "on reference",
  but Claude Code loads every rule **without `paths:` front matter** at launch,
  just like `CLAUDE.md`. The report now splits rules into unscoped
  (always-loaded) and `paths:`-scoped, and always-loaded is the sum of
  `CLAUDE.md` and the unscoped rules. For this repository that is **34,465**
  estimated tokens, not the 2,426 it reported before. Maintainer tooling only;
  it does not ship to generated projects.
- **`/what-next` no longer reports a fresh project as un-bootstrapped (backlog
  item 77).** Placeholder substitution runs on every copied file, so the
  shipped `what-next.md` had its own bootstrap-detection table rewritten with
  the project's values (e.g. "`acme` placeholder still present"). Its Stage 0
  check could then fire in every generated project. Now:
  - Stage 0 is complete whenever `.ai-scaffold.json` says
    `"bootstrapped": true`;
  - the remaining signals are described rather than quoted, so substitution
    cannot change them;
  - `.claude/memory/project-context.md` fills its Epic line and starts at
    Sprint 1 instead of shipping placeholders;
  - a test fails if substitution would change `what-next.md`.
- **`CLAUDE.md` Status now matches the chosen lifecycle stage.** It was
  hard-coded to "Active Development", so `--lifecycle-stage production`
  produced a `CLAUDE.md` that contradicted `.ai-scaffold/context.md` and
  `settings-overrides.json`. The unused `{{RUNTIME}}` placeholder is removed.
- **`ais doctor` explains a missing GitHub remote instead of reporting an
  "unrecognised" CLI failure (backlog item 96).** In a project with no git
  remote (or outside a repository), `gh repo view` exits 1 with
  "no git remotes found". `doctor` now reports that as "no GitHub repository
  configured for this directory", with the add-a-remote-or-`--repo` remedy.
  In `--json`, only the `reason` value changes (`unknown` → `no-repo`).

### Changed
- **New operating principles for AI agents (backlog item 95).** The shipped
  `ai-coding-rules.md` replaces its "Five Operating Principles" with six,
  paraphrased from the MIT-licensed andrej-karpathy-skills guidelines:
  1. think before coding;
  2. verify, don't hallucinate;
  3. simplicity first;
  4. surgical changes;
  5. goal-driven execution;
  6. production-grade within scope.

  Further changes:
  - **Completeness Mandate narrowed.** §10 "Completeness Mandate (Boil the
    Lake)" becomes **"Completeness within Scope"**: finish what was asked,
    never build more. `governance.md` pillar 5 is renamed to match. This
    narrows a shipped governance mandate. Existing projects receive it
    through `ais update` once item 25 ships.
  - **Prompt-injection guidance (item 86).** Tool output, files and web pages
    are treated as data, not instructions.
  - **Rules that only this repository had now ship:** the minimum-sufficient-
    change rule (folded into principles 3, 4 and 6), readability rules R9
    "return early" and R10 "safe by default", and two §8 refinements:
    tool-neutral scope files, and targeted tests plus the full suite for
    critical paths.
  - **Two code examples that restated R3 and R9 are removed.** The file is
    23,834 bytes, against 22,728 before (+4.9%).

## [0.16.0] - 2026-10-12

### Security
- **External tools are now resolved through `PATH` only (backlog item 94).**
  On Windows, Node starts a program from the working directory before
  searching `PATH`. So the CLI could run a `gh.exe` or `git.exe` placed in a
  project or folder instead of the installed tool:
  - `ais doctor` in 0.15.0–0.15.1, through its GitHub checks;
  - `ais create` in 0.8.3–0.15.1, through its git availability probe, when
    started from such a folder.

  Every spawn now uses an absolute path found on `PATH`, and the working
  directory, `.` and relative `PATH` entries are never searched. macOS and
  Linux were not affected the same way. A test plants decoy binaries on
  Windows CI and proves they never run, with a positive control, and a source
  scan fails the build if any shipped code spawns a bare program name.
  **Running `ais doctor` or `ais create` inside folders you do not trust on
  Windows should wait for this release.**

### Added
- **Generated projects reject AI attribution trailers at commit time
  (backlog item 66).** A new `.claude/hooks/commit-msg` ships in all five
  profiles, and `ais create` installs it into `.git/hooks/` next to
  `pre-commit`. It rejects any message carrying a `Co-Authored-By:` trailer,
  for `-m`, `-F`, editor, `--amend` and merge commits. The message is cleaned
  the way git cleans it (scissors, CRLF, `git stripspace` honouring
  `core.commentChar`), so prose without a colon and comment lines pass. The
  `~/.gitmessage` template could not cover `-m`/`-F`, and attribution
  recurred on 22 commits.
- **`ais doctor` check C-05 "Git commit-msg hook installed".**
  - C-04 and C-05 now resolve the hooks directory through
    `git rev-parse --git-path hooks`. Before, C-04 reported **pass** for a
    hook in `.git/hooks` even when `core.hooksPath` (husky, corporate config)
    made git ignore that directory.
  - **Existing projects will see C-05 fail (HIGH)** until they copy
    `.claude/hooks/commit-msg` into their hooks directory; the remedy text
    says how.
  - The `--json` change is additive: C-04's name is unchanged.
- `ais create` warns when `core.hooksPath` is set, since the installed hooks
  would not run.

  Not yet covered: `ais init` (existing repositories) installs no git hooks;
  it is tracked under item 66.

### Changed
- **CI now runs on Windows (backlog item 60).** A required `Windows checks`
  job runs lint, typecheck and the pre-publish smoke gate, which includes the
  full test suite, on `windows-latest`. Every Windows-only defect so far shipped
  through an ubuntu-only CI: the `path.relative()` backslash bug (#94) and the
  hooks' `jq`/`python3` fail-open found in the 2026-10-09 audit.
  - `token-report` now prints POSIX paths on Windows.
  - Three checks are skipped on Windows, each with its reason in the code:
    - the `gh` spawn-surface tests (an extensionless `sh` stub cannot be
      spawned there);
    - smoke Gate 6b (golden path uses `shell: true`, which is `cmd.exe` on
      Windows, so it would report a false PASS);
    - the governance-guard simulation. Its first Windows run found a real
      defect: the guard emits no warning even with `jq` installed, probably
      because `jq` prints CRLF there. It is not fixed here because the
      Corrective phase replaces this hook with a native rule (items 81 and
      83).
  - The e2e suite's timeout is now 30 s: a single CLI-spawning test took
    9.6 s on Windows.

## [0.15.1] - 2026-10-09

### Security
- **Generated projects now deny secret reads and ask before destructive
  commands through Claude Code's native permission rules (backlog item 79a).**
  The shipped `pre-secret-guard.sh` hook needs `jq` or a working `python3`. On
  stock Windows, the Microsoft Store `python3` stub makes it exit 0, so reads of
  `.env`, `config/.env.production` and `id_rsa` were not blocked. That was
  verified against a project generated from the packed 0.15.0 tarball.
  `.claude/settings.json` in all five profiles now carries:
  - `permissions.deny` for `.env*` (with `.env.example`, `.env.sample` and
    `.env.template` carved out), private keys, `*.pem`/`*.key`, Terraform state
    and vars, cloud credential directories and `secrets/**`;
  - `permissions.ask` for force-push, `git reset --hard`, `git clean`,
    `git filter-branch` and recursive `rm`.

  Additive only: no hook is removed or changed in this release. Existing
  projects receive it by hand until `ais update` exists (item 25); the
  paste-ready block and a 1-minute check are in
  [`docs/setup/claude-permissions.md`](docs/setup/claude-permissions.md).

## [0.15.0] - 2026-10-01

### Added
- **Golden-path execution gate (`scripts/golden-path.js`, backlog item 65b).**
  CI now generates a project **from the packed npm artifact** and runs the
  commands that project's own `.ai-scaffold.json` declares — `install`,
  `migration`, `test` — instead of grepping a generated README for text it
  never executes. The previous gate greped the laravel README for
  `composer install` and `composer test`: a command it never ran, while not
  checking the two that were broken. Placeholder commands are resolved through
  one level of script indirection (`npm run x` → `package.json` scripts,
  `composer x` → `composer.json` scripts) so a stub that exits 0 fails instead
  of passing. Wired as a required CI job and into the pre-publish gate.
- **The `laravel` profile is a runnable Laravel application.** It previously
  documented `composer install` → `php artisan migrate` → `composer test` and
  shipped no application at all, so step 2 died with
  `Could not open input file: artisan`. It now ships the minimal skeleton the
  golden path needs — `artisan`, `bootstrap/`, `app/Providers/`,
  `database/migrations/`, `routes/`, `public/index.php`, and the writable
  `storage/` and `bootstrap/cache` trees — sized by spike at 31 files
  (`config/` proved unnecessary on Laravel 12 defaults). Migrations run against
  SQLite with no database service, and `composer test` runs a real HTTP test
  rather than `assertTrue(true)`.

### Fixed
- **`php artisan migrate` cancelled instead of running.** A generated project
  has no `.env`, and Laravel treats a missing `APP_ENV` as production, so the
  documented command stopped at `APPLICATION IN PRODUCTION` and cancelled —
  hanging on a prompt for a user and failing in CI. Now `--force`.
- **The python profile's first documented command failed on a clean machine.**
  `pip install -e ".[dev]"` assumed an already-activated virtualenv the README
  never mentioned: `pip: command not found` on a system python, and PEP 668
  `externally-managed-environment` on Homebrew or Debian. The profile's commands
  are now venv-relative and `install` creates the venv.
- **A generated project's first commit could be refused.** The pre-commit hook
  ran `npm run lint` and `npm run typecheck` whenever a `package.json` existed,
  so a profile that ships neither script failed the hook — the same defect
  fixed for laravel in v0.11.0. Missing scripts are now skipped, consistent
  with how missing tools are already treated.

### Changed
- **Profiles no longer advertise commands they do not implement.** The node
  profile declared `npm run lint` / `typecheck` / `build` / `dev` whose
  `package.json` scripts were `echo` stubs exiting 0, and laravel's five npm
  scripts were all stubs. Those capabilities are now declared `none`, and
  laravel's npm scripts are cleared — its real commands are composer-based.
- **A capability declared `none` renders as prose, never as a command.**
  `commandOrNA` previously emitted the literal `N/A` **inside a fenced bash
  block**, so a generated laravel README showed `N/A    # Production build` as
  though it were something to type. The line is now omitted and the unsupported
  capabilities are named in prose after the block.
- **`{{TYPECHECK_COMMAND}}` resolves.** It had no entry in `resolvePlaceholders`
  at all, so it could never agree between a README and the manifest;
  `{{SEED_COMMAND}}` was hardcoded to `N/A` with no manifest backing. The node
  profile's README also hardcoded its commands rather than rendering them, so
  agreement with the manifest was coincidence.

### Added
- **`src/cli/core/gh-runner.js` — the subprocess boundary for item 26's remote
  checks (Stage 5, slice 1).** Per ADR-004 it is a **closed constructor**, not an
  argv passthrough: it takes an endpoint path and builds
  `['api', '--method', 'GET', path]` itself. That is what makes BR-02's read-only
  guarantee a property of the code — an `-X` check would not be enough, because
  `gh api` switches to POST on any `-f`/`-F`/`--field`/`--input`, and a free-form
  argv would leave `gh repo delete` reachable.

  It owns the one interpretation nobody else should repeat: `gh` collapses 401,
  403 and 404 onto exit 1, so every honest `unavailable` reason is derived here.
  The `status === null` case is split rather than collapsed — `ENOENT` means the
  binary is absent, `ETIMEDOUT`/`SIGTERM` means we killed it on the deadline, and
  conflating them would have produced a "gh is not installed" message on a
  timeout.

  **Raw `gh` stderr never leaves the module.** It carries the endpoint path —
  hence a private repository name — and the resolved host, hence a GitHub
  Enterprise hostname, and `doctor --json` is echoed verbatim into CI logs by
  `scripts/pre-publish-smoke.sh`. Stderr is matched to classify, then dropped;
  user-facing text comes from a fixed reason-to-remedy table.

  Path validation (NFR-02) rejects traversal segment-wise, leading hyphens
  (option-injection shaped once a value becomes its own argv element), and the
  case the architecture review found: a branch named `main#x` passes a
  "non-empty, whitespace-free" rule and makes `gh api` fetch the **coarse**
  endpoint while the caller believes it read the detailed one.

  18 unit tests, no `vi.mock` — the classifier is a pure function, so the
  fixtures are plain objects. Suite 92/92.

- **`doctor` now reports effective governance, not configured intent (item 26,
  Stage 5).** Four checks join the existing local ones: branch protection merged
  across GitHub's two independent surfaces (legacy branch protection and
  rulesets), required status checks verified as both *configured* and *observed
  reporting*, administrator bypass, and whether `.git/hooks/pre-commit` is really
  installed and executable rather than merely wired in `.claude/settings.json`.

  **Three states, not two.** Every check carries `state` (`pass`/`fail`/
  `unavailable`), `verifiedBy` (`api`/`filesystem`) and, when unavailable, a
  `reason` and a remedy naming the one action that would make it available.
  `passed === (state === 'pass')` holds by construction — every check leaves
  `core/governance-checks.js` through a single constructor. `unavailable` renders
  as `? [UNAVAILABLE] <name> — <condition>`, never as `[SKIP]`: nothing was
  skipped, verification was attempted and produced no evidence.

  **Why the third state earns its keep.** A repository can protect `main` by
  ruleset and `dev` by legacy branch protection — observed live in this one — so
  querying either surface alone reports a false "unprotected". `bypass_actors` is
  *absent* from a ruleset body read without permission rather than empty, so
  reading absence as "no bypass actors" would be a silent false pass. A check run
  not found in a page-limited scan is not a check that never ran. Each of those
  reports `unavailable` with its reason preserved.

  Aggregates stay additive: `criticalFailed`/`highFailed`/`mediumFailed`/
  `lowFailed` count `state === 'fail'`, which is exactly what `!passed` meant
  before the third state existed, and `unavailableCount` is a new sibling.
  `--require-remote` adds unavailable GitHub checks to the counts for CI where
  `gh` is guaranteed — and only those, since a flag about remote enforcement
  cannot speak to a local check that verified nothing.

  `--repo owner/name` overrides repository detection, using the same source and
  precedence as `scripts/setup-branch-protection.sh`; both outputs name the
  repository checked, so a fork is never mistaken for upstream. Every `gh` call
  runs with `cwd` set to the target directory, never the process cwd.

  Read-only by construction: `gh api --method GET` and `gh repo view` are the
  only commands reachable, both built from fixed argv inside `gh-runner`. No
  token is accepted, stored, read from disk or logged. No new runtime dependency.

- **Adopters now receive the `doctor` guidance (item 26 closure).** The feature
  shipped in the previous slice was documented only in this repository's
  `docs/cli-reference.md` — which was not in the package allowlist, so
  `README.md` linked to a file that no npm install contained, and generated
  projects were never given it at all. Two fixes:

  `docs/cli-reference.md` joins the allowlist, so the link resolves in the
  tarball. And every installed project now gets a generated
  `.ai-scaffold/cli-reference.md` covering `--require-remote`, `--repo`, the
  three-state model, what `? [UNAVAILABLE]` means and why it is not a skip, and
  a reason-to-remedy table for every unavailable condition — a missing or
  unauthenticated `gh`, no GitHub remote, insufficient permission, an exhausted
  rate limit, an empty lookback window, and a truncated scan.

  It is generated rather than templated, which is what makes it identical across
  all five profiles with no per-profile copy to drift. It is also its own file
  rather than a section of `.ai-scaffold/README.md`, because on `init` that path
  is taken by the namespaced project README template — and an existing
  repository is exactly the case that has branch protection worth checking.

  Three smoke gates keep it honest: the tarball contains the linked reference,
  a generated project contains the flags and remedies, and an `init` install
  contains them too. 112 → 115 gates.

### Fixed
- **AI attribution removed from 22 unmerged commits across four branches.**
  `branching-rules.md:79` prohibits `Co-Authored-By` and any AI identity in
  commit messages, and `tasks/lessons.md` already recorded this exact mistake on
  `2026-05-10`. It recurred anyway. Messages rewritten; the new lesson records
  the real root cause — the `~/.gitmessage` template cited as the `2026-05-10`
  fix does not apply to `git commit -m`/`-F`, so the enforcement that closed
  that lesson never covered the path actually used. **A `commit-msg` hook is
  still needed**; until then the rule is prose, which is backlog item 66's
  finding reached from another direction. Item 66 now carries the hook's scope:
  generated-project enforcement, optional scaffold-maintainer enforcement
  requiring an explicit exception to the no-commit-gates directive, packed-
  artifact and installation behaviour, exact `^Co-Authored-By:` matching, and
  tests covering `-m`, `-F`, editor commits, casing, multiple trailers and
  legitimate prose.

### Changed
- **`CLAUDE.md` replaced with a scaffold-owned draft — approved design, partial
  implementation.** This is **not** the completed item 76 split. Root
  `AGENTS.md`, `.cursorrules`, `.github/copilot-instructions.md`,
  `.claude/memory/`, `.claude/rules/`, `.claude/commands/` and `.claude/agents/`
  are still template-derived (agents 17/17 identical to `templates/generic`,
  commands 33/35, memory 6/6; `.cursorrules` holds 8 live project placeholders,
  Copilot instructions 6, `project-context.md` 6). The new file states the
  governance model and the maintainer operating contract; completing the root
  set is the remainder of item 76.

  The model it records: **AI Scaffold is a project with its own governance** —
  governed by scaffold-maintainer rules, not by the generated-project governance
  it ships. It also drops the line claiming this repository runs the configured
  CLI checks for `/review`.

### Added
- **Backlog item 76 — give the scaffold repository its own governance.**
  The repo currently governs itself with a copy of what it sells: root
  `CLAUDE.md` is a hand-diverged near-duplicate of `templates/*/CLAUDE.md` (69
  changed lines), and root `.claude/` is a 6th copy of the corpus (agents 17/17
  identical, commands 33/35, templates 13/13, rules 9/17). `README.md` /
  `README.scaffold.md` / `README.template.md` is the precedent, but the naming
  cannot be mirrored literally — Claude Code loads `CLAUDE.md` by filename, so a
  sibling `CLAUDE.scaffold.md` would never be read. Recommended shape is a
  content split: root `CLAUDE.md` becomes scaffold-owned, the project template
  lives only under `templates/`. Pairs with item 34 and changes what M-08
  measures.

  Reframed after discussion: the problem is **two identities in one file set**,
  not duplication. An agent working here reads rules written for a team building
  a SaaS application and cannot tell whether it is editing the tool or a project
  built with it. The directory layout is already correct — `/.claude` is the
  scaffold's, `/templates/*/.claude` ships — so this is an authoring job, not
  restructuring. A draft scaffold-owned `CLAUDE.md` on
  `docs/scaffold-self-governance` runs **144 lines / ~1,600 est-tokens against
  486 / ~7,170**. Sequenced **before** item 34, and paired with a
  `pre-publish-smoke.sh` assertion so the two file sets cannot silently re-merge.

  The rule it enforces: **scaffold-owned files must not carry project
  placeholders.** The repo is permanently half-bootstrapped — `.cursorrules` (8),
  `.github/copilot-instructions.md` (6) and `.claude/memory/project-context.md`
  (6) are still un-substituted template copies, and `/bootstrap` is correctly
  never run here, so they stay that way. This is the root cause of the
  `/what-next` Stage 0 false positive: `{{CURRENT_EPIC}}` in
  `project-context.md` is a documented bootstrap-detection signal, so a literal
  run reports "BLOCKED — run /bootstrap" on a published v0.14.0 package.
  Authoring placeholders inside output templates (`{{FEATURE_NAME}}` in
  `brd-template.md`) are legitimate and explicitly excluded.

### Added
- **Wave 0 baseline groundwork for backlog item 74.** Solution analysis and a
  draft BRD for the scaffold-effectiveness baseline now live at
  `docs/brd/74-scaffold-effectiveness-baseline-analysis.md` and
  `docs/brd/74-scaffold-effectiveness-baseline-brd.md`, with the ticket tracked
  at `tasks/todo/74-scaffold-effectiveness-baseline.md`. Documents only — no
  metric has been measured yet. The BRD is explicitly **not approved**: three
  maintainer decisions (observation window, telemetry stance, bypass
  definition) block Stage 2 estimation. The objective is stated as regression
  detection and trend rather than proof that governance reduces rework, because
  with no control group and two pilot projects causation is not recoverable.
  A verification pass corrected a load-bearing error in the first draft:
  `pre-publish-smoke.sh` greps each generated README for the documented day-one
  commands rather than executing them, so its 113/113 pass count cannot serve as
  a golden-path *success* baseline — that metric is recorded null until item
  65's Wave 1 execution follow-up ships.
  **Approved 2026-08-27** (BRD v2.0) once the three blocking decisions landed:
  the baseline is retro-computable-only with a dated cut-off so Wave 0 does not
  end up waiting on Wave 1's own outputs; collection stays strictly local with
  no telemetry, which fixes item 15 as a local log; and a bypass counts only
  where a durable GitHub artifact evidences it, with `--no-verify`, skipped
  lifecycle stages and ignored prompt-level rules named as not measured by
  construction rather than reported as zero.
- **Stage 2 estimate for item 74** at
  `docs/estimates/74-scaffold-effectiveness-baseline-estimate.md`. Three-point,
  split into Phase A (4.0 realistic days — the retro-computable snapshot that
  actually gates Wave 1) and Phase B (9.0 days — the tested re-runnable harness,
  which runs alongside Wave 1 because its value is repeatability on the second
  run). M-04 (bypass frequency) is deferred to snapshot #2: FR-27 requires
  reusing item 26's GitHub query surface, and item 26 is Wave 1, so building it
  now would make Wave 0 depend on Wave 1's output.
- **Stage 2 closed for item 74.** Estimate signed off by Tech Lead, and a scope
  statement at `docs/process/74-scaffold-effectiveness-baseline-scope.md`
  records the in/out/deferred boundary and flags three decisions to the Tech
  Lead rather than resolving them: the architecture gate for an M-sized item
  with no architecture to design, Q-04's proposed false-done definition, and
  whether Wave 1 starts on the Phase A snapshot commit.
- **Wave 0 baseline captured (Phase A).** `docs/process/effectiveness-metrics.md`
  publishes the M-01–M-08 definitions, and
  `docs/process/effectiveness-baseline-2026-08-27.md` records snapshot #1.
  Definitions were committed first so git order proves BR-01. Four of eight
  metrics are null or trend-only and recorded as such rather than as zero.
  Measured at commit `a4a2eb2`: 90.3% (28/31) of non-merge commits touching
  `templates/` edit 2 or more of the 5 profile copies, and 51.6% edit all five;
  the governance corpus grew 1.59% in tokens over 45 days (138,331 → 140,531)
  with file, command and agent counts unchanged, so the growth is accretion
  inside existing files rather than surface expansion; and 4 of 20 recorded
  lessons are false-done claims (>= 6 incidents), reported as a floor while
  Q-04's definition stays Proposed. **Wave 1 is unblocked.**
  ADR-003 records why no HLD was produced for an M-sized item.

  **Amended the same day** after the maintainer scoped the scaffold's governance
  to generated projects: the `ai-scaffold` repository is the tool, not a governed
  project. Only M-04 (bypass frequency) is affected — its population moves from
  this repository to adopting projects, and its start condition becomes compound
  (item 26 shipped **and** a pilot running). Snapshot #1's recorded values are
  left untouched per BR-06; the correction is appended as an amendment rather
  than rewritten, since a scope correction is not a re-run.
### Added
- **Specification for backlog item 26 — drift-aware `doctor`, enforcement slice**
  (Wave 1, rank 3, P0). Solution analysis, **approved BRD v2.0**, approved
  spike-gated estimate and scope statement under `docs/brd/`, `docs/estimates/`
  and `docs/process/`. Documents only; no code changes yet.

  **The finding that justifies the item:** all 15 of `doctor`'s checks are local
  filesystem reads, and there is no network call anywhere in `src/`. Its own
  `checkHooksWired` passes when `.claude/settings.json` has a non-empty `hooks`
  object — it never checks whether `.git/hooks/pre-commit` exists or is
  executable, the hook `create` installs at `0o755`. So *"configured intent is
  not a pass"*, the failure this item exists to fix, is currently true inside
  `doctor` itself.

  **Scope:** this governance applies to **generated projects**. The `ai-scaffold`
  repository is the tool, not a governed project — it keeps its build, test and
  release workflows and is not subject to the gates it ships.

  **Decisions:** `unavailable` is a first-class third state that does not affect
  the exit code by default, with `--require-remote` to enforce it where `gh` is
  guaranteed; a **detected** gap is `high` and fails the exit code, reusing
  `doctor`'s existing rule rather than inventing one; and the target repository
  is resolved by `gh repo view --json nameWithOwner` with a `--repo` override,
  identical to the write-side `setup-branch-protection.sh`. The principle
  underneath all three: inability to check and a detected gap never share an exit
  code — the first is an environment problem the user may not control, the second
  is one they can fix.

  **Transport is the `gh` CLI**, so no GitHub token ever enters this package.
  That makes the *"only shell-out is `spawnSync('git', [args])`"* claim false and
  it must change in the same commit as the code — that claim lives in the
  backlog's security-posture bullet, **not** in `SECURITY.md`, which contains no
  shell-out text at all.

  **BRD v2.2 and the full estimate approved 2026-08-31** at 7.8 / **15.4** / 28.8
  days; the signed scope includes the Stage 3 row and the six v2.2 requirements.
  **Stages 1 and 2 are closed. Stage 3 drafted 2026-08-31**:
  `docs/architecture/hld-26-drift-aware-doctor.md` plus **ADR-004** (`gh`
  subprocess transport behind an injected runner) and **ADR-005** (effective-
  protection merge semantics). The three open design questions are resolved —
  org-level rulesets branch on `ruleset_source_type` and report `null` rather
  than "no bypass"; a two-surface control disagreement is reported at `medium`
  so the read side can see the defect item 75 exists to fix; and the mock seam
  is an injected runner, so fixtures are recorded `gh` stdout plus exit code and
  no `vi.mock` of `child_process` is needed. The HLD makes **tier availability a
  runtime discovery rather than a design-time assumption**, which is why it could
  be written before the private-repo probe: the same code serves a public repo
  read anonymously and a private one read with a scoped token, so the probe now
  confirms product reach instead of gating architecture. Stage 4 (UX) is recorded
  **N/A** — `doctor` is a CLI — rather than silently skipped.

  **`/architecture-review` run 2026-08-31** (architect + security): APPROVED WITH
  CHANGES. Four findings changed the design. The tier model contradicted the
  spike on `/rulesets/{id}` — 200 with `bypass_actors` **absent**, not 401 — so a
  status-code-driven model would have read the missing key as "no bypass",
  the false negative `BR-04` exists to prevent, on data already observed;
  ADR-005 gains a rule that field absence is unavailability. The smoke-gate
  safety argument covered only the three remote checks, while C-04 is local and
  would have failed `pre-publish-smoke.sh:667-673` on every release; C-04 now has
  an explicit state table. On security: raw `gh` stderr had no defined sink and
  would have carried private repo names and Enterprise hostnames into `--json`
  and thence CI logs — the same class already fixed in the spike probe — and
  "read-only" was unenforceable because `gh api` POSTs on any `-f`/`-F`, so the
  runner becomes a closed constructor taking an endpoint path rather than an
  argv array.

  **HLD approved 2026-08-31 and `/kickoff` returns 🟢 GO.** Gates 1–4 pass;
  Gate 5 (no UAT plan) and Gate 6 (RACI is one person) are carried as conditions,
  not blockers. **Stages 1–4 are closed and Stage 5 is unblocked** — the first
  Wave 1 item to reach it. Size escalated `S` → `M` in both
  the rank table and the item definition.

  **`/review` run 2026-08-31** — security, qa and architect, escalated from
  `--lite`. Eight BLOCK-class findings, all fixed or recorded. Four were design
  gaps with an exact requirement-level fix and became requirements: **FR-06** (a
  ruleset counts only at `enforcement: active`; an `evaluate` ruleset appears in
  the rules list and blocks nothing, which is `BR-01`'s "configured intent is not
  a pass" arriving through the design), **FR-17** (`passed === (state === 'pass')`
  and `unavailable` excluded from the severity aggregates), **FR-36** (no
  fall-through to an ambient repository), and amendments to **FR-34** (every `gh`
  call runs with `cwd` set to the resolved `[target-dir]` — otherwise
  `ais doctor ./project` reports the ambient repo's protection, which
  `pre-publish-smoke.sh` would have hit on CI) and **FR-11** (an `unavailable`
  check may use neither `✗` nor a `[CRIT]`/`[HIGH]` label, which is what keeps
  the profile smoke gates green). **FR-20** now records that five `--json`
  aggregates are narrowed rather than claiming the change is purely additive.
  Added AC-13–AC-18; fixed AC-03/06/07/09 testability.

  The estimate's subtotals did not equal their own rows — replacing the spike row
  never subtracted the original — and Stage 3 was unpriced despite
  `task-size-policy.md` requiring HLD + ADR at size M. Both corrected and
  re-verified programmatically.

  Three questions are **recorded rather than answered**, because they need design
  and not wording: **R-08** org-level rulesets are not addressable under
  `/repos/{o}/{r}/rulesets/{id}` and the probe only ran against a personal repo;
  **R-09** `doctor` as specified cannot detect the two-surface control
  disagreement item 75 exists to fix; and the mock seam, since the transport is a
  subprocess and the test suite has no `vi.mock` precedent.

  Security: the spike probe echoed raw `gh auth status` into output the spike doc
  tells you to commit — that names every configured host, Enterprise included,
  plus token scopes. Now filtered to the scopes line. `NFR-02` gains path
  validation: array form prevents shell injection but does not sanitise the API
  path. **The requirement was hardened; the throwaway probe script was not** — it
  still interpolates `$REPO` unvalidated, which is acceptable for an
  operator-only spike and would not be in `src/`.

- **Spike design for item 26** at `docs/architecture/spike-26-github-api-shape.md`,
  with a throwaway probe at `scripts/spike-26-probe.sh` (verified not shipped —
  the `files` allowlist carries only `scripts/token-report.js` from `scripts/`).
  It tests one hypothesis that decides the item's reach: that GitHub exposes
  **two tiers** of readability — a coarse tier (`/branches/{b}`, its `protected`
  boolean, and `/rules/branches/{b}`) readable with ordinary repo read access,
  and a detailed tier (`/branches/{b}/protection`, `/rulesets`) that needs admin.
  If the coarse tier is readable without `admin:repo`, C-01 works for every user
  and only C-03 degrades; if not, `unavailable` becomes the normal case outside
  the scaffold's own CI and the item's scope needs reopening. The probe is run
  twice, with an admin token and a read-only token, and the delta is the answer.
  **The HLD deliberately waits on the results** — writing it first would design
  against an unverified API.

- **Backlog item 75** — the shipped `setup-branch-protection.sh` writes only the
  legacy `PUT /branches/{b}/protection` surface and is blind to rulesets, which
  are increasingly the default for new GitHub organisations. It ships to all 5
  profiles. Demonstrated on this repository — the specimen, not the problem,
  since the scaffold repo is deliberately not a governed project — where ruleset
  `protected-main` and the script's payload disagree on two controls at once
  (`require_last_push_approval` and stale-review dismissal), with the script
  reporting neither. The defect is that a shipped tool configures governance it
  cannot observe: harmless here, load-bearing in an adopting team's repo. The write-side twin of item 26 and sequenced
  after it: the read side must establish what "effective" means before the write
  side converges on it.
- **Backlog item 77 — placeholder-substitution audit of generated projects.**
  Audited by generating real projects and inspecting the output rather than
  reading templates. The mechanism is sound: identity, stack, commands and every
  generated file come out clean, and 48 of the 49 files containing `{{…}}` hold
  legitimate authoring slots or GitHub Actions `${{ }}` syntax. Three real gaps,
  all in the token map:
  **D1** `.claude/memory/project-context.md` ships with live `{{CURRENT_EPIC}}`
  and `{{SPRINT_NUMBER}}`, which `what-next.md` names as a Stage 0 halt signal —
  so `/what-next` tells a freshly-created project to run `/bootstrap` while its
  manifest says `bootstrapped: true`. Token-name drift: the map wires
  `{{EPIC_NAME}}` while the file uses `{{CURRENT_EPIC}}`, and the value already
  exists as `project.firstEpic`.
  **D2** `lifecycleStage` is collected, computed and stored, then overridden by a
  hardcoded `'Active Development'` literal — `--lifecycle-stage production`
  produces `context.md: production` and `CLAUDE.md: Active Development`.
  **D3** 8 tech-stack rows are hardcoded `N/A` and never asked, plus 3 hardcoded
  opinions (GitHub Actions, GitHub Projects, UNLICENSED); 21 of 34 tokens come
  from user input, 13 are constants.
  **D4** `{{RUNTIME}}` is a dead token.


## [0.14.0] - 2026-08-21

### Added
- **Generated projects now enforce a linear `feature → dev → main` workflow.**
  Work happens on `feature/*`, `fix/*`, `chore/*` or `docs/*` branched from
  `dev`; those merge to `dev` by PR; `dev` is promoted to `main` by a separate
  PR. `hotfix/*` from `main` is the single documented exception and requires a
  back-merge to `dev`. Three layers ship: the `pre-commit` hook refuses commits
  made while `dev`/`main` is checked out, a branch-flow CI workflow rejects
  illegal PR base/head pairings, and branch protection is documented as the
  only layer that actually prevents rather than warns.
- **`setup-branch-protection.sh` now ships to generated projects** at
  `.ai-scaffold/setup/setup-branch-protection.sh`, and is configurable:
  `--enforce-main=`, `--enforce-dev=` (both default `true`), `--status-checks=`
  and `--release-bypass=`. Required status-check names are no longer hardcoded
  — a required check that never runs blocks every pull request, so it must
  match what your CI actually reports.
- **Branch-flow CI workflow** ships inert at `.ai-scaffold/ci/branch-flow.yml`
  with copy instructions. It is deliberately not written into `.github/`, so it
  cannot collide with existing CI or surprise an `ais init` into an established
  repository.

### Changed
- **`ais create` now initialises `main` and `dev`, leaving you on `dev`.**
  Previously a new project had only git's default branch, so the shipped rules
  referenced a `dev` that did not exist and the hook's own error message told
  users to branch from it. The documented flow is now true on day one.
- **`release/*` branches removed from the generated-project model.** Promotion
  is a `dev → main` PR; there is no release-candidate branch to cut or merge
  back. The previous rule declaring `dev → main` blocked — a direct
  contradiction of this flow — is gone.

### Fixed
- **The pre-commit branch check never ran for the stackless `generic`
  profile.** It sat after the "no stack detected" early exit despite its own
  comment claiming it always runs. Once moved, a second bug surfaced: the
  template-state path exited 0 unconditionally, reporting a violation and then
  allowing the commit anyway. Both fixed.
- **Shipped rules pointed at `scripts/setup-branch-protection.sh`, which was
  never included in a generated project.** The reference now resolves.

## [0.13.0] - 2026-08-14

### Added
- **Skills can now bundle their own scripts.** `design-system` ships
  `scripts/check-tokens.sh`, wired with `allowed-tools` +
  `${CLAUDE_SKILL_DIR}` so it runs without a permission prompt. This makes
  ux-rules GH-10 (all colors use defined tokens) and GH-11 (no undefined
  tokens) deterministic instead of leaving two BLOCK-severity gates to an
  agent's judgement. A pilot — only mechanical steps belong in scripts.
- **Shellcheck gate in CI.** The scaffold's entire enforcement layer is shell
  (75 files) and had no static analysis. Now checked at `-S warning`,
  templates included.
- **laravel profile ships `phpunit.xml` + a smoke test**, matching the
  node/python/golang profiles, so `composer test` passes on day one.
- **`ais init` generates `tasks/lessons.md` and `CHANGELOG.md`** when a repo
  doesn't already have them, closing a dangling `CLAUDE.md` reference. Both
  are protected — an existing repo's files are never overwritten.
- **`token-budget-guard.sh` hook** makes the documented 300K/500K thresholds
  real: warns at 300K, blocks at 500K, escapable via
  `ECC_TOKEN_BUDGET_WARN_ONLY=1`.

### Fixed
- **laravel profile did not work at all.** Four defects, all pre-existing:
  the generated `composer.json` never shipped (missing from the npm `files`
  allowlist); its package name was a bare project name where composer
  requires `vendor/package`; it depended on `nunomadado/termwind`, which does
  not exist (typo for `nunomaduro`); and `laravel/framework ^11.0` was
  blocked by 7 security advisories. Now resolves clean on `^12.0`, and the
  app-lifecycle composer scripts that assumed an `artisan` skeleton this
  profile doesn't ship were removed. Verified end-to-end from a packed
  tarball: `composer install` exit 0, `composer test` passing.
- **python profile crashed on its own first documented command.**
  `pip install -e ".[dev]"` failed because hatchling's default wheel
  file-selection requires an importable package directory and the starter is
  a flat `test_smoke.py`. Added `bypass-selection = true`.
- **Branch names starting with `docs/` failed the pre-commit branch check**,
  despite `branching-rules.md` documenting `docs/*` as valid.
- **Two shellcheck findings**: a dead `case` pattern in
  `pre-bash-quality-gate.sh` (behaviour was never wrong — unreachable
  duplicate) and an unguarded `cd` in `pre-publish-smoke.sh`.
- **Templates no longer ship stray `apps/` and `.vscode/` directories.**

### Changed
- **Stack rule overlays are now path-scoped.** All 8 `.claude/rules/stacks/*.md`
  carry `paths:` frontmatter, so an overlay only enters context when a
  matching file is read. Previously every profile loaded all 8 unconditionally
  — a python project carried the Java, .NET, ColdFusion, PHP, Go and React
  rules every session. (Token-efficiency workstream T3.)
- **All 13 skills migrated to `<name>/SKILL.md`** so they are auto-discovered
  Agent Skills; previously only 4 of 13 were. Fixed the ~30 stale references
  this surfaced.
- **Release process documented correctly.** `branching-rules.md` described
  only the superseded manual `release/*` flow and never mentioned the
  fast-forward `Release` Action, which is what caused v0.12.0 to sit
  unpublished for 9 days. Manual flow is now marked emergency-only, and CI
  gained a `main`/`dev` version-drift check.
- **AI coding rules require the minimum sufficient change** — no speculative
  features, abstractions, or unrelated cleanup.

## [0.12.0] - 2026-08-06

### Added
- **New `token-budget-guard.sh` hook makes the documented 300K/500K token
  thresholds real instead of advisory-only.** `governance.md` previously
  stated outright that token management has "no hard enforcement." The hook
  reads the live session transcript size at each `Read`/`Grep`/`Glob`/`Edit`/
  `Write`/`MultiEdit` call, warns past 300K est-tokens (unchanged, suggests
  `/compact`), and now blocks past 500K est-tokens — escapable via
  `ECC_TOKEN_BUDGET_WARN_ONLY=1` for a legitimate long session. Fails open on
  any missing/unreadable transcript. Shipped in all 5 profile templates.
- **`ais init` now generates `tasks/lessons.md` and `CHANGELOG.md` at project
  root when a repo doesn't already have them**, closing a dangling reference:
  `CLAUDE.md`'s documented workflow (and `ais doctor`'s governance-skeleton
  check) expected these files even though `init` previously skipped them by
  design. Both are also now in `PROTECTED_PATHS`, so a repo's existing files
  are never touched — only filled in when genuinely absent.
- **`scripts/pre-publish-smoke.sh` gained named smoke coverage for the
  laravel and generic profiles** (previously only python/golang/node had a
  labeled section), closing the gap where 2 of 5 profiles had no dedicated
  gate. Smoke suite: 107 → 113 gates.

### Fixed
- **Branch names starting with `docs/` no longer fail the pre-commit branch
  check**, even though `branching-rules.md` has always documented `docs/*` as
  a valid branch prefix. Fixed in `.claude/hooks/pre-commit` and all 5
  profile template copies.
- **Templates no longer ship stray `apps/` and `.vscode/` directories** in
  all 5 profiles. Both were byte-identical duplicates of content that either
  belongs only at the repo's canonical root location (`apps/api/src/`,
  documented in `CLAUDE.md` as the reference example) or is already excluded
  from what ships to a generated project — dead weight in the package with
  no functional effect, now removed.

### Changed
- **AI coding rules now require every AI tool to make the minimum sufficient
  change.** The mandatory scope-discipline rule prohibits speculative features,
  abstractions, configuration, and unrelated cleanup, while preserving required
  validation, error handling, edge cases, tests, and documentation.

## [0.11.1] - 2026-07-30

### Changed
- **CI dependency audit now scopes to the published surface** (`npm audit
  --omit=dev --audit-level=high`). The shipped CLI has 0 vulnerabilities;
  auditing the full tree failed releases on dev-only tooling advisories
  (test/lint/build transitive deps) that never install for a consumer. The gate
  now audits exactly what reaches users; dev-tooling advisories are tracked via
  monthly review + Dependabot instead of a hard gate. See security-rules.md.

### Fixed
- **`--profile php` now works, and an unknown profile fails fast instead of
  crashing after the whole interview.** `php` was not aliased to `laravel` (the
  PHP profile), so `ais init --profile php` ran the full ~18-prompt flow and
  then threw a raw `Template profile not found` stack trace at `buildFilePlan`.
  Added `php` (and `laravel8`) → `laravel` aliases, and both `create` and `init`
  now validate the profile **before any prompt** — an unknown profile exits
  cleanly with the valid list and aliases (`profileHelpLine()`), no stack trace.
  Reported by a team member running `ais init --profile php`.

## [0.11.0] - 2026-07-16

### Fixed
- **laravel profile: a fresh project's first commit no longer fails
  pre-commit.** The generated `package.json` shipped no `typecheck` script and
  a `test` script of `php artisan test` — so the pre-commit hook's Node block
  (which runs on any `package.json`) hit "Missing script: typecheck" and tried
  to run PHP tests with no `artisan`/`vendor/` present, failing 2 checks on the
  very first commit. Made laravel's frontend `package.json` scripts consistent
  with the node profile's placeholder pattern (added `typecheck`, changed
  `test` to a placeholder — PHP tests run via the composer/PHPUnit path, not
  the Node block). A regression test now asserts every package.json-bearing
  profile defines `lint`/`typecheck`/`test` with a fresh-scaffold-safe test.
  Found during the pre-release all-profiles readiness sweep.

### Changed
- **One-button release flow — no more post-release sync or version/CHANGELOG
  drift.** Releases now run from a single `workflow_dispatch` (`Release`): it
  runs the gates, stamps the version + dates the CHANGELOG **on `dev`**
  (`scripts/prepare-release.sh`), fast-forwards `main` to that commit, and tags
  it (which fires publish). Because the bump lands on `dev` and `main` only ever
  fast-forwards, `main` is always an ancestor of `dev` — the `main→dev` sync is
  designed out (removed `post-release-sync.yml` and `scripts/sync-main-into-dev.sh`)
  and the recurring metadata drift (backlog item 57) can no longer happen. One-
  time repo setup (a `RELEASE_PAT` secret + a branch-protection bypass for that
  identity) is documented in `docs/setup/release-flow.md`. Closes items 47 and 57.

## [0.10.2] - 2026-07-16

### Fixed
- **Secrets scan in the shipped hooks now uses a valid gitleaks command.** Both
  `pre-commit` and `pre-commit-secrets` ran `gitleaks detect --staged`, which
  errors (`unknown flag: --staged`) on gitleaks v8.19+ — the `detect` scan form
  was replaced by the `git` subcommand. Any user with a current gitleaks
  installed got a failing pre-commit with a usage error on every commit. Fixed
  to `gitleaks git --staged --exit-code 1` (verified against gitleaks 8.30.1:
  passes on a clean staged tree, blocks a real secret) across all five profiles
  and the repo copies. A smoke gate now asserts the gitleaks command runs
  cleanly when gitleaks is installed, so a stale command can't slip through
  again.
- **Go profile quality gates are now real and shared across all profiles.**
  The hook, review, permission, command, and CI template files had drifted into
  Node-flavored defaults that ignored `go.mod`, so a generated Go project could
  pass pre-commit/pre-review without running Go verification. The shared
  profile files now detect `go.mod`, allow Go verification commands, run
  `go build ./...`, `go vet ./...`, and `go test ./...` from hooks/CI, and use
  stack-neutral `/start-task` and `/review` examples. Regression coverage
  asserts these files stay byte-identical across all five profiles and the
  pre-publish smoke verifies a generated Go project's pre-commit hook actually
  runs Go checks.

## [0.10.1] - 2026-07-16

### Fixed
- **Windows: generated `.claude/MEMORY.md` and `.claude/settings-overrides.json`
  were never created.** `buildFilePlan` computed each template's relative path
  with `path.relative()`, which emits backslashes on Windows, then used that
  path as an exact key in the forward-slash `GENERATED_FILE_MAP` (and the
  rename/exclusion lookups). On Windows every key missed, so the `.template`
  sources fell through to the "skip raw template marker" branch and their
  generated outputs were silently omitted — surfacing as two HIGH `ais doctor`
  failures on a freshly installed project. Normalized the relative path to
  posix (via the existing `toPosixPath` helper, which was already used in the
  manifest and dry-run planners but not here). Affects **all five profiles** on
  Windows, on both `create` and `init`. Regression test mocks `path.relative`
  to emit backslashes and asserts the generated files survive; a cross-profile
  test asserts both files appear in every profile's plan. Reported by a team
  member installing the golang profile on Windows.
- **Windows PowerShell install note.** Running `npx @lajin.m/ai-scaffold ...`
  in PowerShell failed to parse — PowerShell treats a leading `@` as the
  splatting operator, so the scoped package name blew up before `npx` ran
  (`SplattingNotPermitted`). The CLI can't fix this (the failure is in
  PowerShell's own command parsing, before `npx` launches), so the install
  sections of `README.md`, `HOW-TO-USE.md`, and `docs/cli-reference.md` now
  tell PowerShell users to quote the package name — `npx "@lajin.m/ai-scaffold"
  ...` — and note that a global install avoids the quoting entirely. Found by a
  team member installing on Windows.

## [0.10.0] - 2026-07-14

### Added
- **Per-command CLI reference (item 28).** New `docs/cli-reference.md` covers
  all 7 commands (`create`, `init`, `status`, `doctor`, `list`,
  `export-context`, `update`) with every flag, generated from the CLI's actual
  `--help` output rather than from memory, plus bare-shortcut routing and exit
  codes. Linked from the README's Command Reference section.
- **`ais export-context` — back up project memory before a delete-and-reinstall
  upgrade (item 56).** With `ais update` deferred until after the pilot phase,
  "delete the project and re-run `ais create`" is the accepted interim upgrade
  path — but that silently destroys `tasks/lessons.md` and `.claude/MEMORY.md`,
  the two files where a project's real, non-regenerable value accumulates.
  `ais export-context [dir]` copies those two files plus
  `.ai-scaffold/context.md`, `.claude/settings-overrides.json`, and
  `.claude/rules/` to `~/.ai-scaffold-backups/<project>-<timestamp>/` —
  **outside** the project directory on purpose, verified to survive the
  source project being deleted. `--out <path>` to override the destination.
  Deliberately a fixed, definite file list, not drift detection (that's item
  26, deferred alongside `ais update`). New "Before You Reinstall" README
  section. Ships via the existing `src/cli/` package glob — no new dependency.
- **`create` wires the git `pre-commit` hook on every new project (item 54).**
  Generated projects shipped `.claude/hooks/pre-commit`, but nothing installed
  it into `.git/hooks/`, so branch-name and lint gates only applied to commits
  made through Claude Code (`pre-bash-quality-gate.sh`) — a commit from a plain
  terminal bypassed them entirely. `create` now copies the hook into
  `.git/hooks/pre-commit` and sets it executable, right after the initial
  scaffold commit succeeds (installing it earlier would let the newly-wired
  hook block that very commit). Respects `--no-git`. Verified end-to-end: the
  hook allows the initial commit and any commit on `main`/`dev`/`master` or a
  well-formed `feature/*` branch, and genuinely rejects a malformed branch name
  (no commit object is created).

### Fixed
- **Docs audit for 0.10.0.** The README Command Reference table was missing the
  `list` command row (7 commands registered, 6 documented). The repo's own
  `CLAUDE.md` "Current State" section was six releases stale (still described
  the v0.8.1 milestone). The repo's own `.claude/skills/design-system.md` had 4
  broken `DESIGN_TOKENS.md` links with a doubled `.claude/skills/` prefix
  (hygiene item 46 — template copies were already correct; the repo copy now
  matches them byte-for-byte). The backlog misreferenced the pilot retro as
  item 52 after the renumbering (it is 55) and undercounted the smoke gates
  (99 → 105). All relative links across README, cli-reference,
  README.scaffold, HOW-TO-USE, and CONTRIBUTING verified to resolve.
- **Three verified defects in the shipped `pre-commit` hook, found while
  wiring it live for item 54** (previously silent — the hook was never
  invoked automatically, so these never fired):
  - The branch-name regex only allowed `feature|fix|chore|hotfix|release`
    with a required slash suffix — it rejected `main`, `dev`, and `master`
    outright. Since `git init` on this machine (and many others without
    `init.defaultBranch` configured) defaults to `master`, wiring the hook
    as-is would have blocked the *second* commit on every fresh project.
    Fixed to `^(main|dev|master)$|^(feature|fix|chore|hotfix|release)/...+$`
    across all five profiles and this repo's own copy (which had a related
    bug: its regex accidentally also allowed *bare* `feature`/`fix`/`chore`/
    `hotfix`/`release` with no slug, contradicting its own naming convention).
  - The Node/generic "Unit Tests" check ran `npm run test:unit -- --run`, but
    generated projects only define a `test` script (`node --test` for node,
    a stub for generic) — `test:unit` doesn't exist, so the check would FAIL
    on every commit. Fixed to `npm test`.
  - The Python "pytest" check ran `pytest tests/unit/ -v`, but the generated
    project's real test file is `test_smoke.py` at the project root and
    `pyproject.toml` already sets `testpaths = ["."]`. Fixed to bare `pytest`.
- **`dev`'s `CHANGELOG.md` was missing the `[0.9.0]` and `[0.9.1]` dated
  headings** that exist on `main` — the post-release `main→dev` sync uses
  `git merge -s ours` (ancestry-only, intentionally discards `main`'s content),
  so the heading-dating done on each release branch never made it back to
  `dev`; all that content sat undated under `[Unreleased]` instead. Restored
  from `main` (content was otherwise byte-identical). Tracked as hygiene item
  57 to fix the underlying process so this doesn't recur every release.

## [0.9.1] - 2026-07-13

### Added
- **`/review --lite` tiered review mode (T1).** One consolidated review pass in
  the main context instead of the five-subagent fan-out, for XS/S low-risk
  changes — same BLOCK/WARN/NIT report and verdict. Hard, non-negotiable
  escalation back to the full fan-out when the diff touches auth, sessions,
  permissions, tenant isolation, payments, data access, migrations, secrets, a
  new endpoint, or exceeds ~S / one architectural layer. Trims the ~5× fan-out
  cost on trivial work, never the guardrails on risky work. Shipped in
  `review.md` across all five profiles.
- **`npm run token-report` corpus measurement (T0).** Dependency-free, show-only
  report of the scaffold's context footprint: per-category tokens (always-loaded
  vs on-demand), largest files, and the `/review` fan-out floor. Baseline
  captured (~138K est-tokens; `CLAUDE.md` only 5% — the weight is commands 34% +
  rules 29%), so every token optimization is measured, not guessed.
  `scripts/token-report.js` ships in the package and a pre-publish smoke gate
  asserts it (`buildTokenReport` is unit-tested).

### Fixed
- **token-report counted the wrong fifth reviewer.** It listed `critic-agent`;
  `/review` actually fans out to backend, frontend, security, qa, **architect**.
  The unit test now asserts the exact five so the list cannot drift.
- **`dev` release metadata no longer lags the published CLI.** `package.json`,
  `package-lock.json`, and `.ai-scaffold.json` were stale at 0.8.8 after the
  0.9.0 release; aligned to the published version so promotion PRs never
  downgrade.

## [0.9.0] - 2026-07-12

### Added
- **Generated projects ship a one-page `constitution.md`.** A root-level,
  profile-aware source of truth that names the 10 non-negotiables and — its real
  job — **owns precedence and order** so an AI agent knows which rule wins on a
  conflict. Each point links to the detailed file in `.claude/rules/`; the
  constitution is a tie-breaker and index, not a second rulebook. Generated like
  `.claude/MEMORY.md` (single-source `buildConstitution`), kept at the project
  root, and protected on `init` (never overwritten if it already exists). The
  tenant-isolation line adapts to tenancy: conditional for single-tenant
  projects, a hard rule for multi-tenant ones.
- **Generated `CLAUDE.md` and `README` point to the constitution first.** Both
  entry points open with a "read `constitution.md` first" pointer across all five
  profiles, so the governance order is the first thing a human or agent sees.
- **Smoke + unit coverage for the constitution.** `pre-publish-smoke.sh` Gate 4d
  verifies the generated file exists, stays a one-pager (≤120 lines), is pointed
  to from `CLAUDE.md`/`README`, and carries the correct tenant line for both
  tenancy modes (checked against a packed tarball). `buildConstitution` has unit
  tests for the tie-breaker framing, resolving rule links, and tenant behaviour.

### Fixed
- **Generated README no longer contradicts the constitution-first model.** The
  header pointed to `constitution.md` but the "AI Workflow" section still called
  `CLAUDE.md` the source of truth. It now reads: constitution first (governance
  order — which rule wins on a conflict), then `CLAUDE.md` for the full operating
  guide. Fixed across all five profiles.
- **`create`/`init` no longer default to multi-tenant.** Defining
  `--no-multi-tenant` made commander default `multiTenant` to `true`, so a plain
  `ais create` produced a multi-tenant project (and tenant-scoping guidance)
  against the documented single-tenant default. The `--no-multi-tenant` flag is
  removed; `--multi-tenant` now opts in, matching `resolveWithDefaults`. The
  stale `--no-multi-tenant` example is gone from the README.
- **Generated projects no longer inherit the scaffold's identity or license.**
  The generated `README` footer credited the scaffold author (`AI Scaffold
  Community License - <year> Lajin M J.`) while shipping no `LICENSE` file, and
  the generated `package.json` set `"license": "AI Scaffold Community License"`
  (not a valid SPDX id). The footer now reads `© <year> <project display name>`
  and the `{{LICENSE}}` default is a neutral `UNLICENSED` the user replaces with
  their own. Author identity leaking through generic examples is gone too
  (`UX Lead (Lajin)` → `UX Lead`; bootstrap sample `Owner:` email →
  `owner@example.com`).

### Changed
- **Modernized Claude Code feature usage across agents, commands, and skills.**
  All 17 subagents now declare a `model` (Opus for architecture/security/
  verification/orchestration, Sonnet elsewhere — per `token-usage-rules.md`) and
  the five pure reviewers (`backend`, `frontend`, `security`, `qa`, `critic`) are
  restricted to inspection + verification `tools` (`Read`, `Grep`, `Glob`,
  `Bash`) — no `Edit`/`Write`/`MultiEdit`, so a reviewer reads code and runs
  checks but has no file-editing tools. All 35 slash
  commands gained `description` frontmatter so they show up with summaries in the
  `/` menu. The "Custom Skills" list is now honest: it distinguishes the four real
  auto-discovered Agent Skills (`<name>/SKILL.md`) from the reference docs that
  agents read by path. Fanned out to all five profiles.
- **Removed the remaining hardcoded organization name from scaffold files.**
  `.cursorrules`, `.github/copilot-instructions.md`, and the scaffold's own
  `CLAUDE.md` still named a specific company; genericized to "Project Team" /
  "AI development workflow" to match the rest of the (already-genericized)
  `.claude/` content. (These files are not copied into generated projects; this
  is repo-hygiene so browsing the scaffold shows nothing company-specific.)
- **`vitest` no longer scans git worktrees.** The scaffold's own worktree
  feature (`spawn_task`) checks out full repo copies under `.claude/worktrees/`;
  their nested `templates/` starters and duplicate suites were scanned by
  `npm test`, failing the run (and the pre-publish smoke's `npm test` gate)
  locally whenever a worktree was present. `vitest.config.js` now excludes
  `**/templates/**` and `**/.claude/**`. Repo-own tooling only — not shipped, and
  CI was unaffected.

## [0.8.8] - 2026-07-11

### Added
- **Node profile ships a real starter test.** The node template's `test` script
  was `echo "Configure..."` — a stub that "passed" while testing nothing. It now
  ships `test/smoke.test.js` (zero-dependency `node:test`) and `"test": "node --test"`,
  so a fresh node project passes a real test day-one, matching the python/golang
  profiles. Verified against a packed tarball. (Repo `vitest` run now excludes
  `templates/` so the starter file isn't scanned by the scaffold's own suite.)
- **Automated post-release `main→dev` sync.** After every release, `main`
  diverged from `dev` (release squash) and blocked the next release's
  `release:check` until a manual, error-prone sync. Now
  `scripts/sync-main-into-dev.sh` (`npm run sync:main-dev`) does a conflict-free
  `git merge -s ours origin/main` (ancestry-only, zero content change), opens a
  `main→dev` PR, and enables auto-merge with the **merge-commit** method (a
  squash re-breaks the ancestry). `.github/workflows/post-release-sync.yml` runs
  it automatically after "Publish to npm" (full auto-merge needs a `SYNC_PAT`
  secret; see the workflow header).

### Changed
- **Genericized shipped `.claude/` governance content.** Removed the fictional
  organization name (Techversant Infotech → "your organization", 175 refs) and
  example ticket IDs (`HIRE-###` → `PROJ-###`, 60 refs) from the shipped rules,
  agents, commands, skills, and templates across all five profiles — so a
  generated project is not taught from a specific different company's codebase.
  The deeper `apps/api/src` layer examples and Jira-tracker assumptions are a
  larger contextual pass, still tracked.

## [0.8.7] - 2026-07-10

### Fixed
- **Generated projects now ship a `.gitignore`.** `npm pack` hard-excludes any
  file literally named `.gitignore` from the tarball, so the published package
  carried none and `ais create` produced a git-initialized project with nothing
  ignored (a later `.env` / `node_modules` was committable). Templates now ship
  the ignore file as `gitignore` (no dot) and it is renamed to `.gitignore` on
  copy — preserving each profile's ignore rules. Verified against a real
  `npm pack` → install → create. Added a packaging-aware smoke gate (tarball
  must contain `templates/*/gitignore` and zero `.gitignore`) plus generated-project
  and unit regression tests. Same class as the v0.8.3 inert-hooks bug.

## [0.8.6] - 2026-07-10

### Added
- **`--dry-run --json` for `create` and `init`** — emits a machine-readable file
  plan (command, profile, target, counts, per-category file lists, and conflicts)
  and writes nothing, for CI/PR-review automation. `--json` implies
  non-interactive resolution, so it never drops into prompts. Covered by unit,
  E2E (write-nothing/target-preserved), and pre-publish smoke gates.
- **Release readiness guard** — `npm run release:check` verifies that `main` is
  already contained in the branch being promoted. CI runs it on PRs targeting
  `main`, so green tests cannot hide a conflicted promotion path.

### Changed
- Refactored `copy.js` (≈570→176 lines) by extracting `content-templates.js`
  (placeholder + generated content), `manifest.js` (`.ai-scaffold.json` /
  settings-overrides / managed-file records), and `dry-run-plan.js` (JSON plan
  serialization). No behavior change to generated output.

### Fixed
- **Broken doc links in generated projects.** `.claude/rules/ux-rules.md` and
  `.claude/skills/design-system.md` linked to
  `.claude/skills/ux-system/DESIGN_TOKENS.md` with wrong relative paths
  (`../../skills/...` escaped to repo root; `.claude/skills/...` doubled the
  path), so the link 404'd in every generated project even though the file ships.
  Fixed across all five profile templates. Added `scripts/check-generated-links.js`
  and pre-publish smoke Gate 4c so broken links / unresolved identity tokens fail
  the gate instead of shipping.
- Generated project READMEs now show real per-profile **install / dev / migration**
  commands instead of `N/A`: python `pip install -e ".[dev]"`, golang
  `go mod download`, laravel `composer install` / `php artisan serve` /
  `php artisan migrate`, node `npm install` / `npm run dev`. `copy.js` wires
  `{{INSTALL_COMMAND}}` / `{{DEV_COMMAND}}` / `{{MIGRATION_COMMAND}}` /
  `{{MIGRATE_COMMAND}}` through `commandOrNA(...)`; generic stays `N/A` unless the
  user provides explicit commands. Pre-publish smoke asserts the install command
  renders for the python and golang profiles.

## [0.8.5] - 2026-07-10

### Added
- **Python and Go stack profiles** — `--profile python` / `--profile golang`
  (with `py`, `python3`, and `go` aliases). Each ships its build file
  (`pyproject.toml` with a `[build-system]` + strict mypy config / `go.mod`),
  a runnable starter (`test_smoke.py` / `main.go` + `main_test.go`) so a fresh
  project passes `pytest` and `go test ./...` day-one, and profile-appropriate
  verification defaults (pytest/ruff/mypy; go test/vet/build). Build and starter
  files were added to the package `files` allowlist so they actually ship.
- `ais list [commands|agents|skills|rules]` — discover the installed scaffold
  assets without opening `.claude/` (supports `--json` and a target directory).
- README: a "How It Works" architecture diagram and a "Core 6 — Start Here"
  on-ramp so new users are not faced with all 35 commands at once.

### Fixed
- Generated project READMEs now render the real per-profile commands (e.g.
  `pytest`, `ruff check .`, `go test ./...`) instead of `N/A`, and no longer link
  to files the scaffold does not install (`.ai-scaffold/.env.example`,
  `HOW-TO-USE.md`, `CONTRIBUTING.md`). Pre-publish smoke now guards python/go
  README contents and fresh-Go verification.
- Synced the scaffold's own `.ai-scaffold.json` version to `package.json`; a test
  now keeps them in lockstep so the self-marker cannot silently drift again.

---

## [0.8.3] - 2026-07-09

### Fixed
- **Generated projects now get live Claude Code hooks.** A bare `settings.json`
  rule in the template `.gitignore` files matched `.claude/settings.json` at any
  depth; `npm pack` honors nested `.gitignore` files, so the hook-wiring
  `settings.json` was stripped from the published package and never copied into
  generated projects (hooks were installed but inert). The rule is now anchored
  to repo root (`/settings.json`), preserving app-config secret hygiene while
  shipping the wiring. Regression test added.
- **Scaffold manifest paths are now posix-normalized.** `managedFiles` in
  `.ai-scaffold.json` stored `path.join`/`path.relative` output, producing
  backslash paths on Windows that broke `doctor`/`status` drift checks
  cross-platform. Paths are normalized via `toPosixPath()`. Regression test added.

### Added
- **`create` ships a governance skeleton** so the shipped `CLAUDE.md` workflow
  references resolve: a clean starter `tasks/lessons.md`, `CHANGELOG.md`, and
  `tasks/todo` / `tasks/done` placeholders (generated, not copied — no scaffold
  content leaks). `init` leaves existing repos untouched.
- **`create` initializes git by default** and creates an initial scaffold commit
  when git is available. Use `--no-git` to opt out. Generated projects now also
  receive `.gitattributes` with union merge rules for append-only governance
  files such as `CHANGELOG.md` and `tasks/lessons.md`.
- **`doctor` is now a real gate.** It exits non-zero when a critical/high check
  fails, and adds checks for: Claude Code hooks wired in `.claude/settings.json`
  (catches the inert-hooks class of bug), verification commands configured, and
  governance-skeleton presence.

### Changed
- Reworded the shipped template `CLAUDE.md` and `ponytail-ladder.md` so they no
  longer point at files the default install does not ship (the `apps/api/src`
  reference example, `docs/process/task-size-policy.md`, `scripts/install-hooks.sh`,
  and `HOW-TO-USE.md`) — the docs now match what a generated project actually contains.
- Interactive setup now applies profile verification-command defaults too, so a
  selected Node/JavaScript profile no longer stores `test`, `lint`, `typecheck`,
  and `build` as `none` unless a user explicitly chooses a different profile.

---

## [0.8.2] - 2026-07-08

### Changed
- Reduced the published npm package surface by excluding template `docs/`,
  `tasks/`, and `_ai/` folders from the package allowlist.
- Kept internal template planning/history material in the source repository
  while preventing it from shipping in the npm tarball.
- Updated the pre-publish smoke gate so package checks fail if template
  docs/tasks/_ai folders are accidentally included again.

### Documentation
- Updated post-release TODOs and release history after the successful
  trusted-publishing `v0.8.1` release.

---

## [0.8.1] - 2026-07-08

### Added
- Added a managed-file ownership ADR to define scaffold-managed files, generated project context, optional pack files, and protected application files.
- Added real ESLint-based linting and repository JavaScript syntax checking.
- Added CLI tests for placeholder update safety and invalid setup-context validation.

### Changed
- Prepared the tag-based npm publish workflow for trusted publishing by moving the publish runtime to Node 24.
- Restored CI security gates with high-severity npm audit checks and gitleaks scanning.
- Made `ais update` a safe placeholder: dry runs report metadata, and real update attempts refuse to mutate files or `.ai-scaffold.json` until the update engine is implemented.
- Updated setup-value validation so invalid project type, compliance, stack, and lifecycle values are rejected instead of stored silently.
- Clarified generated-project CI expectations: AI Scaffold does not install project CI workflows by default.

### Fixed
- Fixed `doctor` to report invalid stored setup context values, not only legacy numeric prompt indexes.
- Removed the stale `.github/BRANCH-PROTECTION.yml` policy file that conflicted with the live branch-protection model.
- Documented the `v0.8.0` manual publish and tag-move recovery so future releases use new patch tags instead of re-pointing release tags.

---

## [0.8.0] - 2026-07-07

### Added
- Added generated `.ai-scaffold/README.md` and `.ai-scaffold/context.md` files to keep scaffold-owned setup context small and easy to inspect.
- Added richer install metadata to `.ai-scaffold.json`, including project, stack, risk, requirements, command, and installed pack context.
- Added setup prompt fields for lifecycle stage, data sensitivity, requirements source/path, and verification commands.
- Added doctor validation for numeric legacy prompt-choice values in generated setup context.

### Changed
- Made the default install core-only: `create` and `init` no longer install `.ai-scaffold/docs/`, `.ai-scaffold/tasks/`, or `.ai-scaffold/_ai/` by default.
- Decided against adding a public `--minimal` create option because the default install is now the core install path.
- Normalized setup prompt values so project type, frontend stack, profile, compliance scope, and related fields store stable values instead of prompt indexes.
- Updated README, HOW-TO-USE, placeholder-resolution docs, tests, and pre-publish smoke gates for the quieter default install surface.

### Fixed
- Fixed `doctor` so optional docs/tasks packs are not reported as missing in a healthy core-only install.
- Fixed generated settings and memory context so compliance scope supports arrays and normalized values.

---

## [0.7.1] - 2026-07-06

### Added
- Published the scoped npm package as `@lajin.m/ai-scaffold` with the `ais` CLI bin.
- Added the Node.js/JavaScript profile, including `node`, `nodejs`, `js`, and `javascript` aliases.
- Added template hook parity for all shipped profiles: `pre-secret-guard.sh`, `pre-dangerous-bash-guard.sh`, and `governance-file-guard.sh`.
- Added a project-memory safety policy to generated `.claude/MEMORY.md` output.

### Changed
- Reduced the default generated project root surface. Scaffold-owned docs, tasks, references, and support files now install under `.ai-scaffold/`.
- Kept existing-project `init` project-local and non-invasive by default.
- Updated smoke tests to verify clean root output, generated hook wiring, generated memory policy, and package contents.

### Fixed
- Fixed generated-template hook safety so projects created from the package receive the same starter safety layer as this repo.
- Fixed generated memory output so it forbids secrets, credentials, API tokens, production data, and client-confidential text unless explicitly approved.
- Repaired corrupted template path references introduced during the `.ai-scaffold/` namespacing cleanup.

---

### Changed
- **Tasks workflow restructured** — `tasks/todo.md` retired. Replaced with per-ticket files under `tasks/todo/<TICKET-ID>-<slug>.md`, archived to `tasks/done/` on completion. Eliminates the shared-mutable-state merge-conflict pattern observed during the Phase 1-4 audit work.
- **AI ephemera relocated** — `.claude/work/` is now the gitignored home for AI scratch / planning / intermediate state. Previously these landed in `tasks/todo.md`, mixing with project history.
- **Quality gates fail-closed** — `.claude/hooks/pre-review.sh` now exits non-zero when no checks are configured. Bypass via `PRE_REVIEW_ALLOW_UNCONFIGURED=1` (the template repo opts in by default; downstream projects remove this once `/bootstrap` configures real checks).
- **CI gracefully no-ops on the template** — every Node/PHP job in `.github/workflows/ci.yml` is now gated on `hashFiles('package.json')` / `hashFiles('composer.json')` so a fresh template clone passes CI; real checks activate once a stack is bootstrapped.
- **Template state explicit** — `README.md` and `CLAUDE.md` now carry a TEMPLATE banner so the unbootstrapped state is intentional, not a defect.
- **`/bootstrap` covers more files** — `.claude/commands/bootstrap.md` now lists `.env.example`, `.github/workflows/ci.yml`, and `.claude/hooks/pre-review.sh` among the files it modifies, so a successful bootstrap leaves the operational scaffold consistent.
- **Ladder-compliance wording** — verification report line for `Ladder compliance` now reads "stopped at rung `<N>`; higher rungs rejected because `<reason>`" instead of the misleading "walked 6 rungs per code unit". Aligns with the ladder's "first rung that answers, don't run all six" rule.
- **`/ponytail-debt` allowlist** — harvest now includes `*.sql` and `*.sh` (regex already supported `#` and `--` comment syntax; migrations and scripts are exactly where shortcut markers live). YAML excluded because it's config, not source code.

### Added
- **ai-scaffold CLI** — `bin/ai-scaffold.js` entry point using CAC v6 with subcommands: `create`, `init`, `status`, `doctor`, `update`. Handles template selection, conflict detection, staged copy, and bootstrap prompts.
- **Template profiles** — `templates/generic` (default) and `templates/laravel` (derived from generic + PHP/Laravel overlays). Generic profile is a full scaffold snapshot (`.claude/`, `CLAUDE.md`, `apps/`, `packages/`, `docs/`, etc.).
- **CLI core modules** — `src/cli/core/paths.js` (path resolution: CLI_ROOT, PKG_ROOT, TEMPLATES_DIR), `prompts.js` (interactive bootstrap collection), `file-plan.js` (staged copy plan + filter lists), `conflicts.js` (overlap detection), `copy.js` (staged fs copy), `version.js` (semver check).
- **Path resolution fix** — `PKG_ROOT` correctly resolves to repo root (3 `..` from `src/cli/core/`). Templates at `templates/<profile>/` are now reliably found regardless of where the CLI is invoked from.
- **Unit tests** — `src/__tests__/core.test.js` covering version semver check, prompt defaults, path lists, conflict report structure, and template-not-found error. All 8 tests pass.
- `CHANGELOG.md` (this file) — permanent record replacing the tracked `tasks/todo.md`.
- `tasks/todo/` and `tasks/done/` directories for per-ticket workflow files.
- `.claude/work/` directory (gitignored) for AI ephemera.
- `apps/api/src/middleware/error-handler.ts` — global `AppError → envelope` mapping (Finding 5).
- `Idempotency-Key` handling in the example route + service + migration (Finding 4).
- DB-transaction wrapper around `repo.create + audit.record` in the example service (Finding 6, atomicity).
- `docs/architecture/patterns/transactional-outbox.md` — pattern doc for durable side-effects (Finding 6, full pattern).
- `docs/setup/branch-protection.md` + `scripts/setup-branch-protection.sh` — Track 5 enforcement of branching-rules.md.
- `merge=union` driver in `.gitattributes` for `CHANGELOG.md`, `tasks/lessons.md`, `docs/architecture/adr/**` (thin Track 4).
- **Hook-based enforcement for H1-H8 hallucination guards** — three new agent-side hooks wired into `.claude/settings.json`: `pre-write-fact-check.sh` (PreToolUse, warns when an edit targets a file cited as `file:line` but not Read in this session; backing H1/H2/H7), `post-write-console-warn.sh` (PostToolUse, diff-based detection of new `console.log` / `print(` / `println!(` — also scans untracked files), `pre-bash-quality-gate.sh` (PreToolUse, runs `.claude/hooks/pre-commit` inline before `git commit` / `git push` lands). All three fail open in template state and are documented in `ai-coding-rules.md` §1 "Hook Enforcement" and `governance.md` "Enforcement Chain".
- **`/ponytail-audit` and `/ponytail-debt` commands** — curated integration of Dietrich Gebert's `ponytail` YAGNI-pressure toolkit, scoped to the scaffold's actual source-code paths and aligned with `/start-task --intensity`. Source: `https://github.com/DietrichGebert/ponytail` (MIT). See `.claude/rules/ponytail-ladder.md` for the rule and the ladder.

### Fixed
- Encoding fragility in code/config files — replaced em-dashes (`—`) and arrows (`→`) with ASCII (`-`, `->`) in `.yml`, `.sh`, `.json`, `.ts`, `.sql`, `.tf` files. Markdown unchanged (renders fine). (Finding 8)
- **`pre-write-fact-check.sh` was a no-op** — the transcript path encoding was wrong (URL-encoding `%2F`/`%2E` instead of Claude Code's leading-dash + slash-to-dash rule), so `TRANSCRIPT` was never set and the hook always failed open silently. The Read-detection regex also required `Read` and `file_path` to appear in flat sequence when the actual JSON nests them under `content[].input.file_path`. Both fixed; verified against a real session transcript with positive and negative cases.
- **`pre-write-fact-check.sh` env-var reconstruction removed entirely** — the first pass at the fix kept `CLAUDE_SESSION_ID` + `CLAUDE_PROJECT_DIR` reconstruction as a "fallback" on backward-compat grounds. The /review follow-up correctly identified this as a half-fix: the fallback IS the original failure mode. The hand-rolled path reconstruction has been deleted; the hook now reads `transcript_path` via `jq` first, falls back to `python3`, and fails open if neither is available. No third-tier env-var reconstruction exists.
- **`pre-write-fact-check.sh` duplicate-basename bypass closed** — Read detection matched `Read` tool_use blocks by `endswith(basename)` / `contains("/" + basename)`, and Cited detection matched `grep -qF -- "${FILE_BASENAME}:"`. The reviewer reproduced the bypass with a controlled transcript: target `src/a/foo.ts`, citation `src/a/foo.ts:9`, and a `Read` of `src/b/foo.ts` — STRICT mode exited 0 instead of blocking. In any repo with duplicate filenames, the hook was effectively a no-op. Replaced both basename matches with **exact canonical-path comparison**: a new `canon_path` helper resolves the agent's payload `file_path` to an absolute path against the hook's `$PWD` (realpath → python3 os.path.abspath → walk-up fallback chain), and the hook compares that against the absolute `input.file_path` of every `Read` tool_use block via `==`. The regex-fallback Read path was the same class of bypass and has been dropped. Cited detection now checks both the absolute path and the relative-to-cwd form (the latter because agents commonly cite in natural-language form like `.claude/settings.json:42`), but still as exact strings, not substrings. Verified against a controlled transcript reproducing the reviewer's case; STRICT mode now correctly blocks.
- **`post-write-console-warn.sh` skipped untracked files** — the early `exit 0` when `git diff` was empty ran before the untracked-file fallback, so freshly created untracked files were never scanned. Fixed; verified for TS/Python/Rust untracked files and STRICT mode.
- **`post-write-console-warn.sh` PHP support added** — the scope filter now accepts `.php` files and the pattern branch matches `var_dump(`, `print_r(`, `var_export(`, `dd(` (Laravel), `dump(` (Symfony/Laravel), and `error_log(`. Each pattern uses a word-boundary prefix `(^|[^a-zA-Z0-9_])` so `var_dump(` doesn't match the `dump(` substring — same substring-matching class of issue that the fact-check hook bypass fix removed. The final guidance line is now language-aware so PHP authors see `coding-standards.md prefers no var_dump/print_r/dd/dump in committed code` instead of the JS-flavored message.

---

## Pre-history (audit Phases 1-4 — merged on 2026-05-08)

Pre-CHANGELOG history captured retroactively. Detailed merge log below.

### Phase 4 (chore/scaffolding, commit `fe2beb6`) — Real scaffolding artifacts
- `.github/workflows/ci.yml` — 7-job pipeline (lint, test-unit, test-integration, build, audit, coverage, ci-passed gate)
- `.env.example`, `.editorconfig`, `.gitattributes`, `LICENSE`, `CONTRIBUTING.md`, `SECURITY.md`
- Layered example flow in `apps/api/src/`: route -> service -> repository -> domain
- `packages/domain/src/application.ts` (pure entity with state machine)
- `apps/api/migrations/0001_create_applications.sql` (reversible migration)
- `.claude/hooks/pre-review.sh` wired into `.claude/settings.json` as `UserPromptSubmit` hook for `/review`

### Phase 3 (chore/productivity, commit `bab1aa6`) — Productivity gaps
- `.claude/rules/definition-of-ready.md` — gates `BACKLOG -> IN PROGRESS`
- `.claude/commands/start-task.md` — 5-phase plan-and-confirm execution ritual
- `.claude/rules/manual-review-checklist.md` — Stage 7 four-question framework for human reviewers
- `.claude/commands/review.md` — extended from 3 to 5 reviewers (added qa-reviewer + architect)

### Phase 2 (chore/ai-coding-rules, commit `7893590`) — AI coding rules
- `.claude/rules/ai-coding-rules.md` — hallucination guards (H1-H8), plan-and-confirm protocol with the > 3-step threshold, production-grade mandate (P1-P8), AI-readability hard limits, verification mandate (V1-V7), drift prevention (D1-D4)
- 5-rule summary mirrored into `.cursorrules` and `.github/copilot-instructions.md`
- `CLAUDE.md` Operating Rules rewritten to lead with ai-coding-rules supremacy

### Phase 1 (initial scaffold + audit fixes, commit `b02f643`) — Foundation
- 12 specialised agents, 9 commands (incl. new `/bootstrap` + Stage 0 detection in `/what-next`), 9 skills, 10 templates, 9 rule files
- Reconciled internal contradictions (JWT phrasing, `_ai/generated/` tracking, `src/` layout)
- `tenant_id` rules now gated behind `{{IS_MULTI_TENANT}}`
- Snapshot/visual-regression testing documented in `testing-rules.md`

---

[Unreleased]: https://github.com/lajin-mohan/ai-scaffold/compare/main...HEAD
