# 84/90 instruction and asset inventory

Design snapshot: 2026-12-31, `dev` at `44bd559` (merged PR #210;
same template content as its tested head `892d750`).
All five profiles have the same 125 `.claude/` source paths and normalized text;
each is classified once below, including scripts and configuration. This is a
static inventory, not evidence of runtime discovery or effectiveness.
See the [migration design](84-90-pack-migration-design.md) and
[combined plan](84-90-lean-core-lighter-defaults-plan.md). No files move here.

## Instruction destination ledger

Sources are generated-project templates, not maintainer-root governance. Preserve
requirements; move examples only with an accurate task-specific read pointer.
Core guides belong outside auto-discovered rule/skill directories, under managed
`.ai-scaffold/guides/`. No text is relocated or removed in this design PR.

| Current source/section | Proposed destination and loading condition | Preservation rule |
|---|---|---|
| AGENTS introduction, Project, Commands | Short core: identity/risk, real commands and context pointer | PROJECT remains project-owned and imported by Claude; no invented commands |
| AGENTS Repository map | Minimal core pointer; long map in on-demand core guide | Moving data to imported PROJECT does not disguise startup cost |
| AGENTS How to work, Security boundaries, Git, Ask before | Keep essential approval, evidence, testing and safety boundaries | Human identity, destructive/external-effect approval and applicable tenant checks remain |
| AGENTS Code conventions | Short constraints, detailed examples in scoped coding/stack rules | Validation, layering, observable errors and migration safety preserved |
| AGENTS Where the detail lives | Keep 117A API pointer; selection-aware references | No unconditional invocation of an absent asset |
| CLAUDE rules/hooks/commands notes | Imports, loading caveats, executable-check pointers | Do not claim other tools have Claude hooks or native slash commands |
| CLAUDE delivery/memory/lessons/task/escaping notes | Brief pointer; selected workflow or on-demand core guide for detail | Preserve task/lesson and safe Windows editing instructions; never rewrite user memory |
| ai-coding-rules sections 1-7, 10-11 | Scoped evidence/safety rules; long examples and duplicate quick card in core guides | Uncertainty, verification, provenance and completeness preserved |
| ai-coding-rules sections 8-9 | Short triggers; investigation details in systematic-debugging, decision-brief example in core guide | Preserve reproduce/hypothesis/scope/stop conditions and decision disclosure |
| Coding, testing, security, branching, API, compliance and stack rules | Core scoped rules; long examples in named core guides | Pack selection never disables applicable engineering obligations |
| ux-rules sections 1, 4, 5 and token enforcement | Core UI checks using the project's design constraints/tokens | Preserve states, accessibility, responsiveness and themes without bundled UX skills |
| ux-rules sections 2-3, 6-7, workflow gates and Related | UX workflow reference, read when that workflow is requested | Preserve analysis/Figma/handoff gates in that workflow; no waiver of project policy |
| Core commands/reviewers below | Everyday actions, direct checks when optional assistants are absent | Risk-based review, API checking and test evidence remain mandatory |
| Optional assets and their subtrees | Selected pack, original project-relative target | Retain substantive instructions; C5 rewords emphasis only |
| buildMemoryFile/buildContextFile in content-templates.js | Selection-aware future seeds; existing user data untouched | MEMORY.template.md is an exemplar, not the active MEMORY generator |
| buildConstitution; buildStarterProject | Keep ownership/precedence; PROJECT remains seeded | No constitution merge/takeover of init-owned files |
| Published commands/controls/CLI guides and role indexes | Catalogue-aware indexes and conditional workflows | Cover generated/namespaced guides as well as raw template assets |

## Complete shared asset allocation

Paths are relative to each [profile](../../templates/node/). Core remains
installed; named groups are proposed pack IDs. Skill subtrees move together.

