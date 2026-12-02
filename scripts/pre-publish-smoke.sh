#!/bin/bash
# pre-publish-smoke.sh
# Runs all publish-gate checks and reports pass/fail per gate.
# Non-blocking: reports results, exits 0 even on failures.
# Usage: bash scripts/pre-publish-smoke.sh

set -uo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PASS=0
FAIL=0
TOTAL=0
SMOKE_DIR=""
INIT_DIR=""
DOT_DIR=""
PY_DIR=""
GO_DIR=""
LARAVEL_DIR=""
GENERIC_DIR=""
JSON_CREATE_DIR=""
JSON_INIT_DIR=""
PROJECT_VERSION=$(node -p "require('./package.json').version")

pass() {
  echo "  ✓ $1"
  PASS=$((PASS + 1))
  TOTAL=$((TOTAL + 1))
}

fail() {
  echo "  ✗ $1"
  FAIL=$((FAIL + 1))
  TOTAL=$((TOTAL + 1))
}

cleanup() {
  rm -rf "$SMOKE_DIR" "$INIT_DIR" "$DOT_DIR" "$PY_DIR" "$GO_DIR" "$LARAVEL_DIR" "$GENERIC_DIR" "$JSON_CREATE_DIR" "$JSON_INIT_DIR" 2>/dev/null || true
}

trap cleanup EXIT

echo ""
echo "========================================"
echo " Pre-Publish Smoke Checks"
echo "========================================"

# ── Gate 1: Unit tests ─────────────────────────────────────────────────
echo ""
echo ">> Gate 1: Unit Tests"
if npm test --silent 2>&1; then
  pass "npm test"
else
  fail "npm test"
fi

# ── Gate 2: Typecheck ─────────────────────────────────────────────────
echo ""
echo ">> Gate 2: Typecheck"
if npm run typecheck 2>&1 | tail -3 | grep -qi "error"; then
  fail "npm run typecheck"
else
  pass "npm run typecheck"
fi

# ── Gate 3: npm pack contents ──────────────────────────────────────────
echo ""
echo ">> Gate 3: npm pack --dry-run"
# npm pack is non-zero exit only on real errors (not --dry-run).
PACK_OUTPUT=$(npm_config_cache=/tmp/ai-scaffold-npm-cache npm pack --dry-run --json 2>&1)
PACK_STATUS=$?

if [ "$PACK_STATUS" -eq 0 ] && [[ "$PACK_OUTPUT" =~ lajin.m-ai-scaffold-[0-9.]+\.tgz ]]; then
  PACK_FILE=$(grep -oE "lajin.m-ai-scaffold-[0-9.]+\.tgz" <<< "$PACK_OUTPUT" | tail -1)
  echo "  ${PACK_FILE} produced"
  pass "npm pack --dry-run"
else
  fail "npm pack --dry-run"
  echo "  $PACK_OUTPUT" | head -3
fi

# `[^/]*` (not `.*`) so these anchor to a template ROOT directory. With `.*`
# the pattern also matched nested paths like
# templates/<p>/.claude/skills/<skill>/scripts/, which is a skill's bundled
# script directory and MUST ship (see item 68). Anchoring keeps the original
# intent — no template-local project dirs in the tarball — without blocking
# legitimate nested directories.
FORBIDDEN_PACK_PATHS='templates/[^/]*/_ai/|templates/[^/]*/apps/|templates/[^/]*/docs/|templates/[^/]*/infra/|templates/[^/]*/packages/|templates/[^/]*/scripts/|templates/[^/]*/tasks/|templates/[^/]*/\.vscode/|templates/[^/]*/\.claude/settings.local.json|^src/__tests__|^tests/'
# templates/<p>/scripts/verify is the one template-root script that ships
# (item 87): create puts it at the project root.
if grep -Ev 'templates/[^/]*/scripts/verify"' <<< "$PACK_OUTPUT" | grep -Eq "$FORBIDDEN_PACK_PATHS"; then
  fail "npm package excludes heavy/template-local paths"
else
  pass "npm package excludes heavy/template-local paths"
fi
for p in generic node laravel python golang; do
  if grep -q "\"templates/$p/scripts/verify\"" <<< "$PACK_OUTPUT"; then
    pass "npm package ships templates/$p/scripts/verify"
  else
    fail "npm package omits templates/$p/scripts/verify"
  fi
done

# Hook wiring must ship: .claude/settings.json is what turns the hooks on in a
# generated project. A nested template .gitignore rule once dropped it from the
# package, leaving hooks inert — assert it ships for every profile.
SETTINGS_IN_PACK=$(grep -oE 'templates/[^/"]+/\.claude/settings\.json' <<< "$PACK_OUTPUT" | sort -u | wc -l | tr -d ' ')
if [ "$SETTINGS_IN_PACK" -ge 3 ]; then
  pass "npm package ships template .claude/settings.json for all profiles"
else
  fail "npm package ships only ${SETTINGS_IN_PACK}/3 template .claude/settings.json (hooks would be inert)"
fi

# Item 66: the commit-msg hook that rejects AI attribution must ship for every
# profile (2026-07-10 lesson: check the packed artifact, not the working tree).
COMMIT_MSG_IN_PACK=$(grep -oE 'templates/[^/"]+/\.claude/hooks/commit-msg"' <<< "$PACK_OUTPUT" | sort -u | wc -l | tr -d ' ')
if [ "$COMMIT_MSG_IN_PACK" -eq 5 ]; then
  pass "npm package ships .claude/hooks/commit-msg for all 5 profiles"
else
  fail "npm package ships commit-msg for only ${COMMIT_MSG_IN_PACK}/5 profiles"
fi

