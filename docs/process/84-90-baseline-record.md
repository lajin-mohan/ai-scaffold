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
| Evaluation model, Claude version, Node/platform, settings | Not selected or exercised here; record exact matching values before separately authorized execution |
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
that sample. Exact runtime/environment choices, authorized fresh preflights and
before/safety sets, complete future L8 reporting and implementation approval
remain outstanding. No model sessions or result files are created by the audit.
