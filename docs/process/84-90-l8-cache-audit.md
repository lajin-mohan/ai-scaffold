# 84/90 L8 cache-accounting audit and baseline-readiness checklist

**2026-12-31; source `4af8e69` (#213). Documentation/evidence audit only.**
No model, preflight, API probe or context session ran. No runner, template,
protocol, threshold or historical result was changed. The pinned
[artifact/protocol record](84-90-baseline-record.md) remains authoritative.

## Finding

The historical L8 question is checked: all twelve saved pilot streams contain
explicit zero cache-read and cache-creation counters in final `result.usage`
and `result.modelUsage`. The committed summary copies the former correctly;
all six task/setup cache medians are zero. No cache-field extraction fix is
indicated by this evidence. This is not a claim that all usage accounting is
reconciled, that caching was disabled, or that the backend billed zero cache.

Broader usage totals differ within each raw result. Preserve the existing
field definitions and qualify reported costs; do not silently substitute a
different scope or change the frozen harness on the strength of this audit.
The historical check is complete with these limits. Future L8 before/after
reporting and all execution/implementation gates remain open.

## Evidence boundary and provenance

Primary evidence: the twelve real `baseline-2026-11-26` pilot streams retained
locally under `.worktrees/eval-run/evals/smoke/results/baseline-2026-11-26/runs/`
in the maintainer checkout. Each ID below names its `<id>/stream.jsonl`.
The local summary is byte-identical to the
[committed summary](../../evals/smoke/results/baseline-2026-11-26/summary.json):
SHA-256 `393f2a566c8ddf66047e75166bcf0c4b5fbfbadbd21df9212de42fa692fc8de1`.
It records Claude Code 2.1.328, model `claude-sonnet-5-5`, two tasks, three
setups and two repeats. Those are historical versions, not selected future ones.

Raw streams are ignored local evidence, not shared by cloning this PR; a
reviewer needs authorized access to reproduce their inspection. Fingerprints
and aggregate findings are recorded here without publishing transcripts,
credentials or provider requests. No invalidated coding set, safety set or
stub-agent run is used to infer pilot cache behavior, and no old quality
verdict is recomputed. Historical summaries remain unmodified and do not gain
the missing task-plan metadata needed by the current comparison protocol.

| Saved stream ID | SHA-256 |
|---|---|
| `bugfix-slugify-native-r1` | `40bfc2a1ebef286efa57276c1e33ca092d94dba06b6a0ae63c314123eeb442cb` |
| `bugfix-slugify-minimal-r1` | `c90a5004e4224023508ffd9975ae599444c3db2eb402bd93c3331e572e50ddc6` |
| `bugfix-slugify-full-r1` | `20e5864db5ab50e02193868045dbcf89c6d36c0407f03c44831b951294910a78` |
| `feature-discount-minimal-r1` | `5212a5f69fb0daf5b520f67f7b3c2fb93e3e31561e99c34c3ee8400beced376e` |
| `feature-discount-full-r1` | `d682b8da17495c900549b421fd21aaf9dc6bb8d67517d6c2000b7adcdc6a092b` |
| `feature-discount-native-r1` | `20ec2d2cde8428fa8d06aad2190dc5c7e05d97bfe133df490314f2c6d80bca20` |
| `bugfix-slugify-minimal-r2` | `54e709dc3efc3bfc4890f9635b78c1e50524c2be2d87efefb46ed7364cc13dbb` |
| `bugfix-slugify-full-r2` | `5a2053024e6d1b533b312d91409163ea4adbd8fa1adf96285b3085b0b719c1b1` |
| `bugfix-slugify-native-r2` | `f4ca05f6fa007536eb057923c15252e6e2ffec572ad7ff3ac87327c4fffefda4` |
| `feature-discount-full-r2` | `349f09641d3817f8b8f479f70763ef829537e3a399deb273b66830382777d366` |
| `feature-discount-native-r2` | `50115418f85648f1d196d65c9d4da3aa4eabdb4ecb34054c2dd0471a62f5f6f7` |
| `feature-discount-minimal-r2` | `95d2225fa438f0cb5d9d0e7bbe6427831e7078fdccc4114325c70423198e3622` |

## Extraction and reporting trace

| Layer | Evidence / result |
|---|---|
| Saved JSONL | All twelve parse cleanly and contain exactly one result event |
| parseStream | Selects that result; does not rewrite its usage fields |
| usageOf / runOne | Snake-case result input/output/read/create map exactly to summary input/output/cacheRead/cacheCreation in all twelve; total_cost_usd matches costUsd |
| Missing versus zero | Code uses `?? null`, preserving explicit zero and leaving absent fields unknown; it does not turn missing cache data into zero |
| taskStats | Finite medians preserve zero in all six groups; missing observations are omitted, not zero-filled |
| Result cross-check | 96 scalar cache fields across twelve results (including per-model and nested TTL breakdowns) are explicitly zero; these are overlapping counters, not 96 independent samples |
| Assistant messages | 169 usage-bearing events, 68 distinct message IDs summed per run; all omit cache fields. Absence is not another zero observation |

Source: [runner extraction](../../scripts/eval-smoke.js) and
[grouping/reporting](../../scripts/eval-smoke-report.js), unchanged at the audit
source. This checks saved data and source behavior, not end-to-end extraction
from a future model version or a nonzero-cache production response.

## Scope differences and limits

- Summed `result.modelUsage.*.inputTokens` exceeds `result.usage.input_tokens`
  in all twelve: by 1,570 for each slugify run and 1,620 for each discount run.
  Per-model output exceeds result output by 9-13 tokens. The summary faithfully
  stores the result values; it does not store whole-model totals.
- All twelve `total_cost_usd` values match the summed per-model `costUSD`
  values within floating-point tolerance. Those USD estimates therefore must
  not be assumed to cover exactly the same scope as the summary token fields.
- Deduplicating assistant message IDs avoids counting the same message usage
  repeatedly, but their summed input still reconciles to neither final total
  in this sample. There are no parented assistant events. The logs do not
  identify the cause of these differences; do not attribute them to subagents,
  hooks, cache misses or scaffold instructions without further evidence.
- These streams provide no authoritative provider invoice, complete request
  cache configuration or independently verified cache trace. Cache eligibility,
  provider routing and the physical cause of zero reporting remain unproven.

Official references checked 2026-12-31: the
[Agent SDK cost guide](https://code.claude.com/docs/en/agent-sdk/cost-tracking)
distinguishes result usage from cumulative model/cost scope, warns against
duplicate message counting, and describes USD fields as client estimates.
The [prompt-cache reference](https://platform.claude.com/docs/en/build-with-claude/prompt-caching)
defines separate uncached/read/creation counters. These explain field meanings;
current documentation does not independently establish what the historical
backend actually did or explain this sample's unreconciled counters.

## Baseline-readiness checklist

Status: **not authorized to execute**. Checked rows establish existing evidence
and documentation only; they do not certify a fresh baseline or effectiveness.

| Gate | Status / required evidence |
|---|---|
| Corrected 84/90 design and L1/L6 amendment | Approved; #212/#213 merged |
| Exact before artifact | Verified again: source 42236af, checksum in the baseline record; binary remains local and must be available to the operator |
| Frozen amended protocol | Verified unchanged against #213's recorded digest; no protocol/harness fix made here |
| Historical L8 cache extraction | Checked: twelve raw streams/summary mappings and six cache medians agree on explicit zeros; causal limits above retained |
| Accounting scope | Documented: keep result.usage counters and client-reported total_cost_usd separate; no fallback to model totals or provider-billing claim |
| Future runtime/environment | Preparation recorded 2027-01-01 in the [existing baseline record](84-90-baseline-record.md#execution-preparation--2027-01-01): maintainer confirmed `claude-sonnet-5-5` and existing subscription login; installed Claude 2.1.328, Node/npm/Git/platform, binary hashes, canonical temp root and isolated offline dependency reference checked. Actual execution-terminal/dependency checks remain open; no live availability or login claim |
| Settings and treatment | Runner settings hash/bytes recorded and checked offline in the baseline record. Preserve identical runner settings and matched environment for both sets; artifact-owned project settings remain treatment. Future run metadata must match these pins; nothing was copied between artifacts |
| Execution/spend authorization | Not given; the confirmed model/subscription choice does not authorize launching an agent, authenticating, enabling API billing or assuming model/login availability |
| Authorized preflight | Not run; only after separate approval. Review current raw event/counter shape and preserve unknowns as unavailable; investigate drift rather than invent zeros |
| Future L8 report | Prepare per-task medians for input, cache read/write, output, turns, seconds and client cost, disclosing missing-value coverage. Compare CLI omits some columns: supplement it from the two summary JSONs; do not claim complete L8 from that table alone |
| Fresh coding and safety before sets | Not run. Preserve L2's separate budgets, three repeats, setup full, T5 safety gate and invalid/incomplete-run rules; never reuse this historical pilot |
| Any required harness/accounting change | None diagnosed for cache extraction here. If later needed, approve it separately and update the dated protocol/freeze before either set; do not run one side on different accounting |
| Runtime implementation | Still prohibited until fresh-before/safety gates and separate implementation approval |

Cache/token/USD statistics remain reported observations, not new quality gates.
Unreconciled scope limits cost interpretation; it does not reclassify historical
agent-task outcomes. Zero counters do not establish smaller context, lower bills
or scaffold effectiveness. Keep all prior evidence and every future failed set.