| Source path | Proposed disposition |
|---|---|
| `.claude/MEMORY.template.md` | core seed; preserve user data |
| `.claude/agents/api-architect.md` | delivery |
| `.claude/agents/architect.md` | delivery |
| `.claude/agents/backend-reviewer.md` | core |
| `.claude/agents/critic-agent.md` | delivery |
| `.claude/agents/debugging-agent.md` | core |
| `.claude/agents/devops-engineer.md` | infrastructure |
| `.claude/agents/documentation-writer.md` | delivery |
| `.claude/agents/estimator.md` | delivery |
| `.claude/agents/frontend-reviewer.md` | core |
| `.claude/agents/pm.md` | delivery |
| `.claude/agents/qa-reviewer.md` | core |
| `.claude/agents/security-reviewer.md` | core |
| `.claude/agents/solution-analyst.md` | delivery |
| `.claude/agents/supervisor-agent.md` | delivery |
| `.claude/agents/ux-designer.md` | ux |
| `.claude/agents/ux-flow-designer.md` | ux |
| `.claude/agents/ux-requirement-analyst.md` | ux |
| `.claude/commands/ais-api-spec.md` | delivery |
| `.claude/commands/ais-architecture-review.md` | delivery |
| `.claude/commands/ais-bootstrap.md` | core |
| `.claude/commands/ais-commit.md` | core |
| `.claude/commands/ais-create-brd.md` | delivery |
| `.claude/commands/ais-debug.md` | core |
| `.claude/commands/ais-deployment-review.md` | infrastructure |
| `.claude/commands/ais-estimate.md` | delivery |
| `.claude/commands/ais-gen-tests.md` | core |
| `.claude/commands/ais-health.md` | core |
| `.claude/commands/ais-kickoff.md` | delivery |
| `.claude/commands/ais-lessons.md` | delivery |
| `.claude/commands/ais-plan.md` | core |
| `.claude/commands/ais-qa-plan.md` | delivery |
| `.claude/commands/ais-qa.md` | ux |
| `.claude/commands/ais-review.md` | core |
| `.claude/commands/ais-ux-analysis.md` | ux |
| `.claude/commands/ais-ux-design-prompt.md` | ux |
| `.claude/commands/ais-ux-handoff.md` | ux |
| `.claude/commands/ais-ux-review.md` | ux |
| `.claude/commands/ais-what-next.md` | core |
| `.claude/hooks/commit-msg` | core safety/verification |
| `.claude/hooks/governance-file-guard.sh` | core safety/verification |
| `.claude/hooks/jira-sync.py` | core; inactive integration helper (V1) |
| `.claude/hooks/notify-review.py` | core; inactive integration helper (V1) |
| `.claude/hooks/post-write-console-warn.sh` | core safety/verification |
| `.claude/hooks/pre-bash-quality-gate.sh` | core safety/verification |
| `.claude/hooks/pre-commit` | core safety/verification |
| `.claude/hooks/pre-commit-secrets` | core safety/verification |
| `.claude/hooks/pre-dangerous-bash-guard.sh` | core safety/verification |
| `.claude/hooks/pre-secret-guard.sh` | core safety/verification |
| `.claude/hooks/pre-write-fact-check.sh` | core safety/verification |
| `.claude/hooks/stop-verify.sh` | core safety/verification |
| `.claude/lib/settings.ts` | core configuration |
| `.claude/memory/architecture-decisions.md` | core seed; preserve user data |
| `.claude/memory/audit-log.example.jsonl` | core seed; preserve user data |
| `.claude/memory/business-rules.md` | core seed; preserve user data |
| `.claude/memory/known-issues.md` | core seed; preserve user data |
| `.claude/memory/project-context.md` | core seed; preserve user data |
| `.claude/memory/role-based-orchestration.md` | core seed; preserve user data |
| `.claude/roles/README.md` | core; repair optional references |
| `.claude/roles/architect.yaml` | delivery |
| `.claude/roles/dev.yaml` | core; repair optional references |
| `.claude/roles/owner.yaml` | delivery |
| `.claude/roles/qa.yaml` | delivery |
| `.claude/roles/tutorials/architect-role-tutorial.md` | delivery |
| `.claude/roles/tutorials/dev-role-tutorial.md` | core; repair optional references |
| `.claude/roles/tutorials/owner-role-tutorial.md` | delivery |
| `.claude/roles/tutorials/qa-role-tutorial.md` | delivery |
| `.claude/roles/tutorials/ux-role-tutorial.md` | ux |
| `.claude/roles/ux.yaml` | ux |
| `.claude/rules/ai-coding-rules.md` | core scoped |
| `.claude/rules/api-standards.md` | core scoped |
| `.claude/rules/branching-rules.md` | core scoped |
| `.claude/rules/coding-standards.md` | core scoped |
| `.claude/rules/compliance-rules.md` | core scoped |
| `.claude/rules/security-rules.md` | core scoped |
| `.claude/rules/stacks/backend-coldfusion.md` | core scoped |
| `.claude/rules/stacks/backend-dotnet.md` | core scoped |
| `.claude/rules/stacks/backend-golang.md` | core scoped |
| `.claude/rules/stacks/backend-java.md` | core scoped |
| `.claude/rules/stacks/backend-node.md` | core scoped |
| `.claude/rules/stacks/backend-php.md` | core scoped |
| `.claude/rules/stacks/backend-python.md` | core scoped |
| `.claude/rules/stacks/frontend-react.md` | core scoped |
| `.claude/rules/testing-rules.md` | core scoped |
| `.claude/rules/ux-rules.md` | core + ux split |
| `.claude/settings-overrides.template.json` | core configuration |
| `.claude/settings.json` | core configuration |
| `.claude/settings.local.example.json` | core configuration |
| `.claude/skills/accessibility-check/SKILL.md` | ux |
| `.claude/skills/backend-api-design/SKILL.md` | delivery |
| `.claude/skills/cloud-deployment/SKILL.md` | infrastructure |
| `.claude/skills/database-optimization/SKILL.md` | infrastructure |
| `.claude/skills/design-system/SKILL.md` | ux |
| `.claude/skills/design-system/scripts/check-tokens.sh` | ux |
| `.claude/skills/frontend-patterns/SKILL.md` | ux |
| `.claude/skills/iac-best-practices/SKILL.md` | infrastructure |
| `.claude/skills/project-delivery-workflow/SKILL.md` | delivery |
| `.claude/skills/project-delivery-workflow/references/agent-handoff-protocol.md` | delivery |
| `.claude/skills/project-delivery-workflow/references/definition-of-ready.md` | delivery |
| `.claude/skills/project-delivery-workflow/references/dod-rules.md` | delivery |
| `.claude/skills/project-delivery-workflow/references/governance.md` | delivery |
| `.claude/skills/project-delivery-workflow/references/manual-review-checklist.md` | delivery |
| `.claude/skills/project-delivery-workflow/references/review-rules.md` | delivery |
| `.claude/skills/systematic-debugging/SKILL.md` | core |
| `.claude/skills/ux-audit/SKILL.md` | ux |
| `.claude/skills/ux-review/SKILL.md` | ux |
| `.claude/skills/ux-system/COMPONENT_RULES.md` | ux |
| `.claude/skills/ux-system/DESIGN_SYSTEM.md` | ux |
| `.claude/skills/ux-system/DESIGN_TOKENS.md` | ux |
| `.claude/skills/ux-system/SKILL.md` | ux |
| `.claude/skills/ux-system/UX_PATTERNS.md` | ux |
| `.claude/skills/ux-workflow/SKILL.md` | ux |
| `.claude/templates/adr-template.md` | delivery |
| `.claude/templates/analytics.md` | ux |
| `.claude/templates/api-contract-template.md` | delivery |
| `.claude/templates/brd-template.md` | delivery |
| `.claude/templates/cr-template.md` | delivery |
| `.claude/templates/dashboard.md` | ux |
| `.claude/templates/estimation-template.md` | delivery |
| `.claude/templates/lld-template.md` | delivery |
| `.claude/templates/page-layout.md` | ux |
| `.claude/templates/release-notes-template.md` | delivery |
| `.claude/templates/sow-template.md` | delivery |
| `.claude/templates/test-case-template.md` | core |
| `.claude/templates/uat-template.md` | delivery |
