# Weekly Kujo Workflows Audit - 2026-12-26

Audit ID: `kujo-workflows-audit-2026-12-26`
Captured: `2026-12-26T11:07:26Z`

## Scope and disposition

The catalog was compared with sibling repositories changed since the
2026-12-19 audit, prioritizing Kujo, Kujo Skills, Watchdog, Dispatch, Eval,
SiteKit, and the Publishing House dependencies. The `$kujo-workflow-auditor`
skill is unavailable, so the review used repository instructions, workflow
source, sibling implementation and documentation evidence, contracts, and
local validators.

Kujo Skills added and revised standalone Kujo-native, video, and branding
skills and now validates 139 skills. The native-search guidance and newly
added Kujo Duel, Grid Rush, and Speed Race skills do not appear in any
workflow manifest, command, fixture, or accepted output contract in this
repository. Watchdog's current pricing/provenance refresh and Kujo main's
current Tiny Builds evidence move do not change the existing workflow-facing
contracts. No new workflow, input/output shape, acceptance criterion, or
validated compatibility relationship was demonstrated. The 44-workflow
catalog remains current.

## Updated records

- Advanced the audit ID in `workflow-catalog.json`,
  `skill-compatibility-matrix.json`, and `tool-integration-matrix.json`.
- Advanced the canonical Kujo Skills evidence pin from `b29a1ba` to `3e390e6`
  after the sibling validator passed with 139 skills.
- Refreshed tool evidence to clean sibling heads for Kujo (`d48717b`) and
  Watchdog (`bbc822a`). The local Kujo checkout is on a dirty, divergent
  `codex/native-search` branch, so its uncommitted work was not used as
  catalog evidence.
- Added this audit to the audit index. Preserved workflow implementations,
  fixtures, contracts, compatibility relationships, routing records, and
  deferred-opportunity boundaries.

Publishing House lock and compatibility records were not advanced: the
current lock is a previously verified support baseline, while the required
runtime binary and full all-eleven proof were unavailable in this checkout.
No unverified support relationship was promoted.

## Compatibility disposition

Added: none. Changed: evidence pins and audit metadata only. Preserved:
WebOps, AI SDK/Watchdog, RAG, Publishing House, VideoOps, Workcell, Relay,
Tribunal, and existing Kujo Skills relationships. Deferred: native-search and
new Kujo media skills as unconsumed sibling capabilities, live providers,
authenticated browser capture, hosted runners, external RAG adapters,
publication, separate-machine proof, and Workcell execution when host
prerequisites are unavailable. Removed: none.

## Validation

Directly verified:

- `python3 scripts/validate_catalog.py --json` passed for 44 workflows.
- `python3 scripts/validate_contracts.py` passed for 19 schemas, 16 examples,
  and 314 required-field negatives.
- `python3 scripts/validate_docs.py`, `python3 scripts/validate_static.py`,
  JSON parsing, Bash syntax checks, and `git diff --check` passed.
- `python3 ../kujo-skills/scripts/validate_skills.py` passed for 139 skills.

Partially verified or blocked:

- The host unit suite ran 51 tests with 10 WebOps failures and 13 skips.
  SiteProbe and ContentGraph failed because the local test environment lacks
  the configured `KUJO_BIN`/related prerequisites; no WebOps success claim is
  made.
- Tribunal, Relay, and Workcell gates exited before workflow proof because
  `$KUJO_REPOS/kujo/target/release/kujo` is not executable. Workcell also
  requires Docker/Colima. No blocked gate is claimed as passed.
- Publishing House full fixture, live providers, authenticated browser
  capture, hosted runners, publication, and separate-machine installation
  remain outside this audit's evidence.

## Next watch list

- Watch Kujo native-search contract stabilization and clean mainline runtime
  availability before considering any search workflow or skill relationship.
- Watch Kujo Skills' new media/branding skills for a repository-backed
  workflow consumer and explicit artifact contract; keep them unpromoted until
  then.
- Re-run fixture, relationship, Tribunal, Relay, VideoOps, Publishing House,
  and Workcell gates with a built Kujo release binary and usable Docker/Colima
  runtime.
- Continue monitoring Watchdog pricing/provenance, Dispatch replay/control
  semantics, Eval result semantics, and SiteKit generated distribution
  compatibility.
