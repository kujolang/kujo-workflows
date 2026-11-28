# Weekly Kujo Workflows Audit - 2026-11-28

Audit ID: `kujo-workflows-audit-2026-11-28`
Captured: `2026-11-28T19:00:00Z`

## Scope and disposition

The catalog was compared with sibling repositories changed since the 2026-11-21
audit. The installed `$kujo-workflow-auditor` skill was not available, so the
repository instructions, workflow source, sibling implementations, contracts,
and local validators were used.

Recent changes in Kujo, Kujo Agents, SiteKit, Workcell, VideoOps Factory,
Watchdog, Eval, Tribunal, MCP, Ability, SSG, Scout, Spec, and Intake were
reviewed. They are hardening, performance, release-evidence, or presentation
changes. None establishes a changed workflow-facing command, contract,
input/output shape, acceptance criterion, or validated new compatibility
relationship. The 44-workflow catalog remains current.

## Updated records

- Advanced the audit ID in `workflow-catalog.json`,
  `skill-compatibility-matrix.json`, and `tool-integration-matrix.json`.
- Refreshed tool evidence to current clean sibling heads for Tribunal,
  Watchdog, Workcell, CaseFile, RunLedger, Scout, Fence, Concord, Kennel,
  PatchBrief, ShipCheck, Eval, Kujo, and PackWrite. Existing AI SDK, AI Chat,
  Dispatch, Howl, and Kujo HyperFrames evidence remains current.
- Preserved the Publishing House install lock and compatibility matrix: recent
  Kujo Agents VideoOps changes do not prove a new Publishing House contract.
- Preserved all workflow implementations, fixtures, contract schemas, routing
  records, deferred-opportunity records, and compatibility statuses.

## Compatibility disposition

Added: none. Changed: tool evidence pins only. Preserved: WebOps, AI
SDK/Watchdog, RAG, Publishing House, VideoOps, Workcell, Relay, Tribunal, and
the existing Kujo skill relationships. Deferred: live providers, authenticated
browser capture, hosted runners, external RAG adapters, publication, separate
machine proof, and Workcell execution where the host boundary is unavailable.
Removed: none.

## Validation

Passed:

- `python3 scripts/validate_catalog.py --json` — 44 workflows.
- `python3 scripts/validate_contracts.py` — 19 schemas, 16 examples, 314
  required-field negatives.
- `python3 scripts/validate_docs.py`.
- `python3 scripts/validate_static.py`.
- JSON parsing and `git diff --check`.

Partial or blocked:

- The full unit suite ran 28 tests with 10 WebOps failures and 13 skips. The
  failures are bounded to fixture workflows whose SiteProbe subprocess reports
  `Kujo runtime not found. Set KUJO_BIN.`; no WebOps success claim is made.
- Tribunal, Relay, and Workcell gates exited before proof because the expected
  sibling Kujo release binary at `../kujo/target/release/kujo` is not present.
  Workcell would additionally require a usable Docker/Colima runtime. No gate
  success or isolation claim is made.
- `tests/skill_relationship_contracts.sh` was blocked by the same missing Kujo
  release binary. No relationship contract pass is claimed.

## Next watch list

- Re-run the complete fixture and relationship suites with a built Kujo binary
  exported as `KUJO_BIN`.
- Re-run Tribunal, Relay, and Workcell after the Kujo binary and Docker/Colima
  prerequisites are available; retain explicit blocked receipts when they are
  not.
- Watch Kujo Agents VideoOps recovery/replay changes and VideoOps Factory
  viewer/proposal changes for a real shared contract before changing catalog
  relationships.
- Continue watching SiteKit widget work, Watchdog pricing/provenance, and the
  recent Eval/SSG/Spec hardening for workflow-facing API or fixture drift.
