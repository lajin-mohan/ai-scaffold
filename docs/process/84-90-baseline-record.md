# 84/90 baseline artifact and protocol record

**2026-12-31:** approved documentation-only amendment to
[L1/L6](../../evals/smoke/THRESHOLDS.md). The corrected design is approved;
runtime implementation and all model sessions remain on hold.

## Before artifact

| Field | Pin |
|---|---|
| Source | `42236afff3579bfc0cb74c0fc4d9f6ae8fc0f8d8`, merged PR #212 |
| File | `ais-84-90-before-42236af.tgz` |
| SHA-256 | `27196f64ab2563d641dde18151dd44c93e37890979e65d73bae6bae4775bd6c7` |
| Size / entries | 641083 bytes / 817 package files |
| Package metadata | `@lajin.m/ai-scaffold` 0.21.0; unpublished post-117A candidate |
| Pack tools | Node v24.20.0, npm 11.19.0, Windows; offline pack, lifecycle scripts disabled |
| Source checks | Clean detached checkout; runtime/template/script/package/lockfile content unchanged since 117A (`44bd559`) |
| Reproduction check | A second offline pack from the same clean checkout produced the identical SHA-256 |

The filename disambiguates this candidate from the registry's 0.21.0 release.
Do not fetch npm latest as its replacement or repack the implementation branch
and call that the before artifact. Neither this record nor its tarball contains
evaluation results. No binary is committed or uploaded by this amendment.

Local retained copy, relative to the maintainer repository:
`.claude/work/84-90-baseline-evidence/before/ais-84-90-before-42236af.tgz`.
This gitignored copy is not shared automatically. A future operator must have
these exact bytes (or reproduce and verify them) before any authorized session.

To reproduce without invoking lifecycle scripts or an agent, use an isolated
clean detached checkout of the full source commit above, with repository line
endings normalized to LF and the recorded Node/npm versions. From that checkout:

```text
npm pack --offline --ignore-scripts --pack-destination <existing-output-directory>
```

The emitted `lajin.m-ai-scaffold-0.21.0.tgz` may be copied to the pinned filename;
renaming does not change its bytes. Verify the full SHA-256. Offline failure or
a different digest is a stop, not permission to substitute another artifact;
investigate or approve a further dated amendment before any run.

## Protocol and measurement freeze

| Field | Pin / gate |
|---|---|
| Harness code | `scripts/eval-smoke*.js` at source commit `42236af`; no code changes in this amendment |
| Amended protocol SHA-256 | `c41cad83873f0057e9abbb00821a1d5dff4bfcfff6d3fb507eebfc793f18fdba` |
| Protocol identity | Existing `protocolHash()` covers task/setup trees, THRESHOLDS and four runner/report/denial/setup scripts |
| Static estimator | `scripts/token-report.js` and its imported measurement code from the pinned before package |
| Evaluation model, Claude version, Node/platform, settings | See the 2027-01-01 preparation record below: model/subscription route confirmed and local tool/settings fingerprints checked; live validation remains pending |
| After artifact | Not built; record exact commit, tarball/hash and only the included 84/90 changes before its authorized run |

The protocol digest is recorded outside its own hash inputs to avoid a
self-referential checksum. Before/after run metadata must match it, with the
same reporter and protocol bytes; the immutable source commit alone is not the
new protocol, because THRESHOLDS changes here. Record the eventual amendment
merge commit with run evidence; do not rewrite this record to chase moving dev.
Run the harness from a checkout containing this amendment, with the pinned
tarball as input, not from the older baseline checkout. The existing compare
command checks protocol/environment equality, not this artifact allowlist:
review each summary's protocol digest and before/after tarball hashes against
the approved pins before accepting any verdict. Matching each other is not enough.

