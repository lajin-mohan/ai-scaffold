# 117 — API standards applied when implementing and reviewing

## Status

Open. Part A implementation approved by the maintainer on 2026-12-31; Part B
remains proposed, P2. Part A is P1 and precedes the 84/90 lean-core changes.

## Part A progress — 2026-12-31

Guidance and static coverage implemented in all five profiles: one shared-core
API pointer, contract-aware backend review, project-convention precedence in
the rule itself, and seven additional extension-specific path patterns.
The scope tests include positive/negative cases for each new pattern, plus
already-covered Laravel routes and ASP.NET controllers. HTML templates do not
match the new patterns; Django views and MVC controllers still need inspection
to distinguish API work from HTML rendering. Inline ASP.NET `Program.cs` and
other custom layouts use the shared pointer; filename coverage is not universal.

The [combined plan](../../docs/process/84-90-lean-core-lighter-defaults-plan.md)
keeps API guidance in the proposed core and separates its acceptance from the
later lean-core comparison. Only 117A implementation is approved now; 84/90
defaults and the proposed L1/L6 baseline amendment still need review.

**Acceptance remains open:** packed-project static checks do not establish
Claude review accuracy or Codex rule consumption. The planted-defect/correct
endpoint and alternative-envelope probes are pending separate authorization.
No model evaluations or live agent sessions run in this change. Part B adds
the executable contract check later; this guidance is not an enforcement gate.

Static validation: lint and typecheck/governance pass; 88 relevant tests pass,
with one existing Windows executable-bit skip. An isolated installed tarball
generates all five profiles with the shared rule/reviewer and one API pointer;
startup estimates remain within budget. No runtime-conformance verdict is made.

Layout references checked 2026-12-31:
[FastAPI routers](https://fastapi.tiangolo.com/tutorial/bigger-applications/),
[Django URL dispatch](https://docs.djangoproject.com/en/6.0/topics/http/urls/),
[Spring controllers](https://spring.io/guides/gs/rest-service/), and
[Laravel routing](https://laravel.com/php/docs/12.x/routing).
[ASP.NET route handlers](https://learn.microsoft.com/en-us/aspnet/core/fundamentals/minimal-apis/route-handlers?view=aspnetcore-10.0)
may be inline or separate; `Endpoints/` and `*Endpoints.cs` are supported
project layouts, not required framework conventions. Likewise the
[Go layout guide](https://go.dev/doc/modules/layout) does not mandate `handler/`;
the singular form is a supported project convention alongside existing `handlers/`.

## Problem

Original gaps, checked on `dev` at `aa1933f` before this change:

| # | Gap | Evidence |
|---|---|---|
| 1 | The backend reviewer does not check status codes, response envelope, versioning or the approved contract, and never names `api-standards.md`. The QA reviewer covers "response contract" as a test-evidence category only | `agents/backend-reviewer.md`, `agents/qa-reviewer.md:20` |
| 2 | The rule loads only for the paths it lists. FastAPI `routers/` is missed unless it sits under `api/`; other common layouts are likely missed too | `rules/api-standards.md:1-14` |
| 3 | Path loading is a Claude Code feature. In Codex and other tools the agent sees only a general pointer to `.claude/rules/` in `AGENTS.md` | `AGENTS.md`, repository map |
| 4 | Nothing checks code against the contract. `/ais-api-spec` saves Markdown (`docs/api/<name>-contract.md`), which a tool cannot validate | `commands/ais-api-spec.md`, Notes; `scripts/verify` |

## Part A — make the existing rules apply (gaps 1–3)

Small, text and test changes only, in all five profiles.

1. **Reviewer:** when a change touches an endpoint, `backend-reviewer` reads
   `api-standards.md` and the approved contract if there is one, and reports
   differences in method, path, status codes, envelope, error codes, pagination
   and versioning. It points to the rule instead of copying it, so the two
   cannot drift. No contract found is reported as such, not as a pass.
2. **Existing conventions win:** if the project already has a different
   envelope or URL style, the reviewer checks consistency with that and does not
   demand a rewrite.
3. **Paths:** test each candidate against real framework layouts before adding
   it: FastAPI `routers/`, Django `views.py` and `urls.py`, Go `handler/`,
   Laravel `routes/api.php`, Spring `*Controller.java`, ASP.NET endpoints. Add
   only globs that do not also match ordinary UI code; for example a bare
   `**/views/**` would match Blade templates.
4. **Other tools:** one line in `AGENTS.md`: before adding, changing or
   reviewing an HTTP endpoint, read `.claude/rules/api-standards.md`. No rule
   text is copied into startup context.

### Done when

- `rule-scope.test.js` has a matching and a non-matching case for every new
  glob.
- In a packed project, a planted endpoint with a wrong status code, a wrong
  envelope and an unpaginated list is reported by `/ais-review`, and a correct
  endpoint gets no API finding. Tool version and results recorded.
- The same endpoint task in Codex shows the rule file being read.
- `token-report` startup growth is that one line only; `check-governance`
  passes.

## Part B — an automated contract check (gap 4)

Only an executable check gives a guarantee; part A remains guidance.

1. `/ais-api-spec` can also write an OpenAPI 3.x file, or use the one the
   framework generates. One of them is named as the source of truth.
2. An **opt-in** step in `scripts/verify` compares the running or generated API
   with that file. Tools are chosen per stack at implementation time and checked
   against current releases; none is added as a default dependency.
3. With no OpenAPI file the step reports "not configured", never "passed".
4. Start with one profile that has a pilot user, then decide on the others.

### Done when

- In a packed project of that profile, changing a response field without the
  contract fails `scripts/verify`; a matching change passes.
- A project without an API sees no new step, dependency or failure.

## Order

- **Part A:** first work after the 0.21.0 release, before row 3 (lean core), so
  row 3 trims the corrected text once. It must not delay the release. The next
  item 99 re-run records that it includes this change.
- **Part B:** 0.22.0 or later, once a pilot project with an API agrees to try
  it. It builds on the item 87 `scripts/verify` contract.

## Not in scope

GraphQL and gRPC rules, an API gateway or mock server, and rewriting existing
adopter APIs to the scaffold's envelope.
