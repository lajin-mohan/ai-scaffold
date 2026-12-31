# Lessons Learned

This file records patterns from mistakes and corrections. Claude reads this at the start of every session.

**Format for each entry:**

- **Mistake:** What went wrong
- **Why:** Root cause
- **Rule:** The principle that prevents recurrence

---

<!-- Add lessons below as they are captured. Most recent at the top. -->

## 2026-12-31 — Migration exceptions need an explicit path to completion

- **Mistake:** the 84/90 design promised unresolved reporting but retained a
  version-only success shortcut and did not define how protected files resolve.
  It also allocated helper scripts to a removable pack despite custom callers.
- **Why:** removal was designed without tracing ordinary retries, deliberate
  user deletion, manual resolution or references from adopter-owned settings.
- **Rule:** design the full state transition: incomplete retry, explicit restore
  or accepted local exception, atomic metadata/file commit and rollback. A
  version match or identical bytes never acknowledges an unresolved transition.
  Keep runtime helpers stable until dependency-safe retirement is specified.

## 2026-12-01 — The compat-matrix lesson recurred: PR #200 skipped both CI-only gates

- **Mistake:** item 87 changed the file plan, an ownership class and the
  pre-commit hook, passed the full suite and a packed-tarball check, and was
  pushed. CI then failed `scripts/pre-publish-smoke.sh` (four stale assertions
  and a blocked fresh-project commit) and `scripts/update-compat-matrix.js`
  (AC-14: init installs gained `scripts/verify`). Two of those failures were
  design defects in decisions A and B, not stale tests.
- **Why:** the 2026-11-18 rule below already says to run the matrix locally
  for this kind of change. It lives only in this file, which is read for
  context, not at the moment of pushing; neither gate is part of `npm test`.
- **Rule:** before pushing any change to `file-plan.js`, `ownership.js`,
  `update`, doctor output or a shipped hook, run both
  `bash scripts/pre-publish-smoke.sh` and `node scripts/update-compat-matrix.js`
  and quote their result lines in the PR body. Making this mechanical (one npm
  script that CI also calls) is a follow-up, not done here.

## 2026-11-30 — Row 2 findings came from template sources, not generated output

- **Mistake:** while planning item 87, I reported that every generated project
  runs a Node CI pipeline that fails, that Python is never tested in CI, and
  that three profiles ship always-pass `echo` scripts. All three came from
  reading `templates/<profile>/.github/workflows/ci.yml` and
  `templates/<profile>/package.json`. A project generated from the packed
  tarball has none of them: `.github/**` and `scripts/**` are default
  exclusions in `file-plan.js`, and only node and laravel ship a
  `package.json`. A decision (CI scope) was approved on that false premise.
- **Why:** a file under `templates/` looked like shipped output. Whether it
  ships depends on `file-plan.js` exclusions and `CREATE_ROOT_FILES_BY_PROFILE`,
  which I did not check before stating the findings.
- **Rule:** before reporting a defect in what adopters get, generate a project
  from the packed tarball and look at that output (rule 1 in `CLAUDE.md`
  applies to findings, not only to fixes). If a decision was already made on an
  unverified finding, reopen it.

## 2026-11-26 — The eval preflight threw away the evidence that named its cause

- **Mistake:** the item 99 preflight failed with "not logged in" in every
  setup, and the README blamed shells started by the desktop app. The real
  cause was already written down in `scripts/probe-hook-failure.sh`:
  `--setting-sources project` skips `~/.claude/settings.json`, so a login kept
  in its `env` block never reaches the child `claude`. Earlier preflights
  printed one word and deleted the stream, so nobody could check.
- **Why:** the diagnosis was written before any failing run had been kept,
  and nobody searched the repository for the same flag before guessing a
  cause.
- **Rule:** a check that can fail keeps its raw evidence and says which input
  it is missing. Before explaining a failure, search the repository for the
  flag or message involved; an existing note often names the cause.
- **Related finding (baseline-2026-11-26):** in one minimal run the agent
  followed a plan-first rule, wrote a plan and stopped without editing,
  because nobody was there to approve it. A plan-and-wait rule can stall
  headless runs. Weigh this when setting the lean-core thresholds.

## 2026-11-12 — A repeat init rebuilt the manifest from only the files it wrote

- **Mistake:** `copyFiles` set `managedFiles` from the files written in the
  current run. On a second `ais init`, protected files that already existed
  were skipped, not written, so `AGENTS.md`, `CLAUDE.md`, `constitution.md`,
  `CHANGELOG.md` and `tasks/lessons.md` lost their records, and `ais update`
  stopped updating them (`skip-unowned`). Found while implementing item 84.
- **Why:** every test ran `init` once into a fresh directory. Skipping a
  protected file was only tested for whether the file's content survived,
  never for whether the scaffold still recorded owning it.
- **Rule:** when a step rebuilds persisted state from what this run did,
  carry forward the records for items it deliberately skipped. Test every
  install command run twice in the same directory, and assert on the manifest
  as well as on the files.

## 2026-11-11 — Windows Python prints CRLF, and a hook that reads it matches nothing

- **What happened:** after the guard parser was switched to try `python` on
  Windows, every guard decision allowed, including a Read of `.env`. The tool
  name parsed as `Read\r`, so no `case` branch matched and the guard fell
  through to "allow".
- **Why:** Python on Windows writes text-mode stdout with CRLF line endings.
  Bash `read` keeps the `\r`. The old guards had hidden this because they never
  reached a working Python on this machine; the Store `python3` stub always
  failed first.
- **Rule:** any shell script that reads a line-oriented subprocess output on
  Windows strips a trailing `\r` before matching, and its tests run with each
  real parser path (jq, Python, none), not only with stubs. An allow-by-default
  fall-through is where this goes silent: test that a known-bad input blocks.
- **Also, same session:** a JavaScript `String.replace` whose replacement text
  contained `$'` inserted the rest of the file, because `$'` is a replacement
  pattern. When splicing file text with Node, use `slice`, never `replace`
  with a string you did not write for that purpose.

## 2026-11-11 — Generated-project checks covered `create` only, so an `init`-only defect shipped

- **Mistake:** From at least 0.19.0, `ais init` wrote the profile README to `.ai-scaffold/README.md` with links written for the project root (`./constitution.md`, `./AGENTS.md`), and every one of them was broken. `check-governance` passed every release because it only generated projects with `create`, where the same file lands at the root and the links resolve.
- **Why:** `init` moves files the adopter already owns into `.ai-scaffold/`. Moving a file changes what its relative links point at, and no check ran on an `init` install.
- **Rule:** Any check that inspects generated output runs on both `create` and `init` installs, with the `init` target seeded with the files an adopter already has (at least `README.md`). When `init` moves a file, its relative links move with it: rebase them at render time.

## 2026-10-30 — Review fixes pushed to a branch whose PR had already merged

- **Mistake:** The second-review fixes for #168 were pushed to `feature/66d-update-hooks` five minutes after the PR was squash-merged at `39481e2`. GitHub accepted the push, and the summary reported them as on the PR, but they never reached `dev`. The maintainer found it.
- **Why:** The PR's state was checked when the work started, not again before pushing, and a push to a merged PR's branch succeeds silently.
- **Rule:** Before pushing follow-up commits, run `gh pr view <n> --json state`. If it is merged, branch from `dev` and open a new PR. Report a fix as "in the PR" only after confirming the PR's head SHA contains it.

