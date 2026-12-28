#!/bin/bash
# stop-verify.sh
# Stop hook. When Claude finishes a turn with uncommitted changes, runs
# scripts/verify and keeps Claude working if a check fails, so "done" is not
# claimed on a failing tree. git's pre-commit runs the same script on commit.
#
# Behaviour:
#   - Exits 0 outside a git repository, without scripts/verify, or with a
#     clean working tree (the last commit already ran pre-commit)
#   - Skips the run when the tree is unchanged since the last passing run;
#     the tree state is cached under the git directory, never committed
#   - scripts/verify exit 1 (or any code but 0, 2, 127): blocks once with the
#     end of its output as the reason
#   - exit 2 (not configured) or 127 (tool missing): warns the user, allows
#     the stop, because Claude cannot fix either by editing code
#   - stop_hook_active (Claude is already continuing because of a stop hook):
#     exits 0, so a check Claude cannot make pass never loops
#
# It blocks with JSON on exit 0, not with exit 2: Claude Code treats exit 2
# with blank stdout and "No such file" in stderr as a non-blocking error, and
# test output often contains that text (code.claude.com/docs/en/hooks, Stop).
# A run that outlasts the hook timeout in .claude/settings.json is discarded
# and does not block; pre-commit and CI remain the controls.
#
# Configuration:
#   ECC_STOP_VERIFY_DISABLED=1 → exit 0 immediately
#
# Install: .claude/settings.json wires it into Stop.

set -uo pipefail

[ "${ECC_STOP_VERIFY_DISABLED:-0}" = "1" ] && exit 0

PAYLOAD=$(cat 2>/dev/null || echo "")
if printf '%s' "$PAYLOAD" | grep -q '"stop_hook_active"[[:space:]]*:[[:space:]]*true'; then
  exit 0
fi

GIT_ROOT=$(git rev-parse --show-toplevel 2>/dev/null) || exit 0
cd "$GIT_ROOT" || exit 0
[ -f scripts/verify ] || exit 0

TREE_STATUS=$(git status --porcelain=v1 -uall 2>/dev/null) || exit 0
[ -n "$TREE_STATUS" ] || exit 0

# Untracked files are hashed by content so editing one changes the key.
tree_key() {
  {
    git rev-parse HEAD 2>/dev/null
    git diff HEAD --binary 2>/dev/null
    git ls-files --others --exclude-standard | git hash-object --stdin-paths
  } | git hash-object --stdin
}

KEY=$(tree_key)
CACHE=$(git rev-parse --git-path ais-verify-pass)
[ -f "$CACHE" ] && [ "$(cat "$CACHE")" = "$KEY" ] && exit 0

json_escape() {
  tr '\t' ' ' | sed -e 's/\\/\\\\/g' -e 's/"/\\"/g' | tr -d '\000-\010\013-\037' \
    | awk '{ printf "%s\\n", $0 }'
}

OUTPUT=$(bash scripts/verify 2>&1)
STATUS=$?

case "$STATUS" in
  0)
    # Keyed after the run, so files the checks themselves write still match.
    tree_key > "$CACHE" 2>/dev/null
    exit 0
    ;;
  2)
    printf '{"systemMessage": "scripts/verify is not configured yet (exit 2), so nothing was checked."}\n'
    exit 0
    ;;
  127)
    printf '{"systemMessage": "scripts/verify could not run: a required tool is not installed (exit 127)."}\n'
    exit 0
    ;;
esac

REASON=$(printf 'scripts/verify failed (exit %s). Fix the failure before finishing, or tell the user why it cannot pass.\n\n%s\n' \
  "$STATUS" "$(printf '%s\n' "$OUTPUT" | tail -40)" | json_escape)
printf '{"decision": "block", "reason": "%s"}\n' "$REASON"
exit 0