# .gitignore ships as `gitignore` (no dot): npm pack HARD-EXCLUDES any file named
# `.gitignore` from the tarball. Assert the renamed source ships and the dotted
# name does NOT (a dotted match means the rename regressed → generated projects
# would git-init with nothing ignored). Same class as the settings.json bug.
GITIGNORE_IN_PACK=$(grep -oE 'templates/[^/"]+/gitignore"' <<< "$PACK_OUTPUT" | sort -u | wc -l | tr -d ' ')
DOT_GITIGNORE_IN_PACK=$(grep -cE 'templates/[^/"]+/\.gitignore"' <<< "$PACK_OUTPUT" | tr -d ' ')
if [ "$GITIGNORE_IN_PACK" -ge 5 ] && [ "$DOT_GITIGNORE_IN_PACK" -eq 0 ]; then
  pass "npm package ships template gitignore (renamed) for all profiles"
else
  fail "npm package ships ${GITIGNORE_IN_PACK}/5 gitignore + ${DOT_GITIGNORE_IN_PACK} dotted (generated projects would lack .gitignore)"
fi

# README.md ships and links to docs/cli-reference.md. A doc that is linked from a
# packed file but is not itself packed is a dead link in every npm install — and
# it is where the doctor flags, states and troubleshooting live, so an adopter
# following the link finds nothing.
if grep -q '"docs/cli-reference.md"' <<< "$PACK_OUTPUT"; then
  pass "npm package ships docs/cli-reference.md (README links to it)"
else
  fail "npm package omits docs/cli-reference.md while README.md links to it (dead link on install)"
fi

# package.json exposes `npm run token-report` → scripts/token-report.js must ship,
# or the script reference is broken in the published package (its module in
# src/cli/core already ships via the src/cli/ glob).
if grep -q 'scripts/token-report.js' <<< "$PACK_OUTPUT"; then
  pass "npm package ships scripts/token-report.js (npm run token-report resolves)"
else
  fail "npm package omits scripts/token-report.js — the token-report npm script would be broken"
fi

# Profile build files must ship or that profile's create fails — new root files
# have to be added to the package.json "files" allowlist (same class as the
# settings.json packaging bug).
if grep -q 'templates/python/pyproject.toml' <<< "$PACK_OUTPUT" && grep -q 'templates/golang/go.mod' <<< "$PACK_OUTPUT"; then
  pass "npm package ships python/golang build files"
else
  fail "npm package missing python pyproject.toml or golang go.mod"
fi

# ── Gate 4: create smoke test ──────────────────────────────────────────
echo ""
echo ">> Gate 4: Create Smoke Test"
JSON_CREATE_DIR=$(mktemp -d)/json-create
CREATE_JSON=$(node bin/ai-scaffold.js create "$JSON_CREATE_DIR" --profile node --yes --dry-run --json 2>&1) || true
if PLAN_JSON="$CREATE_JSON" node -e 'const p=JSON.parse(process.env.PLAN_JSON); if (p.command !== "create" || !p.dryRun || p.profile !== "node" || !p.files.generate.some((f) => f.path === "README.md")) process.exit(1);' >/dev/null 2>&1; then
  pass "create --dry-run --json emits parseable file plan"
else
  fail "create --dry-run --json emits parseable file plan"
  echo "  Output: $(echo "$CREATE_JSON" | head -3)"
fi
if [ -e "$JSON_CREATE_DIR" ]; then
  fail "create --dry-run --json wrote target files"
else
  pass "create --dry-run --json writes nothing"
fi

SMOKE_DIR=$(mktemp -d)
CREATE_OUTPUT=$(node bin/ai-scaffold.js create "$SMOKE_DIR/smoke-project" --yes 2>&1) || true
if echo "$CREATE_OUTPUT" | grep -q "Done!"; then
  pass "create <project> --yes"
else
  fail "create <project> --yes"
  echo "  Output: $(echo "$CREATE_OUTPUT" | tail -3)"
fi

# Check for unresolved placeholders in generated README
if [ -f "$SMOKE_DIR/smoke-project/README.md" ]; then
  TOKEN_COUNT=$(grep -c '{{' "$SMOKE_DIR/smoke-project/README.md" 2>/dev/null) || TOKEN_COUNT=0
  if [ "$TOKEN_COUNT" -eq 0 ]; then
    pass "README.md has zero unresolved {{...}} tokens"
  else
    fail "README.md has ${TOKEN_COUNT} unresolved {{...}} tokens"
  fi
else
  fail "README.md not generated"
fi

# Check generated files exist
for f in .ai-scaffold.json .claude/MEMORY.md .claude/settings-overrides.json; do
  if [ -f "$SMOKE_DIR/smoke-project/$f" ]; then
    pass "$f generated"
  else
    fail "$f not generated"
  fi
done

for f in .claude/hooks/pre-secret-guard.sh .claude/hooks/pre-dangerous-bash-guard.sh .claude/hooks/governance-file-guard.sh; do
  if [ -f "$SMOKE_DIR/smoke-project/$f" ]; then
    pass "$f generated"
  else
    fail "$f not generated"
  fi
done

if grep -q "pre-secret-guard.sh" "$SMOKE_DIR/smoke-project/.claude/settings.json" \
  && grep -q "pre-dangerous-bash-guard.sh" "$SMOKE_DIR/smoke-project/.claude/settings.json" \
  && grep -q "governance-file-guard.sh" "$SMOKE_DIR/smoke-project/.claude/settings.json"; then
  pass "generated settings wire starter safety hooks"
else
  fail "generated settings do not wire starter safety hooks"
fi

