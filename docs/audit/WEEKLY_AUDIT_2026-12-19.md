# Weekly Kujo Workflows Audit - 2026-12-19

Audit ID: `kujo-workflows-audit-2026-12-19`
Captured: `2026-12-19T11:01:57Z`

## Scope and disposition

The catalog was compared with sibling repositories changed since the
2026-12-12 audit, prioritizing Kujo, Kujo Skills, Dispatch, Eval, Watchdog,
AI SDK, SiteKit, MCP, and Kujo Agents. The `$kujo-workflow-auditor` skill is
not installed, so the review used repository instructions, workflow source,
sibling implementation and documentation evidence, contracts, and local
validators.

Kujo runtime work remains performance, qualification, and regression evidence;
it does not change the cataloged local command or evidence contracts. Kujo
Skills refreshed the Eval, Dispatch, Watchdog, SiteKit, and AI SDK guidance;
those changes preserve the existing workflow routes and boundaries. Dispatch,
Eval, Watchdog, and SiteKit releases/hardening preserve their existing CLI,
artifact, telemetry, and source-vendored distribution contracts. No new
workflow, input/output shape, acceptance criterion, or validated compatibility
relationship was demonstrated. The 44-workflow catalog remains current.

## Updated records

- Advanced the audit ID in `workflow-catalog.json`,
  `skill-compatibility-matrix.json`, and `tool-integration-matrix.json`.
- Refreshed the canonical `kujo-skills` evidence pin from `c9b8443` to
  `b29a1ba`; current Eval, Dispatch, Watchdog, SiteKit, and AI SDK guidance
  remains compatible with the cataloged routes.
- Refreshed tool evidence pins for Kujo (`4907dfb`), Dispatch (`a397e6d`),
  Eval (`80d22be`), and Watchdog (`53f9a8a`). AI SDK remains at `c2d0660`.
- Added this audit to the audit index. Preserved workflow implementations,
  fixtures, contracts, compatibility relationships, routing records, and
  deferred-opportunity boundaries.

## Compatibility disposition

Added: none. Changed: evidence pins only. Preserved: WebOps, AI SDK/Watchdog,
RAG, Publishing House, VideoOps, Workcell, Relay, Tribunal, and existing Kujo
skill relationships. Deferred: live providers, authenticated browser capture,
hosted runners, external RAG adapters, publication, separate-machine proof,
and Workcell execution when the host boundary is unavailable. Removed: none.

## Validation

Directly verified:

- `python3 scripts/validate_catalog.py --json` passed for 44 workflows.
- `python3 scripts/validate_contracts.py` passed for 19 schemas, 16 examples,
  and 314 required-field negatives.
- `python3 scripts/validate_docs.py`, `python3 scripts/validate_static.py`,
  JSON parsing, shell syntax, `git diff --check`, and the structural portion
  of `tests/clean-checkout.sh` passed.
- `python3 scripts/validate_skills.py` passed for 136 skills.
- Dispatch's offline release gate passed, Eval documentation/command parity
  passed with 10/10 fixture tests, and SiteKit 1.3.1's build generated and
  validated 186 contracts. Watchdog's repository verification was run against
  the current 2.0.0 checkout.

Partially verified or blocked:

- The host unit suite and clean-checkout unit phase ran 51 tests with 10
  WebOps failures and 13 skips because SiteProbe/ContentGraph prerequisites
  were unavailable; no WebOps success claim is made.
- Host-dependent workflow gates remain bounded by the missing
  `$KUJO_REPOS/kujo/target/release/kujo` prerequisite: Tribunal, Relay,
  Workcell, and skill-relationship proof stopped before their workflow proof.
  Workcell additionally requires Docker/Colima. No blocked gate is claimed as
  passed.
- Live providers, authenticated browser capture, hosted runners, publication,
  and separate-machine installation remain outside this audit's evidence.

## Next watch list

- Watch Kujo runtime CLI/check semantics, Eval 2.0.0 result semantics and exit
  codes, Dispatch effect/replay and control-limit behavior, Watchdog 2.0.0
  telemetry/export/auth contracts, and SiteKit 1.3.1 generated distribution
  compatibility.
- Re-run fixture, relationship, Tribunal, Relay, VideoOps, and Workcell gates
  with a built Kujo release binary and usable Docker/Colima runtime.
- Watch MCP Ability-host evidence, CMS/Presentations integrations, and Kujo
  Agents workstation opportunities for a concrete shared workflow contract
  before adding catalog entries or compatibility relationships.
