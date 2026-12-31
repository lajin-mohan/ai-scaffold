# 84/90 pack and migration design

**2026-12-31 — proposed implementation contract.** Inventory/design work is
authorized; runtime implementation, default changes and model sessions are not.
See the [inventory](84-90-instruction-inventory.md) and
[combined plan](84-90-lean-core-lighter-defaults-plan.md). This extends existing
items 84/90; it introduces no new feature ticket or competing roadmap.

## Catalogue and loading boundaries

Initial IDs: `delivery`, `ux`, `infrastructure`; core is implicit and mandatory.
Eight core commands remain as proposed in the combined plan. Move `ais-qa-plan`
to Delivery: it plans backend/auth tests as well as UI tests. Compliance rules
stay core; no empty `compliance` pack. API rules/reviewer and 117A pointer stay
core; a future API-contract pack is 117B. Pack names are not new stack profiles.

Propose a packaged `templates/packs.json` catalogue with `schema: 1`, IDs,
descriptions, `requires` and explicit relative source/target entries per profile.
Core sources stay under `templates/<profile>/`; optional sources move to
`templates/<profile>/packs/<id>/<original-target>`. Entire skill subtrees travel
together. Extend the npm allowlist, and exclude `packs/**` from the ordinary
recursive file walk before selecting entries: otherwise files can leak into
`.ai-scaffold/` even when not selected. Install only selected native targets;
do not install the catalogue or inactive assets into discovery directories.

Use one resolver in create/init and update-render; include generated guides and
seed builders, not just copied files. Validate containment, normalized path
identities, reserved suffixes, unique targets, required sources, missing/cyclic
dependencies and all-profile coverage before writes. No symlinks, remote packs,
post-install actions, new dependencies or extra top-level CLI command.
V1 packs require core only; cross-pack assistance is conditional as below.

## Instruction dependencies to resolve before moving assets

These are concrete edges in the current templates; they are implementation
work, not changes made here. Both command bodies and discovery descriptions
must describe the selected behaviour. No automatic agent fan-out is required.

| Source | Current edge | Planned treatment |
|---|---|---|
| AGENTS/CLAUDE map and delivery note | Always names project-delivery-workflow | Conditional installed-workflow pointer; ordinary work uses core |
| ais-bootstrap Write Step | Edits pm, solution-analyst, notify-review and excluded guides | Visit only installed assets; do not create absent optional files |
| ais-plan Verification/Notes | Requires UX review/handoff and delivery references | Direct applicable UI checks; workflow artifacts required only in that requested workflow |
| ais-review Process/Matrix/Notes | architect, UX commands and five-agent default | Consolidated routine review; risk lenses inline if specialist absent; never waive security/tests |
| ais-what-next stage engine | Estimates, kickoff, UX and deployment commands | Ordinary next-step route; full staged route only when requested and available |
| ais-health Related Commands; generated MEMORY | ais-lessons | Read/search tasks/lessons.md directly; optional command remains an enhancement |
| ais-gen-tests and qa-reviewer | ais-qa browser step | Project E2E/browser command directly, or not verified with the existing approval boundary |
| frontend-reviewer and ux-rules | Bundled design/tokens/handoff | Project design contract and core UI checks; deep workflow references stay in UX |
| dev role/tutorial | ais-lessons and critic alias | Direct lessons/checks, canonical critic-agent only when available; deduplicate command list |
| qa role/tutorial; delivery governance | ais-qa and staged UI gates | Delivery QA planning remains useful alone; direct browser evidence or clearly unavailable step |
| owner role/tutorial; delivery workflow | ais-deployment-review | Existing project release/check process; infrastructure assistant optional, deployment approval unchanged |
| ux-rules Hard Gates/Related | UX assets referenced even without pack | Split workflow reference from core UI quality; retain project-mandated approvals |

No pack may implicitly enable another. If a requested workflow cannot proceed
without a missing resource/tool, explain the unmet step and how to select it;
do not mark it passed. Selecting a pack installs assistance, not authorization
to deploy, contact services, modify personal data or relax project policy.

## Selection and manifest contract

Propose `--packs delivery,ux` and `--packs none` on create/init/update. The
argument is a complete replacement selection, never an additive toggle. Trim
whitespace, require canonical lowercase IDs, sort storage, reject duplicates,
unknown IDs, empty input, repeated flags and `none` mixed with IDs. Core cannot
be removed. Help lists IDs; existing flags/exit meanings remain authoritative.

| Situation | Omitted flag | Explicit flag |
|---|---|---|
| New create/init | Core only, mode explicit | Exact validated selection |
| Update with recorded selection | Preserve it | Replace requested selection, preview then --apply |
| Legacy manifest, version upgrade | Preserve full existing pack surface | Explicit opt-in to lighter selection |
| Same package version | Existing current/no-write behaviour | Plan selection changes; equality is no-op unless unresolved conflicts remain |
| Repeated init of an installed project | Preserve existing install/selection | Refuse selection changes; direct user to update |

