# Weekly Kujo Workflows Audit - 2026-12-07

Audit ID: `kujo-workflows-audit-2026-12-07`
Captured: `2026-12-07T05:00:00Z`

## Scope and disposition

The catalog was compared with sibling repositories changed since the
2026-11-28 audit, prioritizing Kujo, Eval, Watchdog, Kujo Skills, Kujo Agents,
and recent source repositories including Citadel, Digidex, Email, and the
Factory repositories. The `$kujo-workflow-auditor` skill remains unavailable;
the review used repository instructions, workflow source, sibling
implementations, contracts, and local validators.

Recent changes are performance, hardening, release-evidence, pricing, or
repository-seeding work. They do not establish a changed workflow-facing
command, contract, input/output shape, acceptance criterion, or validated new
compatibility relationship. The 44-workflow catalog remains current.

## Updated records

- Advanced the audit ID in `workflow-catalog.json`,
  `skill-compatibility-matrix.json`, and `tool-integration-matrix.json`.
- Refreshed the canonical `kujo-skills` evidence pin from `2067b47` to
  `15f7f17`; its SiteKit/Workcell evaluation-map documentation remains
  compatible with existing routing.
- Refreshed tool evidence pins for Kujo (`bc0abce`), Eval (`aadd932`), and
  Watchdog (`9f3005d`). Workcell (`bc3f47a`) remains current.
- Preserved workflow implementations, fixtures, contract schemas,
  Publishing House locks, compatibility relationships, routing records, and
  deferred-opportunity boundaries.

## Compatibility disposition

Added: none. Changed: evidence pins only. Preserved: WebOps, AI SDK/Watchdog,
RAG, Publishing House, VideoOps, Workcell, Relay, Tribunal, and existing Kujo
skill relationships. Deferred: live providers, authenticated browser capture,
hosted runners, external RAG adapters, publication, separate-machine proof,
and Workcell execution when the host boundary is unavailable. Removed: none.

## Validation

Passed:

- `python3 scripts/validate_catalog.py --json` — 44 workflows.
- `python3 scripts/validate_contracts.py` — 19 schemas, 16 examples, 314
  required-field negatives.
- `python3 scripts/validate_docs.py`.
- `python3 scripts/validate_static.py`.
- `git diff --check`.

Partial or blocked:

- Full unit suite ran 31 tests with 10 WebOps failures and 13 skips. SiteProbe
  and ContentGraph fixture subprocesses could not run because the configured
  Kujo runtime/tool prerequisites are absent; no WebOps success claim is made.
- Tribunal, Relay, and skill-relationship gates stopped before proof because
  the sibling `kujo/target/release/kujo` binary is missing. No relationship or
  gate pass is claimed.
- Workcell stopped at the same missing Kujo binary prerequisite; Docker/Colima
  execution was not reached. No Workcell execution success is claimed.

## Next watch list

- Re-run fixture, relationship, Tribunal, Relay, and Workcell gates with a
  built Kujo release binary and a usable Docker/Colima runtime.
- Watch Kujo runtime command/contract changes, Eval result semantics, Watchdog
  pricing/provenance, and Kujo Skills evaluation routing for workflow-facing
  drift.
- Watch Citadel, Digidex, Email, Watchtower, Overwatch, and the Factory
  repositories for a concrete shared workflow contract before adding catalog
  entries or compatibility relationships.