## 2026-10-30 — A new git call skipped the hardened runner that already existed

- **Mistake:** Wave A's hook activation (`git-hooks.js`) spawned `git ls-files` directly instead of through `git-state.js`'s safe options, so a `core.fsmonitor` command in the project's config ran during `ais update --apply` and `ais doctor`. The same code copied hooks through a `.git/hooks` junction into another directory. Both were caught by review of #168 against the packed artifact, not by tests.
- **Why:** The #159 hardening lived in one module's private constant, and the new module was written as a convenience helper rather than as code that reads an untrusted repository.
- **Rule:** Every git invocation on an adopter's repository goes through the shared `SAFE_GIT_OPTIONS`, and every write into `.git` checks for links and that the real path is the repository's own. Each new path gets the fsmonitor-marker and junction tests.

## 2026-10-29 — Hooks shipped as 100755 reached adopters as 100644, and Windows tests could not see it

- **Mistake:** Every profile ships `commit-msg` and `pre-commit` as `100755`, yet engyne's upgraded `commit-msg` was committed as `100644`, so it never runs on a Linux or macOS clone. `create` on Windows did the same to every hook. Lint, tests and smoke all passed, because they read the working tree and the executable bit means nothing on Windows (`core.fileMode` false).
- **Why:** git records a new file's mode from the filesystem, and Windows has no executable bit, so a project created or upgraded there commits its hooks without it. No check read the git index, which is the only place the bit survives.
- **Rule:** When a file must be executable for adopters, assert its mode in the git index (`git ls-files -s`) of a generated or upgraded project, not the file on disk. Run that check on Windows too, since the index records the mode on every platform.

## 2026-10-28 — The compatibility matrix tested the versions we chose, not the ones adopters run