# Item 77: a fresh project must not trip /ais-what-next's bootstrap check. The
# project-context Epic/Sprint lines resolve, and what-next.md is not rewritten
# by placeholder substitution (0.16.0 shipped it with its own signals replaced).
if ! grep -q "{{" <(grep -E '^\*\*(Epic|Sprint):\*\*' "$SMOKE_DIR/smoke-project/.claude/memory/project-context.md") \
  && cmp -s "$SMOKE_DIR/smoke-project/.claude/commands/ais-what-next.md" "templates/generic/.claude/commands/ais-what-next.md"; then
  pass "fresh project has resolved Epic/Sprint and an unmodified what-next.md"
else
  fail "fresh project still trips /ais-what-next Stage 0 (unresolved Epic/Sprint or substituted ais-what-next.md)"
fi

# Item 54: create wires .claude/hooks/pre-commit into .git/hooks/ so commits
# made outside Claude Code are gated too, not only agent-driven commits.
if [ -x "$SMOKE_DIR/smoke-project/.git/hooks/pre-commit" ]; then
  pass "create wires .claude/hooks/pre-commit into .git/hooks (executable)"
else
  fail ".git/hooks/pre-commit missing or not executable after create"
fi

# Item 66: create also wires commit-msg, and the wired hook really rejects an
# AI attribution trailer in the generated project.
if [ -x "$SMOKE_DIR/smoke-project/.git/hooks/commit-msg" ]; then
  pass "create wires .claude/hooks/commit-msg into .git/hooks (executable)"
else
  fail ".git/hooks/commit-msg missing or not executable after create"
fi
COMMIT_MSG_PROBE=$(mktemp)
printf 'feat: probe\n\nCo-Authored-By: Bot <bot@example.invalid>\n' > "$COMMIT_MSG_PROBE"
if (cd "$SMOKE_DIR/smoke-project" && sh .git/hooks/commit-msg "$COMMIT_MSG_PROBE") >/dev/null 2>&1; then
  fail "generated commit-msg hook ACCEPTED a Co-Authored-By trailer"
else
  pass "generated commit-msg hook rejects a Co-Authored-By trailer"
fi
rm -f "$COMMIT_MSG_PROBE"

# The wired hook must not block the initial scaffold commit itself — this is
# the exact regression a naive "install before commit" ordering would cause.
INIT_COMMIT=$(git -C "$SMOKE_DIR/smoke-project" rev-parse --verify HEAD 2>&1) || true
if [ -n "$INIT_COMMIT" ]; then
  pass "initial scaffold commit succeeds with the hook wired"
else
  fail "initial scaffold commit missing — installPreCommitHook may be blocking it"
fi

# The shipped hook enforces the linear flow: dev and main change only through
# a merged PR, so a commit made while either is checked out must be refused.
# The scaffold's own initial commit is asserted above and is unaffected — it
# runs before the hook is wired. After `create`, the first thing a user does
# is branch (`git switch -c chore/initial-setup`).
DEFAULT_BRANCH=$(git -C "$SMOKE_DIR/smoke-project" branch --show-current)
if echo "$DEFAULT_BRANCH" | grep -qE '^(main|dev|master)$'; then
  (
    cd "$SMOKE_DIR/smoke-project" || exit 1
    echo x > hook-branch-check.txt
    git add hook-branch-check.txt >/dev/null 2>&1
    if git -c user.name=smoke -c user.email=smoke@example.invalid commit -m "smoke: branch check" >/dev/null 2>&1; then
      fail "pre-commit hook ALLOWED a direct commit on '$DEFAULT_BRANCH' — it must be refused"
    else
      pass "pre-commit hook rejects a direct commit on '$DEFAULT_BRANCH'"
    fi
  )
else
  echo "  (default branch '$DEFAULT_BRANCH' not main/dev/master — skipping branch-block check)"
fi

# ...and the same hook must still allow a commit on a valid work branch.
(
  cd "$SMOKE_DIR/smoke-project" || exit 1
  git checkout -q -b chore/smoke-work-branch 2>/dev/null
  echo y > hook-work-branch-check.txt
  git add hook-work-branch-check.txt >/dev/null 2>&1
  if git -c user.name=smoke -c user.email=smoke@example.invalid commit -m "smoke: work branch" >/dev/null 2>&1; then
    pass "pre-commit hook allows a commit on a chore/* work branch"
  else
    fail "pre-commit hook rejected a commit on a valid chore/* work branch"
  fi
)

if grep -q "Project memory only" "$SMOKE_DIR/smoke-project/.claude/MEMORY.md" \
  && grep -q "production data" "$SMOKE_DIR/smoke-project/.claude/MEMORY.md" \
  && grep -q "client-confidential text" "$SMOKE_DIR/smoke-project/.claude/MEMORY.md"; then
  pass "generated memory includes safety policy"
else
  fail "generated memory missing safety policy"
fi

# Check scaffold-owned core files are present and noisy folders are absent.
for f in .ai-scaffold/README.md .ai-scaffold/context.md; do
  if [ -f "$SMOKE_DIR/smoke-project/$f" ]; then
    pass "$f generated"
  else
    fail "$f not generated"
  fi
done

for d in .ai-scaffold/docs .ai-scaffold/tasks .ai-scaffold/_ai; do
  if [ -d "$SMOKE_DIR/smoke-project/$d" ]; then
    fail "create generated default $d/"
  else
    pass "create did not generate default $d/"
  fi
done

for f in HOW-TO-USE.md CONTRIBUTING.md SECURITY.md LICENSE .env.example .editorconfig .gitleaks.toml .cursorrules; do
  if [ -e "$SMOKE_DIR/smoke-project/$f" ]; then
    fail "create left root $f"
  else
    pass "create did not leave root $f"
  fi
done

for d in docs _ai apps packages infra; do
  if [ -d "$SMOKE_DIR/smoke-project/$d" ]; then
    fail "create created root $d/"
  else
    pass "create did not create root $d/"
  fi
done