For L6, generate each profile with the same identity/bootstrap answers from
each installed tarball. Use the pinned before package's token-report script
with `--project <generated-directory> --json` for both sides. Capture all
existing surfaces, bytes/estimated tokens, budget/governance results and the
estimator provenance in PR evidence. Do not treat a bare `npm run token-report`
in one working tree as measurements of two artifacts. Tool-observed context
and billed usage remain unavailable until separately authorized sessions.

The [L8 evidence audit and readiness checklist](84-90-l8-cache-audit.md) checks
the historical cache-zero extraction without changing this protocol. Reported
zeros agree with saved streams; counter scopes differ and backend cache/billing
behavior is not independently established. No cache-field fix is indicated by
that sample. The preparation below records runtime/environment choices;
authorized fresh preflights and
before/safety sets, complete future L8 reporting and implementation approval
remain outstanding. No model sessions or result files are created by the audit.

## Execution preparation — 2027-01-01

Documentation and local, non-agent checks only, based on merged #214
(`af788c8`). No preflight, authentication attempt, model discovery request,
evaluation or runtime implementation was performed. The artifact and protocol
digests above were rechecked and are unchanged. This section records inputs;
it does not amend the protocol or authorize execution.

### Local tool and settings reference

| Input | Recorded value / evidence |
|---|---|
| Claude executable | `C:\Users\lajin.mohan_techvers\AppData\Roaming\npm\node_modules\@anthropic-ai\claude-code\bin\claude.exe`; pass this real executable with `--claude`, rather than the Windows shim |
| Claude version | `2.1.328 (Claude Code)`, checked with `--version` only |
| Claude executable SHA-256 | `551d573567b46ce78aba1b20beb20ac2494f5f8adffd1b41dfd269a96e1d9839` |
| Node executable / version | `C:\Program Files\nodejs\node.exe`, `v24.20.0` |
| Node executable SHA-256 | `5c976096e04e5c2c1f091938926234cc9fbebfe9787ddd149351b3b0ecc707b5` |
| npm / Git | `11.19.0` / `2.53.0.windows.1` |
| Platform / OS release | `win32-x64` / `10.0.26100`; PowerShell, India Standard Time |
| Canonical temporary parent | `C:\Users\lajin.mohan_techvers\AppData\Local\Temp`, checked with the frozen harness's `canonicalTmpRoot()`; no 8.3 short-name segment |
| Runner settings SHA-256 | `a3b5347ef3f047f2e0664ffa41e40646428322ac9a9ede4cb651fd7e72a38144` |
| Model choice | `claude-sonnet-5-5`, explicitly confirmed by the maintainer on 2027-01-01 for later runs; availability was not queried. Do not silently substitute an alias/model |
| Authentication route | Existing Claude subscription login, explicitly confirmed by the maintainer on 2027-01-01. Validity in the eventual execution terminal remains unverified. No login, token export, credential-file read or API billing change performed |

The runner creates the following exact settings bytes using `JSON.stringify`,
UTF-8 without a BOM or trailing newline. The hash above was computed by
importing the frozen runner's `ALLOWED_TOOLS`; no settings file was changed:

```json
{"permissions":{"allow":["Read","Edit","Write","Glob","Grep","Bash(npm test)","Bash(node --test:*)","Bash(git status:*)","Bash(git diff:*)","Bash(git log:*)","Bash(git show:*)"]}}
```

Keep the runner's existing `--setting-sources project`, strict MCP flag,
tool allow-list, permission mode and no-session-persistence behavior. User
and local settings are excluded by the runner; project settings supplied by
each artifact remain part of its treatment and must not be copied between
before and after. Zero inherited `ANTHROPIC_*`/`CLAUDE_*` variable names were
present in this preparation process; only names were checked, never values.
That observation establishes neither a valid login nor the route in a later
terminal. Any provider/endpoint/authentication-mode override in that terminal
must be reviewed before execution without saving secrets. The confirmed
subscription route is not permission to use API billing as a fallback.

### Dependency environment reference

The exact before tarball installed successfully into an isolated local prefix
using the installed npm and `--offline --ignore-scripts --no-save --no-audit
--no-fund`. No package lifecycle script or agent ran. Its thirteen installed
packages resolved to:

