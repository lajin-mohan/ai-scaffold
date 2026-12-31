# API coverage, lean core and lighter defaults implementation plan

**Date:** 2026-12-31. **Base:** `dev` at `44bd559` (merged #210 and predecessors).
**Status:** Corrected 84/90 design approved 2026-12-31; runtime implementation and model sessions remain on hold.
**Existing items:** [117A](../../tasks/todo/117-api-standards-coverage.md),
[84](../../tasks/todo/84-context-load.md), and 90 in the [roadmap](pre-npm-publish-todo.md).
This combines their planning without creating a replacement ticket or roadmap.
The [instruction inventory](84-90-instruction-inventory.md) and
[pack/migration design](84-90-pack-migration-design.md) define the next review.
The approved [baseline record](84-90-baseline-record.md) pins L1/L6; it is not
execution authorization. Prior proposal language describes unimplemented APIs.

## Outcome and boundaries

Make API guidance reachable first, then reduce ordinary engineering setup to a
small shared core and eight default commands. Optional packs provide deeper
workflows. Preserve security, verification, project-owned files and intentional
stack differences across Node, Python, Go, Laravel and generic profiles.
Claude Code and Codex remain the team targets; native adapter work and live
conformance evidence stay with 104/98. Static compatibility is not runtime proof.

## Prerequisite: 117A (#210)

- One `AGENTS.md` line routes endpoint additions, changes and reviews to the
  existing API rule; the backend reviewer reads that rule and the approved
  contract. Missing contracts are unavailable, never a conformance pass.
- Rule and reviewer agree on precedence: approved contract, established project
  conventions where silent, scaffold defaults otherwise. Surface conflicts for
  clarification; preserve security requirements and avoid unilateral rewrites.
- Add narrow patterns for Python routers/views/URLs, singular Go handler,
  Java controllers and C# endpoint layouts. Retain existing Laravel/controller
  coverage. Tests cover each new pattern positively and negatively. Django/MVC
  matches require inspection: HTML rendering is outside the API rule's scope.
- Inline ASP.NET `Program.cs` and arbitrary layouts rely on the shared pointer;
  do not load API rules for every C# entry point or claim universal path coverage.
- Run lint, typecheck/governance, relevant tests and packed-project checks across
  all five profiles. Only the pointer adds startup text; record the static delta
  in PR evidence, not permanent product prose.
- Keep 117 open for pending runtime acceptance: planted status/envelope/list
  defects, a correct endpoint, established alternative conventions and Codex
  reading the rule, with tool versions recorded. No live sessions run now.

117B OpenAPI generation and executable contract validation are deferred.
117A is guidance, not an API-conformance guarantee in `scripts/verify`.

## Shared core and content destinations (84/C5)

| Location | Intended content |
|---|---|
| `AGENTS.md` | Project commands, completion evidence, approval boundaries, essential safety and short pointers, including 117A |
| `CLAUDE.md` | Imports and Claude-specific loading/hook notes; remove duplicated workflow text |
| `PROJECT.md` | Project-owned context, preserved byte-for-byte; no moving large maps into this imported file to disguise startup cost |
| Scoped rules | Applicable API, testing, security, accessibility and stack requirements, regardless of optional packs |
| On-demand resources | Long maps, stack detail, staged delivery procedures and specialist checklists |

Record each removed/moved instruction's source, destination, reason and loading
condition. C5 removes emphasis without removing requirements. Preserve secrets,
destructive-action approvals, applicable tenant isolation and external-effect
approval. Keep constitution ownership and precedence unchanged. Edited managed
files use normal conflict preview/`.ais-new`; extraction produces a separate
candidate and never overwrites project context.

## Proposed defaults and allocation (90)

Eight existing commands: `ais-bootstrap`, `ais-plan`, `ais-debug`, `ais-review`,
`ais-gen-tests`, `ais-health`, `ais-commit`, `ais-what-next`. Keep `ais-*` names;
`ais-health` checks code quality, while CLI `ais doctor` checks installation.
These command files are Claude assets; Codex gets the underlying actions and
executable checks, with native discovery delivered separately by item 104.

| Group | Commands beyond the eight | Agents | Skills |
|---|---|---|---|
| Core | None | backend-reviewer, frontend-reviewer, security-reviewer, qa-reviewer, debugging-agent | systematic-debugging |
| Delivery | ais-api-spec, ais-architecture-review, ais-create-brd, ais-estimate, ais-kickoff, ais-lessons, ais-qa-plan | api-architect, architect, critic-agent, documentation-writer, estimator, pm, solution-analyst, supervisor-agent | backend-api-design, project-delivery-workflow |
| UX | ais-qa, ais-ux-analysis, ais-ux-design-prompt, ais-ux-handoff, ais-ux-review | ux-designer, ux-flow-designer, ux-requirement-analyst | accessibility-check, design-system, frontend-patterns, ux-audit, ux-review, ux-system, ux-workflow |
| Infrastructure | ais-deployment-review | devops-engineer | cloud-deployment, database-optimization, iac-best-practices |
| Compliance (deferred) | No V1 pack ID | No dedicated current agent | Applicable compliance rules stay core; no separate resources justify an empty pack |

The inventory accounts for every shared asset across five profiles, not a proven optimal footprint.
Audit references before moving assets, including memory's `ais-lessons` pointer
and review's UX references. Required checks still apply without a specialist
pack: use direct guidance or report unavailable, never silently waive them.
Routine reviews use one consolidated pass; specialist depth follows actual risk,
not line counts. Findings need affected code, trigger, consequence and evidence.
Keep scripts/verify, git hooks, activated CI and Stop-hook failure semantics intact.

## Proposed pack lifecycle

Use the existing create/init/update planner and ownership pipeline. Optional
sources live outside discovery, e.g. `templates/<profile>/packs/<id>/...`, with
an explicit package allowlist. Copy only selected assets to native discovery
folders; no symlinks or dormant agents/descriptions in those folders.
Propose `--packs <ids>` on create/init/update (`none` means core only), no new
command. Validate IDs/dependencies before writing, persist selection through
`.ai-scaffold.json` migration, and preserve it when the flag is omitted.
Fresh installs default to core; legacy manifests preserve the current full
surface until explicit opt-in. Selection changes use preview and `--apply`.
Remove only pristine managed assets; retain edited/unowned files with notice
and disclose their discovery cost. Backup selection and files, rollback failed
applies, ensure repeat-apply idempotence and preserve edits when re-enabling.
No silently added verify command for init adopters; their checks remain theirs.
The detailed design adds same-version selection, manifest schema 3, retained-file
tracking and incomplete-transition reports; these are proposals, not shipped APIs.
Review corrections require same-version reconciliation even without flags and
explicit per-path restore/keep-local/omit resolutions. Integration helpers stay
core in V1 so pack removal cannot break existing custom references. The design
specifies deterministic convergence/rollback cases; none is runtime-implemented.

## Measurement gate and implementation sequence

1. Land 117A (#210) with deterministic evidence; keep runtime acceptance open.
2. Design approved; the dated [L1/L6 amendment](../../evals/smoke/THRESHOLDS.md)
   pins post-117A/pre-84/90 source `42236af` and its exact tarball/checksum.
   Use the baseline record's amended protocol digest for both fresh sets.
   Published 0.21.0 and the old 0.20.1 pilot remain historical references.
3. Only after separate session authorization, complete API probes and the fresh
   lean-core before set using the repaired reporter. Preserve all old evidence.
   Keep task/repeat/safety thresholds, actual model/tool/settings and protocol
   fixed across paired sets. The [L8 audit](84-90-l8-cache-audit.md) confirms
   historical zero extraction; preserve its scope caveats/readiness checklist.
   Any later required harness fix needs a new dated freeze before either set.
4. Implement pack lifecycle, then lighter defaults and core/C5 trimming in
   reviewable PRs. Inventory once, preserve 117A in core and record exact commits.
5. Run deterministic acceptance, then separately authorized after/context probes,
   including API-routing regression checks. Both lean artifacts include 117A;
   do not infer API effectiveness from the lean comparison. No invalid, stopped
   or incomplete evaluation supports a verdict.

Before steps 3-5, implementation authorization for 84/90 and session authorization
remain separate. Until the baseline gate is met, only planning for 84/90 proceeds.
Packed acceptance covers all profiles and supported pack selections; create/init/
update, legacy manifests, edits/custom assets, conflicts, rollback and idempotence
on Windows/Linux. Meet item 84's budget and L6 reduction without gaming imports;
record actual figures in PR evidence. Verify passing/failing checks remain visible.
Native tool claims require 98's evidence, not file-presence or static estimates.

Deferred: 117B, 116 handoff (shared-skill and benefit gates), 104/98 implementation,
109 test-quality tooling, constitution changes, shared-template extraction (34),
Cursor/Copilot adapters, UX add-on 114, enterprise management and modernization.