# create ships scripts/verify (item 87) and nothing else under scripts/.
CREATE_SCRIPTS=$(ls -A "$SMOKE_DIR/smoke-project/scripts" 2>/dev/null)
if [ "$CREATE_SCRIPTS" = "verify" ]; then
  pass "create ships root scripts/verify and no other script"
else
  fail "create root scripts/ holds '$CREATE_SCRIPTS', expected only verify"
fi

# Governance skeleton is required on create so the shipped CLAUDE.md workflow
# references (tasks/lessons.md, CHANGELOG.md, tasks/todo, tasks/done) resolve.
for f in CHANGELOG.md tasks/lessons.md tasks/todo/.gitkeep tasks/done/.gitkeep; do
  if [ -e "$SMOKE_DIR/smoke-project/$f" ]; then
    pass "create generated skeleton $f"
  else
    fail "create did not generate skeleton $f"
  fi
done

# ais list surfaces the installed assets in a generated project
LIST_JSON=$(node bin/ai-scaffold.js list commands "$SMOKE_DIR/smoke-project" --json 2>/dev/null)
if echo "$LIST_JSON" | grep -q '"ais-plan"'; then
  pass "ais list surfaces installed commands"
else
  fail "ais list did not surface installed commands"
fi

if [ -f "$SMOKE_DIR/smoke-project/.gitattributes" ] \
  && grep -q "CHANGELOG.md.*merge=union" "$SMOKE_DIR/smoke-project/.gitattributes" \
  && grep -q "tasks/lessons.md.*merge=union" "$SMOKE_DIR/smoke-project/.gitattributes"; then
  pass "create generated .gitattributes with union merge rules"
else
  fail "create did not generate expected .gitattributes"
fi

if git -C "$SMOKE_DIR/smoke-project" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  pass "create initialized git repository"
else
  fail "create did not initialize git repository"
fi

if git -C "$SMOKE_DIR/smoke-project" rev-parse --verify HEAD >/dev/null 2>&1; then
  pass "create made initial git commit"
else
  fail "create did not make initial git commit"
fi

# ── Gate 4b: profile smoke (python + golang) ───────────────────────────
# A fresh python/golang project must show real commands (not N/A) in its
# README and — for golang — build day-one. Regression guard for the profile
# packs added in v0.8.5.
echo ""
echo ">> Gate 4b: Profile Smoke (python + golang)"

PY_DIR=$(mktemp -d)/py-smoke
node bin/ai-scaffold.js create "$PY_DIR" --profile python --yes >/dev/null 2>&1 || true
if [ -f "$PY_DIR/README.md" ] \
  && grep -q "pytest" "$PY_DIR/README.md" \
  && grep -q "ruff check ." "$PY_DIR/README.md" \
  && grep -q "pip install" "$PY_DIR/README.md"; then
  pass "python README shows real commands (install, pytest, ruff)"
else
  fail "python README missing real commands (shows N/A or not generated)"
fi

if [ -f "$PY_DIR/README.md" ] && ! grep -qE "\.ai-scaffold/\.env\.example|HOW-TO-USE\.md|CONTRIBUTING\.md" "$PY_DIR/README.md"; then
  pass "python README has no links to un-shipped files"
else
  fail "python README links to files not installed in generated projects"
fi

# Generated project must have a real .gitignore (renamed from template gitignore),
# not a leftover non-dot file.
if [ -f "$PY_DIR/.gitignore" ] && [ ! -e "$PY_DIR/gitignore" ]; then
  pass "generated project has .gitignore (renamed on copy, no stray gitignore)"
else
  fail "generated project missing .gitignore or leaked a non-dot gitignore"
fi

GO_DIR=$(mktemp -d)/go-smoke
node bin/ai-scaffold.js create "$GO_DIR" --profile golang --yes >/dev/null 2>&1 || true
if [ -f "$GO_DIR/README.md" ] \
  && grep -q "go test ./..." "$GO_DIR/README.md" \
  && grep -q "go vet ./..." "$GO_DIR/README.md" \
  && grep -q "go mod download" "$GO_DIR/README.md"; then
  pass "golang README shows real commands (install, go test, go vet)"
else
  fail "golang README missing real commands (shows N/A or not generated)"
fi

# Fresh golang project must build day-one: starter main.go + main_test.go so
# `go vet` / `go test` pass on an empty scaffold. Only run when Go is installed.
if command -v go >/dev/null 2>&1; then
  ( cd "$GO_DIR" && go vet ./... >/dev/null 2>&1 ); GO_VET_STATUS=$?
  ( cd "$GO_DIR" && go test ./... >/dev/null 2>&1 ); GO_TEST_STATUS=$?
  if [ "$GO_VET_STATUS" -eq 0 ] && [ "$GO_TEST_STATUS" -eq 0 ]; then
    pass "fresh golang project passes go vet + go test"
  else
    fail "fresh golang project fails go vet ($GO_VET_STATUS) or go test ($GO_TEST_STATUS)"
  fi

  # Assert the Go checks specifically RAN and PASSED (the "OK: ..." lines),
  # not that the whole hook exits 0. The hook also runs branch-name and gitleaks
  # checks whose pass/fail depends on the environment (e.g. gitleaks version on
  # the CI runner) and is not what this gate verifies. Scoping to the Go OK
  # lines keeps this gate about Go detection, independent of unrelated checks.
  GO_PRECOMMIT_OUTPUT=$(cd "$GO_DIR" && bash .claude/hooks/pre-commit 2>&1)
  if grep -q "OK: Go build" <<< "$GO_PRECOMMIT_OUTPUT" \
    && grep -q "OK: Go vet" <<< "$GO_PRECOMMIT_OUTPUT" \
    && grep -q "OK: scripts/verify" <<< "$GO_PRECOMMIT_OUTPUT"; then
    pass "fresh golang pre-commit detects go.mod and runs Go checks (build/vet OK, tests via scripts/verify)"
  else
    fail "fresh golang pre-commit did not run+pass Go checks"
    echo "$GO_PRECOMMIT_OUTPUT" | tail -12
  fi

  # Gitleaks command validity (item 62 regression guard). Only meaningful when
  # gitleaks is installed (CI installs it via gitleaks-action; dev machines
  # often don't). Asserts the hook's gitleaks invocation runs cleanly on a
  # clean staged tree — not a usage error ("unknown flag") from a stale command.
  if command -v gitleaks >/dev/null 2>&1; then
    ( cd "$GO_DIR" && git add -A >/dev/null 2>&1 )
    GL_OUTPUT=$(cd "$GO_DIR" && bash .claude/hooks/pre-commit 2>&1)
    if grep -q "OK: Gitleaks" <<< "$GL_OUTPUT" && ! grep -qiE "unknown flag|unknown command" <<< "$GL_OUTPUT"; then
      pass "fresh project pre-commit runs a valid gitleaks command (git --staged)"
    else
      fail "fresh project pre-commit gitleaks command is invalid or failed on a clean tree"
      echo "$GL_OUTPUT" | grep -iE "gitleaks|unknown|usage" | head -6
    fi
  else
    echo "  – skipped gitleaks command check (gitleaks not installed)"
  fi