Propose manifest schema 3 with `packs: { mode, selected, retained }`.
`mode` is `explicit` or `legacy-full`; `selected` is the sorted requested ID
array; `retained` contains `{ path, pack, reason }` for protected residuals and
user-deletion tombstones. It is bookkeeping, never permission to read a path.
Fresh manifests include schema/classified records; shape-triggered migration
runs schema-2 first if needed, then supplies schema 3 in memory. A legacy full
selection freezes the three V1 IDs, not a wildcard for future packs. Existing
settings, commands, install mode and `install.agentsCore` remain intact.

Validate the whole shape, known selected IDs and contained retained paths;
bound retained records by MAX_RECORDS and retain existing manifest byte caps.
historical targets may remain retained after leaving the current catalogue.
reject unsupported future schemas before rendering/applying. Update both the
validator and the writer: buildManifestAfter currently hardcodes schema 2.
First ship under a newer package version so older CLIs hit the existing
downgrade refusal; do not claim old CLIs understand pack metadata. Legacy mode
preserves asset availability, not byte-frozen templates; ordinary approved
fixes still update them, with behavioural changes accounted for in the ledger.

## Migration, ownership and transaction

1. Parse/validate selection, resolve catalogue and compute migration in memory.
   Preview stays read-only. Apply retains its normal exclusive lock, interrupted
   recovery, git-safety checks and file preconditions; invalid input produces no
   persistent content changes. Do not reintroduce --force or overload settings
   --keep-removed/--restore-removed as file/pack ownership controls.
2. Extend both current-version early returns in update-preview/update-apply-run
   for an explicit selection request. Compute the full plan rather than saying
   current before checking pack changes. Preview/apply must resolve identically.
3. Use selected renders plus prior records to plan retirements. Derive ownership
   through existing classifyPath/pathKey and its more-restrictive stored class.
   Never infer ownership merely from a catalogue entry or matching bytes.
4. For a disabled pristine managed asset, use remove/drop-record. For an edited
   asset, keep it and persist a retained marker before the existing orphan-kept
   path drops its managed record. Carry user-deleted markers too, so re-enabling
   does not resurrect a deliberate deletion. Preserve user data, seeded files,
   project rules, custom hooks and settings exceptions under existing classes.
5. On re-enable or a new collision, consult retained/ownership state before
   managedAction's equal-text shortcut. Protected files stay user-controlled;
   report unresolved paths even if bytes match the render. Offer a manual merge
   or moving the retained file aside; only a missing target with no deletion
   marker may be added automatically. No automatic adoption/cleanup feature.
6. Existing add/replace/conflict/.ais-new semantics otherwise apply, including
   refusal of differing existing sidecars. Append selection/retention metadata
   to the same final manifest operation as files/settings; journal, backup and
   crash recovery cover them together. Retain raw/hashLf and stale-read checks.
   Clear a retained marker only when its corresponding resolution commits.

Implementation touchpoints: [file planning](../../src/cli/core/file-plan.js),
[render pipeline](../../src/cli/core/update-pipeline.js),
[manifest validation](../../src/cli/core/update-manifest.js),
[migrations](../../src/cli/core/migrations/index.js),
[manifest writer](../../src/cli/core/update-manifest-after.js), and
[transaction operations](../../src/cli/core/update-apply-ops.js).

Requested selection can be saved alongside unresolved conflicts, matching the
existing safe-partial-apply behaviour. Reports must distinguish requested from
effective: list retained discovered paths, missing/user-deleted assets and
conflicts, and return exit 2 for an incomplete selection transition. Never say
fully disabled/enabled merely because selected changed. Enumerate discovery
filenames with containment checks, not user-file contents; unavailable scans
remain unavailable. Unsafe paths/operations remain exit 1. Idempotent complete
selection repeats write nothing; unresolved repeats remain disclosed.

Propose preview/apply JSON schemas `/2` with selection before/after, legacy-mode
notice, pack/reason per affected entry and unresolved/residual paths. Update
text output, status/doctor and docs/commands/controls/CLI guides consistently;
configured/discovered does not mean exercised/passed in either coding tool.

## Implementation slices and acceptance gates

After the approved baseline gate, implement catalogue/validation first, then
selection-aware create/init/update and transaction tests, then default/core
content edits. Each slice needs a packed artifact; no templates or CLI change
in this design PR. Do not treat static inventory counts as a benefit claim.

Deterministic matrix: all five profiles, all eight V1 pack subsets, create/init,
schema-1/2 legacy and schema-3 explicit updates, same-version changes and no-ops;
edited/unowned/equal-byte collisions, user deletion, re-enable, retained files,
custom rules/hooks, init-owned AGENTS/constitution, existing sidecars, invalid
IDs/dependencies/paths, CRLF/case aliases, read-only paths, dirty/no-git handling,
lock/stale-plan failures, interrupted apply and manifest/files rollback. Compare
preview/apply selection; verify packed optional sources never leak into output.
Audit core+each subset for dangling instructions and descriptions; keep passing
and failing executable checks observable. Existing release checks/CI still apply.
Review precision still requires findings checked against the diff and a recorded
pilot false-finding rate when sessions are separately authorized.

L1/L6 remain unchanged until a separately approved dated amendment. Keep the
post-117A/pre-84/90 artifact pinned for the proposed primary before set. API
acceptance probes, item 99 runs, context sessions and model evaluations remain
paused. Keep 84/90/99 open; native Codex delivery/evidence remains 104/98.