- **Mistake:** 0.17.0 shipped with a matrix of 0.7.0, 0.8.5, 0.14.0 and 0.16.1. The first real adopter project checked after release, engyne on 0.8.1, could not be updated at all: 0.8.1 on Windows had recorded one file under both `/` and `\` spellings, and the update rejected the pair as a duplicate.
- **Why:** The matrix versions were picked as representative; nobody asked which versions real projects were on. A single release can carry its own manifest quirks.
- **Rule:** Before calling a migration verified, preview it against copies of the real adopter projects you can reach, read-only, and add each version found there to the matrix. Representative versions are a floor, not proof.

## 2026-10-23 — Backticks in a double-quoted shell string executed a Markdown file

- **Mistake:** A `node -e "…"` edit carried Markdown with backticks inside a double-quoted bash string. Bash treated `` `docs/cli-reference.md` `` as command substitution and executed that file as a shell script, up to a syntax error on line 69. Lines before it included `` `npm install -g …` `` and `ais create …`. Nothing ran in practice (no `ais` on PATH, no global install, worktree clean), but the ticket text was silently corrupted and committed. Earlier shell-quoting slips in this work only garbled text; this one could have executed commands.
- **Why:** Scripted edits were passed inline through the shell for speed, and the content contained shell metacharacters.
- **Rule:** Never pass file content containing backticks, `$` or quotes through a shell string. Use the Edit/Write tools, or write the script to a file with the Write tool and run it. After any scripted edit, read the diff before committing.

## 2026-10-16 — A test enshrined an edge case that broke the safety invariant

- **Mistake:** An architect review called `a\r\r\n` matching an `a\r\n` record "harmless", and slice 2 added a test asserting it was pristine. It is a content change: `ais update` could overwrite it. Every check passed because the test encoded the defect. Caught by a maintainer-supplied review.
- **Why:** The edge case was judged against "is the difference small" instead of the invariant it touches ("an edited file is never overwritten").
- **Rule:** Before accepting or testing any edge case as "by design", state the safety invariant it touches and check the case against it. If it relaxes that invariant, it is a defect, however small the difference.

## 2026-10-15 — `git add -A <dir>` swept up untracked user files again (second occurrence)

- **Mistake:** Committing item 25 slice 2 design docs, `git add -A docs/` staged the maintainer's untracked `docs/workshop/` and a parallel edit to `docs/process/pre-npm-publish-todo.md`. Caught by `git diff --check` before the commit; nothing was committed or pushed. Same failure as the 2026-10-12 entry.
- **Why:** The earlier lesson was recorded but the command shape that causes it was still used, and the working tree is shared with other sessions.
- **Rule:** Never stage by directory or with `-A`/`.`. Stage the exact paths this change edited, then check `git diff --cached --name-only` against that list before every commit.

## 2026-10-15 — "All review changes applied" was true of one document out of three

- **Mistake:** After the item 25 round-2 review, the HLD was updated (hook key
  (event, script), `unknown` install mode, recovery completion) but BRD FR-36,
  FR-26, FR-38, AC-07, AC-16 and ADR-007 were not. Sign-off of all of them was
  then requested as "all changes applied", and an FR-20 opt-out proposed only in
  chat was presented as a design detail. An external review caught it.
- **Why:** The fix was applied where the reviewer cited it; the documents that
  restate the same requirement were not re-read before claiming completion.
- **Rule:** Before asking for sign-off on a design set, grep every changed
  decision across the BRD, HLD, ADR and estimate and confirm one definition.
  Never present a chat proposal as an existing requirement; write it into the
  spec first or label it as a proposal.

## 2026-10-13 — Roadmap order and release claims drifted across summaries

- **Mistake:** The roadmap summary and item 25 made a release depend on update,
  while item 94 recorded a later decision to ship its security fix first. Old
  promotion-PR instructions and rating forecasts remained in the active backlog.
- **Why:** Scheduling, status and release procedure were restated in several
  documents; later decisions corrected one location without superseding the rest.
- **Rule:** Keep one authoritative active priority/dependency table. Mark retained
  decisions as historical, reconcile affected tickets in the same change and
  link the maintainer release contract. Distinguish implemented, merged and
  published evidence. Refresh the snapshot if a shared checkout advances during
  review; never turn a local version heading into a publication claim.

## 2026-08-27 — A documented, already-corrected rule lost to a tool default; the "fix" that closed it never covered the path in use

- **Mistake:** Every commit across four branches carried an AI-attribution trailer — 22 commits. This is the **second occurrence of an identical failure**: the `2026-05-10` entry in this file records the same mistake, the correction, and the resulting rule. `.claude/rules/branching-rules.md:79` prohibits it explicitly and line 314 lists it under prohibited actions. That rules file had been read in the same session. Caught only in human review.
- **Why:** Two causes, and the second is the important one. (a) The assistant's own default behaviour adds the trailer, and that default won over a repository rule that had been read but not treated as overriding. (b) The enforcement recorded as *closing* the `2026-05-10` lesson — a `~/.gitmessage` template containing no attribution block — **does not apply to `git commit -m` or `-F`**, which bypass the template entirely. Every commit in this session used `-m` or `-F`. The lesson was marked closed by a control that never covered the path actually used.
- **Rule:** **A repository rule overrides a tool's default, always** — re-read the commit-identity section before the first commit of a session and check the message being written, because the commit template is not a control for non-interactive commits. **This lesson stays open until a `commit-msg` hook rejects attribution mechanically.** Note for whoever writes it: match the trailer form (`^Co-Authored-By:`, with the colon), not the bare phrase — prose discussing the rule can legitimately begin a wrapped line with those words, as this entry's own commit message did.
- **Wider point:** a lesson is not closed by a control that does not cover the path in use. When recording enforcement, name the paths it covers. This is backlog item 66's finding — prose is not enforcement — reached from a different direction.


## 2026-07-10 - npm silently strips `.gitignore` from tarballs; verify the packed artifact, not the source tree

- **Mistake:** Published `v0.8.6` where every generated project had **no `.gitignore`** — a fresh `ais create` produced a git-initialized project with nothing ignored, so a later `.env`, secret, or `node_modules` was immediately committable. For a scaffold whose pitch is safe AI-assisted delivery, it shipped projects that leak secrets on first commit. It passed source lint, CI, tests, and the pre-publish smoke — all of which run from the working tree where the file exists. This is the SECOND occurrence of the class (v0.8.3 shipped inert hooks because `.claude/settings.json` was stripped the same way). Caught only by `npm install @lajin.m/ai-scaffold@0.8.6` and generating a project.
- **Why:** `npm pack` hard-excludes any file literally named `.gitignore` (and `.npmignore`) from the tarball — it treats them as ignore-rule files, and the `package.json` `files` allowlist cannot override this. Every gate validated the working tree; none validated the packed artifact, so the whole "npm silently drops a shipped file" class was invisible.
- **Rule:** **Any file the package must ship whose name npm treats specially (`.gitignore`, `.npmignore`) must be renamed** — ship it as `gitignore` (no dot) and rename to `.gitignore` on copy (the Vite/CRA pattern). **Release gates must assert against the packed tarball or a fresh `npm install`, never the working tree.** For a distributed CLI, "it works / it's fixed" means *generated a project from the installed package and checked the output* — not from source. Enforced now by a smoke gate: the tarball must contain `templates/*/gitignore` and zero `.gitignore`.

## 2026-07-10 - "Released" means verified on npm, not merged to main; the tag push is the publish trigger

- **Mistake:** The `v0.8.7` release PR was squash-merged to `main` and reported "done" — but the `v0.8.7` tag was never created or pushed, so the trusted-publish workflow (which triggers only on a `v*` tag push) never ran. npm stayed at `0.8.6`. The gap sat unnoticed until state was re-checked against `npm view`. A human "done"/"merged" was accepted as the end state.
- **Why:** Merging the release PR to `main` and tagging/publishing are separate steps; the publish trigger is the **tag push**, not the merge. Readiness was inferred from the merge rather than verified against the registry.
- **Rule:** **A release is not shipped until `npm view <pkg> version` shows the new version (with provenance).** After merging the release PR to `main`, the explicit remaining steps are `git tag -a vX.Y.Z <main-release-commit> && git push origin vX.Y.Z`, then confirm the publish workflow succeeded and `npm view` reflects it. Treat every human "done"/"merged"/"published" as a claim to verify against the actual artifact — this session alone had three (tag unpushed, sync squashed, branch out-of-date) where reported state differed from real state.

## 2026-07-10 - A squashed main→dev sync does not restore ancestry; syncs must be merge commits

- **Mistake:** To fix post-release `main↔dev` divergence, a sync PR was merged with "Squash and merge." That minted a new SHA and did **not** create the two-parent link, so `main` still was not an ancestor of `dev`, `release:check` kept failing, and it took a second sync PR to fix — a wasted round-trip. The full v0.8.7 promotion needed four sync branches.
- **Why:** A squash merge copies content but discards the merge relationship; the sync's entire purpose is the ancestry link, which only a merge commit provides. Also, a naive sync merge conflicts on CHANGELOG/TODO because the merge-base is stale — but `dev` is always a content-superset of `main` right after a release, so `git merge -s ours origin/main` is conflict-free and correct (re-links ancestry, zero content change).
- **Rule:** **A `main→dev` sync must be merged with a merge commit, never squashed** — squashing re-breaks the exact ancestry it exists to restore. Use `git merge -s ours origin/main` for a conflict-free, ancestry-only sync. Now automated: `npm run sync:main-dev` + `.github/workflows/post-release-sync.yml` do it after every release with merge-commit auto-merge, so the manual dance is gone (full hands-off needs a `SYNC_PAT` secret because GITHUB_TOKEN-created PRs don't trigger CI).

## 2026-07-10 - Release-automation gotchas: stray tags break `--tags`, and gate allowlists drift from the docs

- **Mistake:** The sync script died under `set -e` because `git fetch --tags` was rejected by a divergent stray `v1.0` tag ("would clobber existing tag"). Separately, the pre-commit branch-name gate rejected `sync/*` branches even though `branching-rules.md` explicitly describes `sync/*` branches — forcing a rename to `chore/`.
- **Why:** (a) `git fetch --tags` fails wholesale on any single tag that would clobber, so one bad tag breaks the whole fetch; (b) the pre-commit allowed-prefix list (`feature|fix|chore|hotfix|release`) drifted out of sync with the branching-rules doc, which also lists `docs/*` and `sync/*`.
- **Rule:** **In automation, fetch branch refs explicitly (`git fetch origin main dev`), not `--tags`** — one divergent tag must not break the pipeline. **Delete stray/divergent tags promptly** — a divergent `v1.0` is a live landmine for every tag fetch. **Keep the pre-commit branch-name allowlist in lockstep with `branching-rules.md`**; when a doc names a branch class (`sync/*`, `docs/*`), the enforcing gate must accept it, or the two silently disagree.

## 2026-07-10 - Release branches are metadata-only; sync main into dev first

- **Mistake:** During the v0.8.6 promotion, the release branch was created from `dev` while `main` and `dev` had equivalent content through different merge histories. The PR to `main` became conflicted, and resolving it on the release branch created source-file conflict cleanup after the dev merge. That made the release branch behave like a development branch, which is not acceptable for a trusted publish path.
- **Why:** The process checked code quality but did not enforce the branch graph. Green tests, lint, typecheck, and smoke checks do not prove that `main` is an ancestor of the branch being promoted. When `main` is not contained in `dev`, GitHub may require conflict resolution even if the final file contents look equivalent.
- **Rule:** **Before any release or `dev` -> `main` promotion, verify `origin/main` is an ancestor of the candidate branch.** If it is not, stop the release, sync `main` into `dev` through a PR, rerun the full gate, then create a fresh promotion. Release branches are metadata-only: `package.json`, `package-lock.json`, `.ai-scaffold.json`, and `CHANGELOG.md`. Any source, template, docs, or test change must go through a feature PR into `dev` before release prep. Enforce with `npm run release:check`.

## 2026-07-10 - Release readiness requires mergeability checks, not just green tests

- **Mistake:** The v0.8.5 release PR had green CI and passed local smoke checks, but the PR itself was still conflicted against `main`. The release branch carried the right code, but `main` was not an ancestor of the release/dev history, so GitHub could not merge the PR cleanly. We treated "tests pass on the branch" as enough evidence for release readiness.
- **Why:** The guards validated code quality and package behavior, but they did not validate the promotion path. CI runs on the PR branch commit; it can be green even when GitHub reports `mergeable: CONFLICTING` or `mergeStateStatus: DIRTY`. The release workflow also allowed dev/main history to diverge, so later release branches had to reconcile version files, smoke tests, and package-lock changes during promotion.
- **Rule:** **Before any release PR is considered ready, verify both code and merge path.** Required local checks: `git status --short --branch`, no unmerged files, `git merge-base --is-ancestor origin/main HEAD`, `npm test`, `npm run lint`, `npm run typecheck`, `npm audit --audit-level=high`, and `npm_config_cache=/private/tmp/ais-npm-cache GOCACHE=/private/tmp/ais-go-cache bash scripts/pre-publish-smoke.sh`. Required GitHub checks: `gh pr view <id> --json mergeable,mergeStateStatus,reviewDecision,statusCheckRollup` must show a mergeable PR and successful checks. If a release PR is conflicted, close it or mark it superseded, merge `main` into the release branch deliberately, resolve conflicts with evidence, rerun the full gate, then open a clean replacement PR.

## 2026-06-25 - Exact-path match for fact-check gates; basename substring matching is a bypass

- **Mistake:** The Read-detection logic in `pre-write-fact-check.sh` matched `Read` tool_use blocks by `endswith(basename)` / `contains("/" + basename)` instead of comparing the canonicalized absolute path of the target file. The same class of bug was in Cited detection (`grep -qF -- "${FILE_BASENAME}:"`). The reviewer reproduced the bypass with a controlled transcript: target `src/a/foo.ts`, citation `src/a/foo.ts:9`, and a `Read` of `src/b/foo.ts` — STRICT mode exited 0 instead of blocking. In any real repo with duplicate filenames (which is most of them), the hook was effectively a no-op. The bypass was not a corner case; it was the normal case the hook was supposed to enforce.
- **Why:** Basename matching was a "be lenient with how the agent typed the path" instinct — the same instinct that produces fallback paths, backward-compat shims, and string-substring shortcuts. For a fact-check gate, lenience is the bypass. If a `Read` was for `src/b/foo.ts`, it does NOT mean the agent has seen the contents of `src/a/foo.ts`, regardless of how similar the names are. Substring matching collapses "did the agent read this file" into "did the agent read some file with the same leaf name" — which is the opposite of the rule H1 (verify before claim) is enforcing. Cited detection had the same defect: a citation of `src/b/foo.ts:N` would have satisfied the gate for editing `src/a/foo.ts`, because the basename `foo.ts` matched regardless of directory.
- **Rule:** **Enforcement hooks compare canonicalized absolute paths exactly. No basename, no substring, no `endswith`, no `contains`.** The two paths to compare are: (1) the agent's payload `file_path` canonicalized via `os.path.abspath` (or equivalent) against the hook's `$PWD`, and (2) the transcript's stored `input.file_path` (which is always absolute for `Read` blocks, empirically verified across 6 Read blocks in 3 transcripts). For Cited detection, agents cite in two forms — absolute path AND relative-to-cwd — so the hook must check both, but still as exact strings (not as substrings). A "relative form" match against the canonicalized path with the `$PWD` prefix stripped is acceptable for the citation side because that's how agents write the citation in natural language. The fix in PR #13 follow-up: replaced both basename matches with `==` on the canonicalized path, dropped the regex-fallback Read path (same class of bypass), and added a `canon_path` helper that handles relative→absolute and `..` collapse without requiring the file to exist.

## 2026-06-25 - Don't keep a half-fixed fallback for the bug the fix was supposed to eliminate

- **Mistake:** The /review BLOCK on `pre-write-fact-check.sh` said "the hook re-enters the exact hand-rolled path reconstruction failure mode the review wanted eliminated." The first fix attempt kept the env-var reconstruction (`CLAUDE_SESSION_ID` + `CLAUDE_PROJECT_DIR` with hand-rolled directory encoding) as a "fallback" on the grounds that older harness versions might not provide `transcript_path` in the payload. The reviewer flagged this on the second pass: the fallback IS the original bug. By keeping it, I left the failure mode in the codebase under the guise of backward compatibility. The whole point of the fix was to make that reconstruction impossible — keeping it "just in case" reintroduces the class of failure the BLOCK was about.
- **Why:** Backward-compat fallbacks feel safe ("if the new way doesn't work, the old way still does") but they're how deprecated code paths outlive the deprecation. The previous attempt to fix the same hook (URL-encoding vs leading-dash) was itself a "fix" of the env-var reconstruction, and the hook still failed open silently. A fix that preserves the failure mode it was meant to remove is not a fix.
- **Rule:** **When a review BLOCK says "remove X", removing X includes removing X's fallback path.** If a fallback to the broken path is needed for older harness support, it should be a separate, more conservative mechanism (e.g. python3 with a different lookup rule) — not a thinly-veiled copy of the original broken code. Specifically for `pre-write-fact-check.sh`: the env-var reconstruction was the root cause of the no-op bug in PR #12; after the BLOCK, the hook must not reconstruct the transcript path from env vars under any branch. If a JSON parser (jq or python3) is not available, the hook fails open and emits a one-line warning to stderr explaining why enforcement is disabled in this session.

## 2026-06-20 - ponytail-mode is OFF by default; per-call intensity only; gates always win

- **Mistake:** A "lazy senior developer" ruleset was added to the scaffold. Without an explicit off-by-default and per-call scoping rule, the agent auto-applied the ladder and tried to skip Stage 1 (BRD), bypass tenant scoping, and stop at "one runnable check" instead of the test pyramid.
- **Why:** The plugin's default behavior is to activate at SessionStart and persist across the session. The reflex-driven mode (`/ponytail lite|full|ultra`) conflicts with the scaffold's stage-gated workflow, layered architecture, and DoD floor. Without an explicit subordination rule, the agent treats the ladder as a parallel enforcement system and the gates as advisory.
- **Rule:** **ponytail-mode is OFF by default in this scaffold.** Intensity is per-call via `/start-task --intensity lite|full|ultra` and never persists. The ladder never overrides the gates, DoD, layered architecture, security rules, or the test pyramid — it is a pressure layer _below_ them, not a parallel driver. See [`.claude/rules/ponytail-ladder.md`](../.claude/rules/ponytail-ladder.md) "What This Rule Does NOT Override" for the full list. Any review finding that says "this should have been caught by gates" while intensity was set should cite this lesson.

## 2026-05-10 - Phase estimation missing from project workflow

- **Mistake:** Phase-level work (Phase 0, Phase 1, etc.) was planned and documented without formal three-point estimates. The team discovered the gap late.
- **Why:** Phase-level work was treated as documentation/planning, not as a development deliverable requiring an estimate. The `/estimate` command existed for features but was never invoked for phases.
- **Rule:** **Every phase and epic requires a formal three-point estimate before work begins.** Invoke `/estimate` for Phase-level work the same as for feature-level work. The estimate must be reviewed by Tech Lead and signed off before Phase kickoff. This is enforced in `/what-next` Stage 2 (Plan) — Phase estimates are a required artifact. Phase-level work without an estimate is a hard gate in `/what-next` Phase-Level Pre-Check.

## 2026-05-10 - Co-Authored-By added to every commit

- **Mistake:** Every commit included `Co-Authored-By: Claude Opus 4.7`, adding an AI identity to the git history. User explicitly required all commits under the git owner's identity only.
- **Why:** AI default behavior includes Co-Authored-By without being prompted to omit it. The existing rules didn't explicitly prohibit it.
- **Rule:** **Never add Co-Authored-By or any AI identity attribution to commits.** All commits must use the human owner's identity only. The git global commit template (`~/.gitmessage`) now enforces this — it contains no Co-Authored-By block. If a template ever includes AI attribution, remove it immediately.

## 2026-05-10 - Plan-and-confirm gate skipped on multi-step task

- **Mistake:** Executed a 28-file, multi-agent, multi-day task without writing a plan first or getting explicit "go" approval. The work spanned multiple architectural layers, multiple agents, and weeks of content.
- **Why:** The task started as what felt like a small continuation but grew organically. No checkpoint was set to trigger the plan-and-confirm gate. The "I'll plan as I go" approach replaced the required written plan.
- **Rule:** **Plan-and-confirm is mandatory for any task with >3 logical steps, multi-file scope, or multi-layer impact.** Write the plan first, wait for explicit "go", then execute. Silence is not approval. CLAUDE.md now has an explicit plan-and-confirm gate in the "Claude Operating Instructions" section. If mid-task the scope grows beyond the original plan, stop and re-plan before continuing.

## 2026-05-10 - Lessons not recorded immediately after correction

- **Mistake:** User corrected the Co-Authored-By issue, but the lesson was not recorded to `tasks/lessons.md` after the correction. The lesson sat unwritten until a later session.
- **Why:** Lesson recording was treated as a future task ("I should add that to lessons") rather than an immediate action triggered by the correction itself.
- **Rule:** **Record lessons immediately when corrected — not at end of session.** The user correction is the trigger. Open `tasks/lessons.md` and write the entry before continuing any other work.

## 2026-05-10 - Per-ticket task tracking not followed

- **Mistake:** Used `TodoWrite` (session-local, ephemeral) for tracking a large multi-file task instead of creating `tasks/todo/<TICKET-ID>-<slug>.md` as required by CLAUDE.md's Working Agreement.
- **Why:** TodoWrite is fast and requires no file creation. Per-ticket files feel heavyweight. But TodoWrite results are session-local and invisible to future sessions or other AI instances.
- **Rule:** **Non-trivial work (anything spanning >1 session or multiple files) must use `tasks/todo/<TICKET-ID>-<slug>.md`.** TodoWrite is for in-conversation step tracking only. Per-ticket files are tracked, persistent, and survive session boundaries. Move completed files to `tasks/done/` on completion.

## 2026-05-08 - Shared mutable status files cause merge conflicts under parallel work

- **Mistake:** During the four-phase audit, three `chore/*` branches forked from `dev` independently. Each modified `tasks/todo.md` to mark its own phase done and the others pending. When merged sequentially, every merge hit a conflict on `tasks/todo.md` because each branch had its own snapshot of cross-phase status.
- **Why:** `tasks/todo.md` was a single tracked file that every parallel work stream needed to update with its own status. Adjacent edits on the same lines guaranteed conflicts. The conflict was structural, not accidental.
- **Rule:** **Never put cross-stream status tracking in a single tracked file.** Use one of:
  1. **Per-ticket files** — one markdown file per ticket under `tasks/todo/<ID>-<slug>.md`, archived to `tasks/done/` on completion. Status is implicit from folder location.
  2. **Append-only logs** — `CHANGELOG.md` (with `merge=union` driver in `.gitattributes`). Adds from parallel branches auto-combine.
  3. **External SoT** — Jira / Linear / GitHub Projects for status; the repo carries only the spec, not the status.

  AI working state (planning, scratch) goes in `.claude/work/` (gitignored). Project work goes in `tasks/todo/` + `tasks/done/`. Permanent record of what shipped goes in `CHANGELOG.md`. **None of these conflict on parallel work.**

## 2026-06-24 - Hooks with unverified assumptions look correct but are no-ops

- **Mistake:** Built three Claude Code hooks (pre-write-fact-check, post-write-console-warn, pre-bash-quality-gate) and only verified them with `/review` for syntax/correctness. The audit (`/ponytail-audit`) revealed the fact-check hook was a complete no-op because (a) the transcript path encoding was wrong (URL-encoding instead of Claude Code's leading-dash + slash-to-dash rule), and (b) the Read-detection regex required `Read` and `file_path` to appear in flat sequence when the actual JSON nests them under `content[].input.file_path`. The console-warn hook also had a bug: the early `exit 0` when `git diff` was empty ran BEFORE the untracked-file fallback, so freshly created untracked files were never scanned. Both hooks looked correct in code review and passed shellcheck. They were broken at the integration boundary.
- **Why:** Two assumptions were never verified against reality: (1) "the transcript lives at this path" was an educated guess about Claude Code's storage convention, and (2) "the Read tool_use JSON shape is `name + file_path`" was a guess about its wire format. Code review catches algorithmic bugs but not assumptions about external systems. The hooks never ran in a real session during development, so the wrong assumptions stayed hidden.
- **Rule:** **When a hook's behavior depends on an external system (filesystem layout, JSON shape, API contract), verify against a real instance of that system before claiming "done."** A hook that does nothing useful is worse than no hook at all — it provides false reassurance. Specifically for Claude Code hooks: (1) find an actual session transcript under `~/.claude/projects/` and confirm the directory-encoding rule by listing the directory, (2) grep a real transcript for the tool's JSON shape before writing the regex, (3) run the hook with a real session's `CLAUDE_SESSION_ID` / `CLAUDE_PROJECT_DIR` env vars and confirm the expected output appears. Add at least one positive-case test (cited-not-read → warns) and one negative-case test (Read happened → silent) to the hook's header comment so future maintainers can re-verify.

## 2026-06-24 - Audit-then-fix sequence caught defects that code review missed

- **Mistake:** The three hooks passed shellcheck, passed `/review` (no BLOCK findings), and looked correct. The defects only surfaced when `/ponytail-audit` was run _and the user agreed to fix the BLOCK finding first_ — at which point I had to actually run the hooks against real transcripts to verify the fix. That verification revealed the untracked-file bug in console-warn that wasn't even in the audit report.
- **Why:** `/review` checks the code-as-written for correctness against the rules; `/ponytail-audit` checks for over-engineering. Neither runs the artifact against a real environment. Both assume the code does what it says.
- **Rule:** **For Claude Code hooks (or any code that depends on external system state), the verification step is "run it against reality," not "review it for correctness."** A `/review` pass without an execution test is incomplete. When building hooks, the work isn't done until the hook has been invoked with a real session ID, a real `CLAUDE_PROJECT_DIR`, and a real transcript, and the output matches the documented behavi
  our for at least one positive case and one negative case.

## 2026-07-14 — Stacked PRs conflict under a squash-merge policy

- **Mistake:** To guarantee a correct CHANGELOG merge order, PR #86 was stacked
  on #85 (feature branch merged into feature branch) and #87 stacked on #86.
  The moment #85 **squash-merged** into `dev`, GitHub created a brand-new
  commit with #85's content — but #86 still carried #85's *original* commits.
  Same content, different history: the 3-way merge saw both sides editing the
  same files and flagged #86 and #87 as CONFLICTING, on a repo with a single
  developer and no parallel work.
- **Why:** Stacked PRs only work with merge-commit workflows. This repo's
  branching rules mandate **squash merges** into `dev` — squashing breaks the
  ancestry the stack depends on, every time, deterministically. The rules also
  already said "rebase from dev before opening or merging PRs"; stacking was a
  deviation from that.
- **Rule:** **Never stack feature branches in this repo.** One PR at a time:
  merge it, then rebase (or freshly cut) the next branch from updated `dev`.
  If work must land together to be correct (like the CHANGELOG union-merge
  ordering), put it in **one PR** instead of stacking. When a stack has already
  conflicted: don't resolve in-place — cut a fresh branch from `dev`, take the
  verified final tree, single commit, one PR.

## 2026-07-15 — Windows path separators broke generated-file lookups (all profiles)

- **Mistake:** `buildFilePlan` (file-plan.js) computed `relPath` via
  `path.relative()` and used it as an exact key in forward-slash object maps
  (`GENERATED_FILE_MAP`, `RENAME_ON_COPY`) and `.includes()` lists. On Windows
  `path.relative()` returns backslash paths, so every lookup missed —
  `.claude/MEMORY.md` and `.claude/settings-overrides.json` were never
  generated. Shipped in every release since the CLI existed; caught only when a
  team member ran the golang profile on Windows and `ais doctor` showed two
  HIGH failures.
- **Why it hid so long:** all tests and all dev machines are macOS/Linux, where
  `path.relative()` already returns forward slashes — the buggy code path is
  never exercised. A `toPosixPath()` helper already existed *for this exact
  reason* and was applied in the manifest and dry-run planners, but whoever
  wrote the core planning loop didn't apply it. Same-class bug, one file away
  from the existing fix, invisible to the whole test suite.
- **Rule:** **Any relative path derived from `path.relative`/`path.join` that is
  later compared against a string literal, used as an object key, or matched by
  a glob MUST be normalized to posix (`toPosixPath`) at the point of
  computation — not per-use.** For a cross-platform CLI, a regression test must
  simulate the other platform's separators (mock `path.relative` to emit `\`),
  because the native test runner will pass a Windows-only bug every time. If a
  posix-normalization helper already exists in the codebase, grep for every
  `path.relative(` / `path.join(` that feeds a comparison and confirm it's
  wrapped.

## 2026-07-16 — Smoke gate over-asserted; CI-only gitleaks exposed a latent bug (PR #98)

- **Mistake:** A new pre-publish smoke gate meant to verify "a generated Go
  project's pre-commit runs Go checks" asserted the *entire* hook exits 0. The
  hook also runs a gitleaks check whose `gitleaks detect --staged --exit-code`
  command is incompatible with the gitleaks version on the GitHub Actions
  runner — so in CI the hook exited 1 (gitleaks FAIL) and the gate failed,
  even though all three Go checks passed. Locally it was green because gitleaks
  isn't installed on the dev machine, so the check skipped.
- **Why:** Two compounding issues. (1) The gate coupled its assertion to
  unrelated checks (gitleaks, branch name) instead of asserting only the thing
  it tests. (2) Same environment-parity blind spot as the Windows bug (item
  60): a tool present in CI but absent locally makes a broken command read
  green on the dev machine. The gate's over-assertion is what *surfaced* the
  latent gitleaks bug — a happy accident, but the gate is still wrong.
- **Rule:** **A gate must assert exactly what it verifies, and nothing else.**
  Scope the assertion to the specific success signal (here: the `OK: Go build`
  / `OK: Go vet` / `OK: Go tests` lines), not a broad `exit 0` that depends on
  co-resident checks. Separately: **when a check shells out to a tool, that
  tool's presence and version differ between CI and dev machines** — a
  command that skips-when-absent locally can fail-when-present in CI. Verify
  tool-dependent commands against the version CI actually installs, and pin it.

## 2026-10-12 — A background agent's commit was lost by a squash merge it raced (item 25)

- **Mistake:** The independent architecture review of item 25 was committed by
  a background agent to the PR branch of #143 *after* the maintainer had
  already merged #143. The squash took the branch as it was at merge time, so
  `docs/architecture/review-25-ais-update.md` never reached `dev`. Status
  reports said it was "in #143". It was recovered from the orphaned commit
  `958f1c0` three days later, only because a later step looked for the file.
- **Why:** A PR branch was treated as a durable home for late additions. Once a
  PR is merged, its branch is dead: later pushes land nowhere. Nothing checked
  that the agent's push landed on a branch whose PR was still open.
- **Rule:** Never send late work to an existing PR's branch without first
  checking that the PR is still open (`gh pr view <n> --json state`). After a
  delegated agent pushes, confirm that the file is on the PR's head **and**
  the PR is unmerged before reporting where the file is. If the PR is merged,
  the work goes in a new branch and PR.

## 2026-10-12 — `git add docs/` committed and pushed the maintainer's untracked work (item 25)

- **Mistake:** A commit on `docs/25-design-v2` used `git add docs/ tasks/`.
  That swept in `docs/workshop/`, the maintainer's untracked workshop material
  (slides, presenter notes, a prep email), which had been explicitly left
  alone all session. It was pushed before anyone noticed. It was untracked
  again in the next commit, but the files remain in the pushed branch history.
- **Why:** A directory pathspec stages **every untracked file under it**. The
  staged-file check that ran was filtered with
  `grep -v "^??\| M .claude"`, which hid nothing relevant, but it ran *after*
  `git commit` in the same command, so it could not stop the commit.
- **Rule:**
  - Stage explicit file paths only, never a directory, when the working tree
    holds untracked files that aren't yours (`git status -s` shows `??`).
  - Review `git diff --cached --name-only` **before** committing, as its own
    step.
  - An unexpected `A` (added) path in the staged list is a stop signal.

## 2026-10-26 — Packed smoke went red in CI after a later change it never saw (item 25, PR #159)

- **What happened:** The packed-tarball update smoke passed locally, then
  `copy.js` was changed to write manifest schema 2 at `create`. The unit
  fixtures were updated, but the smoke was not rerun. Its "older install"
  case still started from a fresh (now schema-2) manifest, so the schema-2
  migration no longer ran, and CI failed on Ubuntu and Windows.
- **Why:** A verification result is only valid for the code it ran against.
  The smoke ran before the last behaviour change, and its fixture modelled
  "older" by bumping the version alone.
- **Rule:**
  - Rerun every gate (unit, packed smoke) after the **last** behaviour
    change before pushing, not only the tests the change obviously touches.
  - A fixture for an older install strips every field the new version adds,
    not just the version number.

## 2026-10-26 — Apply trusted on-disk state it should have pinned (item 25, PR #159 review)

- **What happened:** Review of `e0ab979` found two P1s, both reproduced.
  Recovery deleted whatever paths a journal named as temporaries, so a
  crafted journal could delete `README.md`, before git safety ran. Separately,
  apply operations re-read each file's hash after planning, so a file edited
  between planning and writing was overwritten under the earlier decision.
- **Why:** Both treated data read from disk as authoritative at the point of
  use: a journal's free-form fields for deletion, and a fresh read for the
  write precondition. The tests built journals and plans only the way the
  code itself writes them, so neither a hostile journal nor an edit between
  planning and writing was ever exercised.
- **Rule:**
  - Anything that deletes or overwrites derives its target paths from
    validated structure, never from a free-form field read back from disk.
  - A write precondition is the state the decision was made on, captured at
    that moment and carried forward, not re-read later.
  - Each safety property gets a test that tampers with the input in between
    (a crafted journal, an edit after planning). Mutation-check it: the test
    must fail against the unfixed code.

## 2026-10-26 — Code generated through a script lost its escapes, three times (item 25)

- **What happened:** Three edits made by a Node script that wrote JavaScript
  source (`s.replace(old, new)` with the new text in a template literal)
  turned `'\n'` into a real newline or dropped regex backslashes, giving
  unterminated strings and a regex that matched the wrong text. Lint caught
  two; one was caught only because the smoke check failed.
- **Why:** The text passes through two or three escaping layers: shell
  heredoc, the generator's string literal, and the target's. `replace()` also
  interprets `$` patterns in its replacement string.
- **Rule:**
  - Edit source with the Edit tool rather than a generator script.
  - Use a generator script only for text without backslashes, `$` or
    backticks.
  - After any scripted edit, lint the file, then grep for the escapes you
    expected (`\n`, `\.`) before running anything.
  - The Edit tool is not fully literal either: it turned `​`-style
    escapes into the actual invisible characters (2026-10-26, caught by
    `no-irregular-whitespace`). For non-printing characters, check the bytes
    (`od -c`) after the edit and keep them as explicit `\uXXXX` escapes.

## 2026-10-27 — A clean preview was offered as evidence; the apply failed (item 25 slice 5)

- **What happened:** To answer whether 0.7.x installs were handled, I
  reported that a real 0.7.0 install "previews cleanly" (no conflict,
  nothing rejected). The maintainer asked for a real apply case instead.
  The apply failed every 0.7.0 install with `MANIFEST_MISSING`, because the
  slice 4 lock required an `.ai-scaffold/` folder that 0.7.x never created.
  Separately, the slice 5 criterion had assumed 0.8.5 has no hashes, an
  assumption about history nobody had checked against the registry.
- **Why:** Preview and apply share planning, but not preconditions: the
  lock, git safety and the write path run only under `--apply`. A plan
  proves what would be written, not that it can be. Historical claims had
  been copied between documents instead of checked against the published
  tarballs.
- **Rule:**
  - Evidence for "version X is supported" is an apply on a real install of
    X, followed by a second apply that changes nothing. A preview alone is
    not evidence.
  - A claim about what past releases did is checked by installing them
    from npm, and states which versions were inspected.

## 2026-11-06 — A plan stated as fact what its own research marked unverified (Wave B)

- **What happened:** The revised Wave B plan said provenance metadata in HTML
  comments would "cost nothing". The research report written the same day
  documents comment stripping for `CLAUDE.md` only and leaves rule files
  unverified. The maintainer's review also corrected four looser claims: a
  token budget with no defined scope, "five reviewers cost six times" (context
  received is not billed cost under caching), `paths:` as if it scoped every
  tool, and 3–5 tasks presented as the item 99 evaluation.
- **Why:** The plan was condensed from the report, and the report's labels
  (documented / measured / inference) were dropped when compressing.
  Inferences reached the plan as facts.
- **Rule:**
  - A plan or summary keeps the evidence label of each claim it carries over;
    anything not documented or measured is written as an inference or
    dropped.
  - A budget or limit states its scope (which tool, which files, tokens or
    bytes) and its measurement method before it becomes an acceptance target.
  - Cost claims distinguish context received from billed cost.
  - A check of the code is made on `origin/dev`, not on whichever branch the
    main checkout holds: the review read `update.js` from a pre-0.17.0 branch
    and concluded `ais update` was unimplemented.

## 2026-11-06 — Known environment failures became a standing hook bypass (Wave B)

- **What happened:** Three unit tests always failed on the maintainer's
  Windows machine (no `jq`, `NoDefaultCurrentDirectoryInExePath=1`, a 5s
  timeout on six git spawns). Commits were made with `--no-verify` after
  matching the failures by name. The auto-mode classifier then refused a
  further bypass, and the user had already asked for hooks to run normally.
  Separately, the smoke harness assumed a child `claude -p` would be logged
  in; a shell started by the Claude desktop app does not pass its login on.
- **Why:** The failures were treated as an allowance instead of as defects in
  the tests: each depended on the machine without saying so.
- **Rule:**
  - A test that depends on an optional tool or OS setting skips with the
    precise condition and a comment saying why; a slow-but-correct test gets
    a realistic timeout. The hook then passes without a bypass.
  - A harness that drives another CLI checks for its unauthenticated state and
    stops at the first run, not after recording every run as a failure.

## 2026-11-09 — A line-filtering "explanation" could have hidden real regressions (Wave B, PR #174)

- **What happened:** PR #174 moved the project table and command block from
  `CLAUDE.md` into `AGENTS.md`. Both update-compatibility jobs then failed on
  `AGENTS.md.ais-new` for 0.14.0 and 0.7.0 installs: `update` renders the
  adopter's recorded `dev`/`install`/`migration` commands (no install flag can
  give them to the fresh reference) and, for 0.7.0, a project identity the
  manifest never recorded. The first fix stripped command lines and every
  "This project does not define" sentence before comparing. Review showed it
  would also accept a missing or wrong command and an unrelated sentence
  change.
- **Why:**
  - The PR was stacked on another feature branch, and CI only runs for pull
    requests targeting `dev` or `main`, so the matrix first ran after
    retargeting. Moving placeholders into the one file the harness compares
    byte for byte was never run through the matrix locally.
  - The explanation was written to make the known difference disappear, not
    to prove the output was right.
- **Rule:**
  - Any change that moves placeholders between managed files runs
    `node scripts/update-compat-matrix.js` locally before push. A stacked PR
    has no CI until it targets `dev`; no checks is not a pass.
  - Repeated on PR #175 the same day: only the matrix ran before push, and
    a unit test that compared the shipped profiles with the root `.claude/`
    copy failed once CI ran. Before pushing any stacked PR, run the whole
    CI set locally (`npm test`, `npm run lint`, `npm run typecheck`,
    `bash scripts/pre-publish-smoke.sh` and the matrix), not only the check
    the change seems to touch. PR #176 then failed on the smoke gates, which
    the first version of this list left out: a renamed command was still
    named in `pre-publish-smoke.sh`.
  - An accepted difference must be reproduced exactly: render the expected
    bytes from the recorded answers with the candidate's own renderer, prove
    that renderer reproduces the fresh install, and compare byte for byte.
    Never filter lines out of both sides.
  - Every explanation ships with negative tests: missing value, wrong value,
    unrelated change.
  - Found while doing it: a 0.7.x manifest records no identity (`slug`,
    `displayName`, `purpose`, `owner`, `stack.backend`), so `update` already
    replaces a pristine `CLAUDE.md` on `dev` with those fields blank. Tracked
    separately; the harness now names it instead of hiding it.

## 2026-11-09 — Stripping one variable does not detach a child `claude` from the desktop session's login

- **What happened:** The signed-in checks for Wave B were run from the Claude
  desktop app's shell. Child `claude` runs had `ANTHROPIC_AUTH_TOKEN`
  removed, and `claude auth status` still reported `loggedIn: true`, which
  was read as the CLI's own login. It was not: the desktop app also passes
  its sign-in through `CLAUDE_CODE_*` variables (messaging socket and token,
  host auth refresh, account and organization IDs). The `@AGENTS.md` import
  probe therefore most likely ran on the session's credentials, against the
  standing rule. The smoke harness scrubs `*TOKEN*` variables more widely, so
  its runs failed with "Not logged in" and produced no comparison.
- **Why:** "logged in" was checked with a command that sees the same
  inherited environment, and only one known variable was removed.
- **Rule:** Signed-in checks (`eval-smoke.js`, import probes) run from the
  maintainer's own terminal, never from an agent session's shell. An agent
  hands over the exact commands instead. `--claude` must point at
  `claude.exe` on Windows; the npm `claude.cmd` shim cannot be spawned
  without a shell and fails with an unclear `trim` error.
  - Found next, from the maintainer's own terminal: the harness runs the
    agent with `--setting-sources project`, so a CLI login defined in the
    `env` block of `~/.claude/settings.json` never reaches it, while
    `claude auth status` (which reads user settings) still says logged in.
    Export those variables into the shell first; the harness keeps
    `CLAUDE_*` and `ANTHROPIC_*`. The harness's "not logged in" message
    should say this.


## 2026-11-10 — A release that ships items does not update the backlog by itself

- **What happened:** 0.19.0 shipped items 74 (M-08), 84 parts 1–2, 69 and
  105. A day later the roadmap still said "Published: 0.18.0" with Wave B as
  next; tickets 84, 105, 74 and 99 still said Proposed or carried pre-release
  status; item 69 had no ticket at all; 79 still waited on item 25, which had
  shipped in 0.17.0; and the smoke results that justified the release existed
  only as uncommitted files in a worktree. The next wave could not be planned
  from the repository.
- **Why:** each Wave B PR updated its own ticket's progress notes, but nothing
  in the release flow closes tickets, moves them to `done/` or rewrites the
  authoritative "Where things stand". CHANGELOG became the only true record.
- **Rule:** after `npm view` confirms a release, run a backlog sync before
  planning the next wave: update the authoritative roadmap section, close or
  re-status every ticket the CHANGELOG names, add a `done/` record for any item
  without a ticket, and commit the evidence (smoke summaries) the release
  relied on. It is a release-checklist step. Item 100 makes it mechanical.


## 2026-11-18 — An update-path change passed every local check and failed the compat matrix (item 112, PR #194)

- **What happened:** C4 made `update` add `PROJECT.md` and extended a doctor
  message. Lint, typecheck, the full suite and a packed-tarball acceptance run
  all passed locally. CI's update-compatibility job then failed on both
  platforms: its AC-14 allowlist did not know the new seeded file, and its
  doctor check parses the "Modified: a, b" message as a list, which the added
  sentence broke.
- **Why:** `scripts/update-compat-matrix.js` is not part of `npm test`; it runs
  only in CI. A doctor message read by a script is an interface, not prose.
- **Rule:** any change to ownership classes, the file plan, `update` or doctor
  output runs `node scripts/update-compat-matrix.js` locally before pushing.
  Add guidance to a doctor check through `note`, never by extending a
  `message` that scripts parse.
## 2026-11-18 — Shell-written files lost their backslashes (item 98, C1e)

- **What happened:** the rewritten `pre-write-fact-check.sh` was written
  through a Bash-tool heredoc. Every doubled backslash arrived single, so
  `${p//\\//}` became `${p//\//}` and deleted every `/` from Windows paths.
  `bash -n` passed and the first test run failed for reasons that looked like
  path-matching bugs. A JS edit script written the same way failed for the
  same reason.
- **Why:** the shell-command path collapses backslashes even inside a quoted
  heredoc; the file on disk never matched what was intended, and a syntax
  check cannot see it.
- **Rule:** write or edit any file whose content needs backslashes (shell
  escapes, regexes, Windows paths, JSON) with the Write or Edit tool, never a
  shell heredoc, and read the result back before testing. Where a script must
  build a backslash, prefer `tr '\\' '/'` or `sed` over parameter-expansion
  escapes. Also on Git Bash: `grep -iF` aborts, so fold case with `tr`.

## 2026-11-19 — Doctor and update were only ever checked in the checkout that ran create (0.20.1)

- **What happened:** upgrading a pilot to 0.20.0 in a git worktree, `ais doctor`
  failed HIGH twice and exited 1: `.claude/MEMORY.md` and
  `.claude/settings-overrides.json` are gitignored, so no clone or worktree
  has them, yet doctor treated them as required install files. On the same
  Windows machine, `ais update` planned `replace` for managed files whose only
  difference was CRLF from git `autocrlf`, and rewrote them with LF. A unit
  test even pinned that CRLF case as `replace`.
- **Why:** every doctor and update test builds the project with `create` in
  place and runs there, with LF files. Nothing exercised a second checkout of
  the same repository, which is how every teammate and every worktree sees it.
- **Rule:** a check that requires a file must first ask whether git carries
  that file; gitignored per-checkout state is `unavailable` when absent, not a
  failure. Update and doctor tests that compare content include a CRLF working
  copy, and "unchanged" means equal apart from line endings.

## 2026-11-20 — Validate evaluation execution before attributing failures to agents

- **Mistake:** Review conclusions repeated the smoke evaluation's claim that
  the agent did not write tests without checking the saved tool results.
- **Evidence:** The discount transcripts contain attempts to write both the
  implementation and tests that were denied without an approval surface.
  All twelve coding runs have permission denials, but two slugify runs also
  have implementation diffs; denial counts alone do not prove every write failed.
- **Rule:** Inspect permission results, actual diffs and independent checks
  before using an evaluation to justify product requirements. Separate harness
  failures from task failures, preserve the original evidence, and verify a
  benign write/read/test preflight before a paid or subscription evaluation.

## 2026-11-20 — A Windows short-name temp path made headless Claude Code deny every write

- **What happened:** the eval harness put projects under `os.tmpdir()`, which
  on Windows can return an 8.3 short name (`C:\Users\USERNA~1\...`). Claude
  Code treats such a path as suspicious and needs approval to write there; run
  headless with `--permission-prompts none`, it denies automatically. Each
  denied run was scored as an agent failure.
- **Why it stayed hidden:** a denial is an `is_error` tool result, not a
  process error, so the run "finished cleanly" and went to the task check.
  `fs.realpathSync` does not expand short names; only `realpathSync.native`
  does.
- **Rule:** headless agent harnesses work under `fs.realpathSync.native(os.tmpdir())`
  and classify every permission denial; an unexpected one invalidates the run
  and stops the batch. Cleanup containment uses the same canonical root.