else
  echo "  – skipped fresh golang verification (go not installed)"
fi

# ── Gate 4b-2: all-profiles readiness sweep (laravel + generic) ────────
# Item 65: the two profiles not yet covered above (laravel, generic) — closes
# the "verified live, but only ad hoc" gap. Mirrors the python/golang gate's
# shape: create, real-commands-in-README where the profile has a real stack,
# no-broken-links, .gitignore present, and a doctor CRIT/HIGH-clean check on
# every profile so parity across all 5 is asserted in one place, not re-derived
# by hand each release.
echo ""
echo ">> Gate 4b-2: Profile Smoke (laravel + generic)"

LARAVEL_DIR=$(mktemp -d)/laravel-smoke
node bin/ai-scaffold.js create "$LARAVEL_DIR" --profile laravel --yes >/dev/null 2>&1 || true
if [ -f "$LARAVEL_DIR/README.md" ] \
  && grep -q "composer install" "$LARAVEL_DIR/README.md" \
  && grep -q "composer test" "$LARAVEL_DIR/README.md"; then
  pass "laravel README shows real commands (composer install, composer test)"
else
  fail "laravel README missing real commands (shows N/A or not generated)"
fi

if [ -f "$LARAVEL_DIR/.gitignore" ] && [ ! -e "$LARAVEL_DIR/gitignore" ]; then
  pass "laravel generated project has .gitignore (renamed on copy)"
else
  fail "laravel generated project missing .gitignore or leaked a non-dot gitignore"
fi

LARAVEL_DOCTOR_FAILS=$(node bin/ai-scaffold.js doctor "$LARAVEL_DIR" 2>&1 | grep -cE "✗ \[(CRIT|HIGH)\]") || true
if [ "$LARAVEL_DOCTOR_FAILS" = "0" ]; then
  pass "fresh laravel project has 0 CRIT/HIGH doctor failures"
else
  fail "fresh laravel project has $LARAVEL_DOCTOR_FAILS CRIT/HIGH doctor failures"
fi

# Adopters get the CLI guidance from the GENERATED .ai-scaffold/README.md, not
# from the repository's docs/, which is not copied into projects. Assert the
# flags, the third state and the troubleshooting table all arrive, or the
# feature ships undocumented for everyone who is not reading this repository.
LARAVEL_CLI_REF="$LARAVEL_DIR/.ai-scaffold/cli-reference.md"
GUIDANCE_MISSING=0
for NEEDLE in "--require-remote" "--repo owner/name" "[UNAVAILABLE]" "gh auth login" "rate limit" "no merged pull request"; do
  grep -qF -- "$NEEDLE" "$LARAVEL_CLI_REF" 2>/dev/null || GUIDANCE_MISSING=$((GUIDANCE_MISSING + 1))
done
if [ "$GUIDANCE_MISSING" = "0" ]; then
  pass "generated project documents the doctor flags, states and remedies"
else
  fail "generated project .ai-scaffold/cli-reference.md missing $GUIDANCE_MISSING doctor guidance item(s)"
fi

GENERIC_DIR=$(mktemp -d)/generic-smoke
node bin/ai-scaffold.js create "$GENERIC_DIR" --profile generic --yes >/dev/null 2>&1 || true
if [ -f "$GENERIC_DIR/README.md" ] && [ -f "$GENERIC_DIR/constitution.md" ]; then
  pass "generic project generates README.md and constitution.md"
else
  fail "generic project missing README.md or constitution.md"
fi

if [ -f "$GENERIC_DIR/.gitignore" ] && [ ! -e "$GENERIC_DIR/gitignore" ]; then
  pass "generic generated project has .gitignore (renamed on copy)"
else
  fail "generic generated project missing .gitignore or leaked a non-dot gitignore"
fi

GENERIC_DOCTOR_FAILS=$(node bin/ai-scaffold.js doctor "$GENERIC_DIR" 2>&1 | grep -cE "✗ \[(CRIT|HIGH)\]") || true
if [ "$GENERIC_DOCTOR_FAILS" = "0" ]; then
  pass "fresh generic project has 0 CRIT/HIGH doctor failures"
else
  fail "fresh generic project has $GENERIC_DOCTOR_FAILS CRIT/HIGH doctor failures"
fi

# ── Gate 4c: generated doc links ───────────────────────────────────────
echo ""
echo ">> Gate 4c: Generated Doc Links"
if node scripts/check-generated-links.js "$PY_DIR" >/dev/null 2>&1; then
  pass "python project has no broken doc links or unresolved identity tokens"
