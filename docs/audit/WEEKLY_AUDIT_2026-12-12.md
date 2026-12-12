# Weekly Kujo Workflows Audit - 2026-12-12

Audit ID: `kujo-workflows-audit-2026-12-12`
Captured: `2026-12-12T14:41:34Z`

## Scope and disposition

The catalog was compared with sibling repositories changed since the
2026-12-07 audit, prioritizing Kujo, Eval, Watchdog, AI SDK, Kujo Skills,
Kujo Agents, Agents SDK, MCP, CMS, Presentations, and source/documentation
repositories. The `$kujo-workflow-auditor` skill remains unavailable; the
review used repository instructions, workflow source, sibling implementations,
contracts, and local validators.

The recent changes are native-search qualification, Eval admission/report and
telemetry hardening, Watchdog security and authentication hardening, AI SDK
provider expansion and transport policy, an Eval skill guidance correction,
MCP Ability-host evidence, and documentation-only agent/workstation records.
They do not establish a changed workflow-facing command, contract,
input/output shape, acceptance criterion, or validated new compatibility
relationship. The 44-workflow catalog remains current.

## Updated records

- Advanced the audit ID in `workflow-catalog.json`,
  `skill-compatibility-matrix.json`, and `tool-integration-matrix.json`.
- Refreshed the canonical `kujo-skills` evidence pin from `15f7f17` to
  `c9b8443`; the Eval skill guidance now documents prerequisite ordering,
  bounded captures, workspace-relative snapshots, and strict update behavior
  without changing any workflow invocation.
- Refreshed tool evidence pins for Kujo (`a6f46b9`), Eval (`2031c86`), AI SDK
  (`c2d0660`), and Watchdog (`aec1465`).
- Preserved workflow implementations, fixtures, contract schemas,
  Publishing House locks, compatibility relationships, routing records, and
  deferred-opportunity boundaries. Kujo Agents, Agents SDK, MCP, CMS,
  Presentations, and source/documentation changes did not provide a shared
  workflow contract requiring a catalog or matrix relationship.

## Compatibility disposition

Added: none. Changed: evidence pins only. Preserved: WebOps, AI SDK/Watchdog,
RAG, Publishing House, VideoOps, Workcell, Relay, Tribunal, and existing Kujo
skill relationships. Deferred: live providers, authenticated browser capture,
hosted runners, external RAG adapters, publication, separate-machine proof,
and Workcell execution when the host boundary is unavailable. Removed: none.

## Validation

Directly verified:

- `validate_catalog.py --json` passed for 44 workflows.
- `validate_contracts.py` passed for 19 schemas, 16 examples, and 314
  required-field negatives.
- Documentation, static, JSON, shell, whitespace, and tracked-file
  clean-checkout validation passed. The clean-checkout unit suite passed 51
  tests with 13 skips; its Codebase Cleanup runtime check was skipped because
  the release binary was absent.

Partially verified or blocked:

- The host unit suite ran 51 tests with 10 WebOps failures and 13 skips:
  SiteProbe/ContentGraph prerequisites were unavailable, and the dashboard
  request boundary timed out. No WebOps success claim is made.
- Tribunal, Relay, Workcell, VideoOps release, and skill-relationship gates
  stopped before proof because `$KUJO_REPOS/kujo/target/release/kujo` is
  absent. A debug binary exists but is not the required release prerequisite;
  Workcell would additionally require Docker/Colima.
- No live-provider, authenticated browser, hosted-runner, publication, or
  separate-machine acceptance claim is made.

## Next watch list

- Re-run fixture, relationship, Tribunal, Relay, and Workcell gates with a
  built Kujo release binary and usable Docker/Colima runtime.
- Watch Kujo native-search CLI/runtime changes, Eval result and telemetry
  semantics, AI SDK provider/transport contracts, Watchdog auth and telemetry
  boundaries, and Kujo Skills evaluation routing.
- Watch MCP Ability-host compatibility, CMS plugin integration, Presentations
  publishing evidence, and Kujo Agents workstation opportunities for a
  concrete shared workflow contract before adding catalog entries.