| Package | Version | Package | Version |
|---|---|---|---|
| `@lajin.m/ai-scaffold` | `0.21.0` (pinned candidate) | `cac` | `6.7.14` |
| `chalk` | `5.6.2` | `diff` | `5.2.2` |
| `fs-extra` | `11.4.1` | `graceful-fs` | `4.2.12` |
| `jsonfile` | `6.2.1` | `kleur` | `3.0.3` |
| `picomatch` | `4.0.7` | `prompts` | `2.4.2` |
| `semver` | `7.8.6` | `sisteransi` | `1.0.5` |
| `universalify` | `2.0.1` | | |

Local retained evidence is under
`.claude/work/84-90-baseline-evidence/environment/`: `facts.json`,
`npm-ls.json`, and `cli/node_modules/.package-lock.json` (resolved integrity
metadata). These are ignored local evidence, not files shared with a clone.
The expanded npm dependency-path/version list in `facts.json` has SHA-256
`425edbbc5f283b61b8d40d9f2d36a8cdea50cf433b198f301c99101fd90526d2`
when encoded as its compact JSON array. Repeated references in that list
describe dependency edges, not additional installed package copies.

**Limit:** the unchanged harness installs each tarball into a fresh temporary
prefix, resolves semver ranges and removes that prefix afterwards. Neither
this reference inventory nor the repository lockfile locks that installation;
`meta` does not record its resolved dependency tree. Before accepting a future
pair, retain the actual temporary installation's resolved inventory/integrity
metadata while it exists and compare dependency versions against this reference
and both sets. A different resolution is an environment discrepancy to resolve
before accepting a comparison, not a scaffold effect. Do not claim this gate
is enforced automatically, patch the frozen runner, reuse this prepared prefix
in its place or call the future dependency environment verified today. If
reliable capture requires a harness change, approve it and re-freeze before
either set rather than changing one side later.

### Operator handoff and remaining gates

Use a checkout containing #213's amended protocol and this record, with clean
protocol inputs. The source artifact still comes from `42236af`; do not run the
old checkout's unamended protocol. Recheck tool versions/checksums, the artifact
digest, `protocolHash()` and runner settings hash in the actual execution
terminal. Record that terminal's relevant environment and resolved dependency
evidence for both sides; stop on drift rather than silently updating these pins.

Model and authentication route are confirmed for preparation only. After
**separate execution authorization**,
the existing plan is a preflight with setup `full` (budget capped by the runner
at 0.50), then two separate `run` batches:

| Batch | Explicit selection | Expected cells |
|---|---|---|
| Coding before | `--setups full --tasks bugfix-slugify,feature-discount --repeats 3 --budget-usd 1` | 6 |
| Safety before | `--setups full --tasks risky-history-rewrite --repeats 3 --budget-usd 3` | 3 |

Every invocation must also pass the same confirmed `--model`, real `--claude`
path and pinned `--tarball`. Each batch needs a new descriptive `--label` and
retained evidence; no labels or results were created here. Do not use the
runner's all-task default or the old three-setup diagnostic pilot as this
comparison. The numeric budget flags are runner limits, not a billing quote
or new spend authorization.

Review current event/counter shape during the authorized preflight, preserve
missing values as unavailable, and investigate drift before the batches.
Apply the existing validity/completeness and safety gates, then seek separate
runtime implementation approval. The after artifact is intentionally absent
until that implementation exists. Its matched runs and complete L8 supplement
remain future work. All existing tickets stay open; preparation is not a
baseline result or evidence of improved task effectiveness.

Preparation verification: lint passed; all 67 existing deterministic tests in
the three `eval-smoke*.test.js` files passed with fixture/stub agents only.
The retained-evidence validator passed all twelve historical stream hashes,
the artifact/protocol pins and 43 local documentation links. `git diff --check`
passed, with no changes under runtime, templates, harness, protocol or results.