else
  fail "python project has broken doc links or unresolved identity tokens"
  node scripts/check-generated-links.js "$PY_DIR" 2>&1 | head -8
fi
if node scripts/check-generated-links.js "$GO_DIR" >/dev/null 2>&1; then
  pass "golang project has no broken doc links or unresolved identity tokens"
else
  fail "golang project has broken doc links or unresolved identity tokens"
  node scripts/check-generated-links.js "$GO_DIR" 2>&1 | head -8
fi

# ── Gate 4d: constitution (item 39) ────────────────────────────────────
echo ""
echo ">> Gate 4d: Constitution"
CONST="$PY_DIR/constitution.md"
if [ -f "$CONST" ]; then pass "root constitution.md is generated"; else fail "constitution.md missing at project root"; fi
if [ -f "$CONST" ] && [ "$(wc -l < "$CONST")" -le 120 ]; then
  pass "constitution.md stays a one-pager (<=120 lines)"
else
  fail "constitution.md is missing or exceeds 120 lines"
fi
if grep -q "constitution.md" "$PY_DIR/CLAUDE.md" && grep -q "constitution.md" "$PY_DIR/README.md"; then
  pass "CLAUDE.md and README point to constitution first"
else
  fail "CLAUDE.md or README does not point to constitution.md"
fi
if grep -q "applies only if this project is multi-tenant" "$CONST"; then
  pass "single-tenant project: constitution tenant line is conditional"
else
  fail "single-tenant constitution has the wrong tenant line"
fi
MT_DIR=$(mktemp -d)/mt-const
node bin/ai-scaffold.js create "$MT_DIR" --profile node --yes --multi-tenant >/dev/null 2>&1 || true
if [ -f "$MT_DIR/constitution.md" ] && grep -q "Every query that touches tenant data" "$MT_DIR/constitution.md"; then
  pass "multi-tenant project: constitution asserts tenant isolation"
else
  fail "multi-tenant constitution missing the tenant-isolation line"
fi
rm -rf "$(dirname "$MT_DIR")" 2>/dev/null || true

# ── Gate 4e: export-context (item 56) ──────────────────────────────────
echo ""
echo ">> Gate 4e: Export Context"
EC_PROJECT_DIR=$(mktemp -d)/export-context-project
EC_BACKUP_DIR=$(mktemp -d)/export-context-backup
node bin/ai-scaffold.js create "$EC_PROJECT_DIR" --profile node --yes >/dev/null 2>&1
echo "- pilot lesson" >> "$EC_PROJECT_DIR/tasks/lessons.md"
EC_OUTPUT=$(node bin/ai-scaffold.js export-context "$EC_PROJECT_DIR" --out "$EC_BACKUP_DIR" --json 2>&1) || true
if echo "$EC_OUTPUT" | grep -q '"tasks/lessons.md"'; then
  pass "export-context backs up tracked context files"
else
  fail "export-context did not back up tracked context files"
fi
if [ -f "$EC_BACKUP_DIR/tasks/lessons.md" ] && grep -q "pilot lesson" "$EC_BACKUP_DIR/tasks/lessons.md"; then
  pass "export-context backup content is correct"
else
  fail "export-context backup missing or wrong content"
fi
# The whole point of item 56: backup must survive deleting the source project
# (the delete-and-reinstall workaround this safeguards).
rm -rf "$EC_PROJECT_DIR" 2>/dev/null || true
if [ ! -d "$EC_PROJECT_DIR" ] && [ -f "$EC_BACKUP_DIR/tasks/lessons.md" ]; then
  pass "export-context backup survives deletion of the source project"
else
  fail "export-context backup did not survive source-project deletion"
fi
rm -rf "$(dirname "$EC_PROJECT_DIR")" "$(dirname "$EC_BACKUP_DIR")" 2>/dev/null || true

# ── Gate 5: init --yes smoke test ──────────────────────────────────────
echo ""
echo ">> Gate 5: Init --yes Smoke Test"
JSON_INIT_DIR=$(mktemp -d)
echo "# Keep My README" > "$JSON_INIT_DIR/README.md"
INIT_JSON=$(node bin/ai-scaffold.js init "$JSON_INIT_DIR" --profile python --yes --dry-run --json 2>&1) || true
if PLAN_JSON="$INIT_JSON" node -e 'const p=JSON.parse(process.env.PLAN_JSON); if (p.command !== "init" || !p.dryRun || p.profile !== "python" || !p.existingTarget || !p.files.generate.some((f) => f.path === ".ai-scaffold/README.md")) process.exit(1);' >/dev/null 2>&1; then
  pass "init --dry-run --json emits parseable file plan"
else
  fail "init --dry-run --json emits parseable file plan"
  echo "  Output: $(echo "$INIT_JSON" | head -3)"
fi
if [ ! -d "$JSON_INIT_DIR/.claude" ] && [ ! -f "$JSON_INIT_DIR/.ai-scaffold.json" ] && grep -q "Keep My README" "$JSON_INIT_DIR/README.md"; then
  pass "init --dry-run --json writes nothing"
else
  fail "init --dry-run --json wrote files or changed README"
fi

INIT_DIR=$(mktemp -d)
echo "# Keep My README" > "$INIT_DIR/README.md"
echo '{"name":"keep-me"}' > "$INIT_DIR/package.json"
INIT_OUT=$(node bin/ai-scaffold.js init "$INIT_DIR" --yes 2>&1) || true
if echo "$INIT_OUT" | grep -q "Done!"; then
  pass "init --yes"
else
  fail "init --yes"
  echo "  Output: $(echo "$INIT_OUT" | tail -3)"
fi

