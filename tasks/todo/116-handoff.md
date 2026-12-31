# 116 — `/ais-handoff`: hand work to another session, tool or person

## Status

Proposed, P1 value / 0.22.0, 2026-12-23. Maintainer request. Needs the
maintainer's approval before design. The original request was
`ais-context-summary`; `/ais-handoff` is proposed because `ais export-context`
already exists and does something else (a backup before reinstalling).

## Problem

When a session fills up, or work moves from Claude Code to Codex or to a
colleague, the next session does not know what was decided, what was tried and
failed, or what is left. It re-reads the code and repeats mistakes.

Native features do not cover this. Claude Code `/compact` and `/resume` stay in
the same tool, and `/export` writes the plain conversation, not a brief
([docs](https://code.claude.com/docs/en/commands), read 2026-12-23). No
handover command was found in the Codex documentation; its CLI command
reference was not located, and its changelog mentions importing recent Claude
Code chats, so re-check both before design.

The scaffold has three partial answers that do not connect:

| Today | Gap |
|---|---|
| `tasks/ais-plan-state.json` (`ais-plan.md`, State management) | Only `/ais-plan`; written only when interrupted |
| `MEMORY.template.md`, Session Compaction History and Next Session Brief | Nothing writes it since `/compact` was removed (item 82) |
| `agent-handoff-protocol.md` reference | A format for agents to follow; no command produces or reads it |

## Scope

1. One skill, `/ais-handoff`, from the item 104 skill source, so Claude Code and
   Codex both get it. Loaded on demand; nothing added to startup context beyond
   its name and description.
2. It writes one short Markdown file, at most about 60 lines, that any tool or
   person can read:
   - goal and what "done" means;
   - decisions, each with its reason;
   - **what was tried and failed**;
   - what is left, with the exact next step first;
   - files in scope, open questions, and what needs a person's approval.
3. **Facts come from commands, not from the model's memory:** branch, HEAD,
   changed files, and the last `scripts/verify` result with the commit it ran
   on. If verify was not run, the file says so.
4. It prints one line to paste into the next session. That line tells the reader
   to compare the recorded HEAD and changed files with the repository first,
   and to trust the code where they differ. No second "resume" command.
5. The file is gitignored by default and replaced on each run. Sharing it with a
   colleague is a deliberate step by the user.
6. No secrets, personal data or conversation transcript in the file.
7. Replace, do not add: retire the MEMORY compaction section, use the same
   format in `agent-handoff-protocol.md`, and decide whether `/ais-plan
   --resume` reads this file instead of its own JSON.

Not in scope: automatic runs from a hook, a history of handoffs, syncing
between machines, multi-agent orchestration (item 42).

## Measure first

Add a split-session task to item 99 before building. Session 1 stops partway;
session 2 finishes in a fresh session, scored by an independent check. Compare:

- A: the repository only;
- B: a plain prompt, "summarise this for the next session";
- C: `/ais-handoff`.

The task must contain a decision and a failed approach that the code does not
show. Record pass rate, repeated mistakes, input tokens and time. Write the
thresholds before the first run. **If C is not better than B, ship the prompt as
a documentation tip and close this ticket.**

This can serve as one of the two "tasks where governance should help" in the
2026-12-14 proposed wave, item 3.

## Order

After the item 104 skill source (0.21.0 row 4) and alongside item 90, so the
default command list does not grow first and shrink later. The evaluation task
can start earlier. It does not delay the 0.21.0 release.

## Done when

- The split-session comparison is recorded and meets its thresholds.
- In a packed project, a handoff written in Claude Code is continued in Codex,
  and the reverse, with tool versions and OS recorded.
- A test shows that a changed HEAD is reported as stale, and that a missing
  verify run is reported as not run.
- The file is ignored by git in `create` and `init` projects, in all five
  profiles.
- `token-report` shows no net growth in startup context, and the retired
  sections are gone from all five profiles.