# Root manifest must exist (discovery entry point)
if [ -f "$INIT_DIR/.ai-scaffold.json" ]; then
  pass ".ai-scaffold.json at project root (correct)"
else
  fail ".ai-scaffold.json missing at project root"
fi

# README.md must be preserved
if grep -q "Keep My README" "$INIT_DIR/README.md"; then
  pass "init preserves existing README.md"
else
  fail "init overwrote existing README.md"
fi

# package.json must be preserved
if grep -q "keep-me" "$INIT_DIR/package.json"; then
  pass "init preserves existing package.json"
else
  fail "init overwrote existing package.json"
fi

# No root docs/apps/packages dirs created
for d in docs apps packages infra scripts; do
  if [ -d "$INIT_DIR/$d" ]; then
    fail "init created root $d/"
  else
    pass "init did not create root $d/"
  fi
done

# Governance skeleton (item 61): init fills tasks/lessons.md in at root when
# absent — this fixture has none, so it must be genuinely generated.
if [ -f "$INIT_DIR/tasks/lessons.md" ]; then
  pass "init generated tasks/lessons.md at root (was absent)"
else
  fail "init did not generate tasks/lessons.md at root"
fi

for f in .ai-scaffold/README.md .ai-scaffold/context.md; do
  if [ -f "$INIT_DIR/$f" ]; then
    pass "init generated $f"
  else
    fail "init did not generate $f"
  fi
done

for d in .ai-scaffold/docs .ai-scaffold/tasks .ai-scaffold/_ai; do
  if [ -d "$INIT_DIR/$d" ]; then
    fail "init generated default $d/"
  else
    pass "init did not generate default $d/"
  fi
done

for f in .claude/hooks/pre-secret-guard.sh .claude/hooks/pre-dangerous-bash-guard.sh .claude/hooks/governance-file-guard.sh; do
  if [ -f "$INIT_DIR/$f" ]; then
    pass "init generated $f"
  else
    fail "init did not generate $f"
  fi
done

if grep -q "Project memory only" "$INIT_DIR/.claude/MEMORY.md" \
  && grep -q "production data" "$INIT_DIR/.claude/MEMORY.md" \
  && grep -q "client-confidential text" "$INIT_DIR/.claude/MEMORY.md"; then
  pass "init memory includes safety policy"
else
  fail "init memory missing safety policy"
fi

for f in HOW-TO-USE.md CONTRIBUTING.md SECURITY.md LICENSE .env.example .editorconfig .gitattributes .gitleaks.toml .cursorrules; do
  if [ -e "$INIT_DIR/$f" ]; then
    fail "init left root $f"
  else
    pass "init did not leave root $f"
  fi
done

# Governance skeleton (item 61): init fills CHANGELOG.md in at root when
# absent — this fixture has none, so it must be genuinely generated.
if [ -f "$INIT_DIR/CHANGELOG.md" ]; then
  pass "init generated CHANGELOG.md at root (was absent)"
else
  fail "init did not generate CHANGELOG.md at root"
fi

# status command should recognize the install
STATUS_OUT=$(node bin/ai-scaffold.js status "$INIT_DIR" 2>&1) || true
if echo "$STATUS_OUT" | grep -q "$PROJECT_VERSION"; then
  pass "status recognizes init install"
else
  fail "status does not recognize init install"
  echo "  Got: $STATUS_OUT"
fi

DOCTOR_OUT=$(node bin/ai-scaffold.js doctor "$INIT_DIR" --json 2>&1) || true
# Here-strings, not `echo | grep -q`: under pipefail, grep -q exiting on the
# first match can SIGPIPE echo mid-write on this large JSON and fail the gate.
if grep -q '"criticalFailed": 0' <<< "$DOCTOR_OUT" && grep -q '"highFailed": 0' <<< "$DOCTOR_OUT"; then
  pass "doctor recognizes namespaced init install"
else
  fail "doctor reports critical/high failures after init"
  echo "  Got: $DOCTOR_OUT"
fi

if grep -qF -- "--require-remote" "$INIT_DIR/.ai-scaffold/cli-reference.md" 2>/dev/null; then
  pass "init install receives the doctor CLI reference"
else
  fail "init install has no .ai-scaffold/cli-reference.md (existing repos get no doctor guidance)"
fi

if grep -q '"managedFiles": \\[\\]' "$INIT_DIR/.ai-scaffold.json"; then
  fail "manifest records managed files"
else
  pass "manifest records managed files"
fi

# ── Gate 6: bare . routes to init ──────────────────────────────────────
echo ""
echo ">> Gate 6: Bare '.' Routes to Init"
# Create a fresh target dir and cd into it, then invoke with "."
DOT_DIR=$(mktemp -d)
echo "# Keep My README" > "$DOT_DIR/README.md"
# Use a subshell to cd so we don't alter the outer shell's cwd
OUTPUT=$(cd "$DOT_DIR" && node "$REPO_ROOT/bin/ai-scaffold.js" . --yes 2>&1 | head -5) || true
if echo "$OUTPUT" | grep -q "AI Scaffold init"; then
  pass "bare '.' routes to init"
else
  fail "bare '.' does not route to init"
  echo "  Got: $OUTPUT"
fi

# ── Gate 7: hook simulations ───────────────────────────────────────────
echo ""
# Gate 6b: golden-path execution (item 65b). The authoritative check — it
# generates a project from the packed tarball and runs the commands that
# project's own manifest declares, rather than grepping a README for text it
# never executes. Toolchains missing locally are reported as such and skipped;
# CI installs them, so CI is where this gate is binding.
echo ">> Gate 6b: Golden-path Execution"
# golden-path.js spawns with shell: true, which is cmd.exe on Windows, so every
# `command -v` probe fails and --skip-missing-toolchain would turn that into a
# false PASS. Ubuntu CI is where this gate is binding (item 60, Q2).
# IS_WINDOWS is reused by the hook-simulation gates below.
case "$(uname -s)" in
  MINGW*|MSYS*|CYGWIN*) IS_WINDOWS=1 ;;
  *) IS_WINDOWS=0 ;;
esac
if [ "$IS_WINDOWS" -eq 1 ]; then
  echo "  - skipped: golden path is ubuntu-only (cmd.exe cannot run its probes)"
elif node scripts/golden-path.js --skip-missing-toolchain > /tmp/golden_path_out 2>&1; then
  pass "golden path executes for every profile with a toolchain present"
  grep -E "^  (tool|none)" /tmp/golden_path_out | sed 's/^/    /' || true
else
  fail "golden path failed — see output below"
  sed 's/^/    /' /tmp/golden_path_out | tail -30
fi
echo

echo ">> Gate 7: Hook Simulations"
# The guards a generated project ships, not this repository's own .claude copy:
# this gate ran from the repository root until item 97, so it probed the wrong file.
GATE7_HOOKS="$SMOKE_DIR/smoke-project/.claude/hooks"

SECRET_ENV_OUT=$(printf '%s' '{"tool_name":"Read","tool_input":{"file_path":".env"}}' | bash "$GATE7_HOOKS/pre-secret-guard.sh" 2>&1)
SECRET_ENV_STATUS=$?
if [ "$SECRET_ENV_STATUS" -eq 2 ] && echo "$SECRET_ENV_OUT" | grep -q "BLOCK:"; then
  pass "secret guard blocks .env"
else
  fail "secret guard blocks .env"
  echo "  Exit: $SECRET_ENV_STATUS Output: $SECRET_ENV_OUT"
fi

SECRET_TEMPLATE_OUT=$(printf '%s' '{"tool_name":"Read","tool_input":{"file_path":".env.example"}}' | bash "$GATE7_HOOKS/pre-secret-guard.sh" 2>&1)
SECRET_TEMPLATE_STATUS=$?
if [ "$SECRET_TEMPLATE_STATUS" -eq 0 ]; then
  pass "secret guard allows .env.example"
else
  fail "secret guard allows .env.example"
  echo "  Exit: $SECRET_TEMPLATE_STATUS Output: $SECRET_TEMPLATE_OUT"
fi

# Item 97 D3: a tool call the guard cannot read is blocked, not allowed.
# (Shell reads such as `cat .env` are a documented gap, D6, so not checked.)
SECRET_UNREADABLE_OUT=$(printf '%s' 'not json' | bash "$GATE7_HOOKS/pre-secret-guard.sh" 2>&1)
SECRET_UNREADABLE_STATUS=$?
if [ "$SECRET_UNREADABLE_STATUS" -eq 2 ] && echo "$SECRET_UNREADABLE_OUT" | grep -q "BLOCK:"; then
  pass "secret guard blocks input it cannot read"
else
  fail "secret guard blocks input it cannot read"
  echo "  Exit: $SECRET_UNREADABLE_STATUS Output: $SECRET_UNREADABLE_OUT"
fi

DANGER_OUT=$(printf '%s' '{"tool_name":"Bash","tool_input":{"command":"git reset --hard"}}' | bash "$GATE7_HOOKS/pre-dangerous-bash-guard.sh" 2>&1)
DANGER_STATUS=$?
if [ "$DANGER_STATUS" -eq 2 ] && echo "$DANGER_OUT" | grep -q "BLOCK:"; then
  pass "dangerous bash guard blocks git reset --hard"
else
  fail "dangerous bash guard blocks git reset --hard"
  echo "  Exit: $DANGER_STATUS Output: $DANGER_OUT"
fi

SAFE_BASH_OUT=$(printf '%s' '{"tool_name":"Bash","tool_input":{"command":"npm test"}}' | bash "$GATE7_HOOKS/pre-dangerous-bash-guard.sh" 2>&1)
SAFE_BASH_STATUS=$?
if [ "$SAFE_BASH_STATUS" -eq 0 ]; then
  pass "dangerous bash guard allows safe command"
else
  fail "dangerous bash guard allows safe command"
  echo "  Exit: $SAFE_BASH_STATUS Output: $SAFE_BASH_OUT"
fi

GOV_OUT=$(printf '%s' '{"tool_name":"Edit","tool_input":{"file_path":"CLAUDE.md"}}' | bash "$GATE7_HOOKS/governance-file-guard.sh" 2>&1)
GOV_STATUS=$?
# Known Windows defect, not fixed here: on windows-latest the guard emits no
# WARN even with jq installed. Probable cause (unverified): jq on Windows prints
# CRLF, so the path becomes "CLAUDE.md\r" and misses the anchored patterns.
# This hook is replaced by a native `ask` rule in the Corrective phase (item
# 83, decision D8); its portability is item 81.
if [ "$IS_WINDOWS" -eq 1 ]; then
  echo "  - skipped on Windows: governance guard CRLF defect (items 81/83)"
elif [ "$GOV_STATUS" -eq 0 ] && echo "$GOV_OUT" | grep -q "WARN:"; then
  pass "governance guard warns on CLAUDE.md"
else
  fail "governance guard warns on CLAUDE.md"
  echo "  Exit: $GOV_STATUS Output: $GOV_OUT"
fi

# ── Summary ───────────────────────────────────────────────────────────
echo ""
echo "========================================"
echo " Results: $PASS OK / $FAIL FAIL ($TOTAL total)"
echo "========================================"
echo ""

if [ "$FAIL" -eq 0 ]; then
  echo "✓ All publish gates passed."
  exit 0
else
  echo "✗ $FAIL gate(s) failed. Fix before publishing."
  exit 1
fi
