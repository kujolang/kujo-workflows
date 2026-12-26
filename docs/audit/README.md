# Kujo Workflow Ecosystem Audit

The latest weekly audit is [`WEEKLY_AUDIT_2026-12-26.md`](WEEKLY_AUDIT_2026-12-26.md).

Audit ID: `kujo-workflows-audit-2026-12-07`
Captured: `2026-12-07T00:00:00-05:00` (UTC `2026-12-07T05:00:00Z`)

The 2026-12-07 audit reviewed sibling repositories changed since 2026-11-28,
including Kujo, Eval, Watchdog, Kujo Skills, Kujo Agents, and the newly seeded
Citadel source. No workflow-facing command, contract, input/output shape, or
validated compatibility relationship changed. Current evidence pins advanced
for Kujo, Eval, Watchdog, and Kujo Skills; the 44-workflow catalog and all
existing compatibility, routing, fixture, and deferred boundaries remain
current.

Audit ID: `kujo-workflows-audit-2026-11-28`
Captured: `2026-11-28T14:00:00-05:00` (UTC `2026-11-28T19:00:00Z`)

The machine-readable source of truth is [`workflow-catalog.json`](workflow-catalog.json). The validator resolves skill identities from the checked-out `kujo-skills` repository and tool identities from sibling repositories; it fails closed on missing skills, non-canonical paths, unknown tools, missing workflow entries, or missing documentation.

## Scope and disposition

- The 2026-11-28 audit reviewed sibling repositories changed since 2026-11-21, with priority on Kujo, Kujo Agents, SiteKit, Workcell, VideoOps Factory, Watchdog, Eval, Tribunal, MCP, Ability, SSG, Scout, Spec, and Intake. Recent hardening and performance commits did not change a workflow-facing command, contract, input/output shape, acceptance boundary, or supported relationship. The canonical catalog remains at 44 workflows.
- Tool evidence was refreshed to current clean sibling heads for the affected integrations. Kujo Agents and VideoOps Factory changes were reviewed as implementation evidence for the existing VideoOps boundary; no new workflow or publication relationship was promoted.
- The installed `$kujo-workflow-auditor` skill remains unavailable, so this audit used repository instructions, workflow source, sibling implementations, contracts, and validators.
- WebOps fixture tests are partially blocked because SiteProbe finds no configured `KUJO_BIN` in the test environment; no WebOps regression or compatibility claim is made from those failures. The representative Tribunal, Relay, and Workcell gates are also blocked before proof because the local Kujo release binary is absent; Workcell additionally requires the Docker runtime. No blocked gate is treated as a pass.

- The 2026-11-21 audit refreshed stale support evidence exposed by current Kujo, Kujo Agents, Kujo Skills, AI SDK, and Howl checkouts. AI SDK provider-registry, RAG adapter, and SiteKit 1.2 changes were reviewed without promoting new workflow relationships.
- Current `kujo-skills` release-readiness passed. AI Chat and Watchdog verification were run, but each retained sibling-local failures; those failures do not invalidate the fixture workflow contract and remain watch items. Kujo workspace tests were blocked by host disk exhaustion before compilation completed.
- The 2026-10-31 audit advanced the catalog and matrix evidence after sibling drift exposed stale Publishing House support pins. Kujo `1.9.0`, Dispatch, Agents SDK, Kujo Skills, and the affected tool repositories were re-pinned to clean current checkouts; no workflow implementation or compatibility boundary changed.
- Kujo Skills added repo-backed maintenance-agent and authenticated Hermes guidance. The existing AI SDK/Watchdog showcase remains the supported workflow relationship; Hermes is documented as an operational route, not a new catalog workflow.
- Workcell execution, live providers, authenticated browser capture, hosted runners, cloud rendering, external assets, and publication remain bounded or deferred as documented.

- 44 active workflow kits are inventoried from the catalog and repository README, including the Owned Agent Project proof, ten WebOps kits, the reusable Codebase Cleanup workflow, eleven Publishing House kits, the VideoOps production initializer, and five VideoOps stage kits.
- The catalog resolves every Publishing House kit to the dedicated `kujo-publishing-house-workflows` skill alongside Dispatch and Agents SDK guidance, and now links AssetWorks and ReaderSignal workflow skills where those tool-owned records are directly consumed.
- Weekly refresh checked repositories changed in the last 7-10 days, prioritizing `kujo`, `kujo-skills`, `kujo-agents`, `kujolang-mcp`, Dispatch, Workcell, AI Chat, Watchdog, Eval, Tribunal, MCP, PatchBrief, ShipCheck, Ability, SSG, Intake, Presentations, Lens, SiteKit, Scout, Kennel, Publishing House tool repositories, and related workflow kits.
- The 2026-10-10 audit advanced strict Publishing House `kujo-agents` and `kujo-skills` support pins to `be22fda` and `70e68ba` after fixture validation exposed stale checkout baselines. No workflow implementation, fixture, or catalog relationship changed; all existing fixture/live/host boundaries were preserved.
- The 2026-10-03 audit advanced strict Publishing House `kujo-skills` and AssetWorks support pins to `da0aa8c` and `4fea053` after fixture validation exposed stale checkout baselines. No workflow implementation, fixture, or catalog relationship changed; all existing fixture/live/host boundaries were preserved.
- Publishing House support-lock records were advanced for clean current support evidence after the unit suite exposed stale support evidence, including Kujo `v1.5.0`, Dispatch `a01a365`, `kujo-skills` `ab77f5c`, StoryDesk `18adafa`, Dossier `c3ab2e2`, GalleyPack `e4acb84`, BluePencil `9d38046`, VersionSeal `cf14a2d`, PressWire `14fb28b`, ReaderSignal `512963e`, and AssetWorks `63d892d`; the same-day compatibility follow-up pins the documentation-only `kujo-agents` audit commit `e74545c` and restores the all-eleven offline fixture with VersionSeal `0.3.0` approvals and consistent explicit PressWire receipt IDs.
- Owned Agent Project remains aligned with Kujo Agent Project commands, Kennel dependency installation, Agents SDK fixture execution, and Eval delegation.
- Publishing House AssetWorks and ReaderSignal skill relationships are represented in the catalog and compatibility matrix without promoting live media adapters, analytics, publication, or measurement support.
- VideoOps skill and tool relationships remain represented in the compatibility and tool matrices while live providers, external assets, authenticated capture, cloud rendering, and publication remain deferred.
- WebOps and general workflow skill routing records were preserved: recent AI SDK, Watchdog, Dispatch, Relay, Workcell, SSG/WebMCP, and Kujo Agents hardening or telemetry work does not create new supported workflow integrations without separate contracts.
- Tribunal, Relay, and Workcell were inspected at implementation, schema, documentation, and test surfaces. Dedicated contract-gated integrations now cover advisory decisions, local pause/resume handoffs, and bounded Workcell execution without making existing production workflows depend on them.
- “Workso” was not found as a repository, manifest, or canonical skill. The actual current execution sandbox is Workcell; the alias is recorded and rejected by the validator.
- The catalog is safe as a documentation/inventory contract after validation. Individual workflows remain production-capable with limitations unless their own fixture, provider, host, and approval prerequisites are satisfied. Workcell execution was blocked during the 2026-09-26 pass because the configured Docker socket was unavailable.
- Nine previously under-tested skill relationships still have deterministic positive and negative boundary fixtures; they remain under-tested pending provider, consumer, and fully authenticated browser evidence.
- The 2026-07-28 Markdown cleanup removed stale review docs, including `AGENCY_VERIFIED_FIX_LOOP_HOWTO.md` and `loop-engineering/WORKFLOW.md`; surviving workflow docs no longer link to those deleted files.

## Files

- [`workflow-catalog.json`](workflow-catalog.json) — machine-readable active workflow inventory and canonical skill/tool references.
- [`WEEKLY_AUDIT_2026-12-26.md`](WEEKLY_AUDIT_2026-12-26.md) — latest weekly drift review.
- [`WEEKLY_AUDIT_2026-12-19.md`](WEEKLY_AUDIT_2026-12-19.md) — previous weekly drift review.
- [`WEEKLY_AUDIT_2026-12-12.md`](WEEKLY_AUDIT_2026-12-12.md) — previous weekly drift review.
- [`WEEKLY_AUDIT_2026-12-07.md`](WEEKLY_AUDIT_2026-12-07.md) — previous weekly drift review.
- [`WEEKLY_AUDIT_2026_11_28.md`](WEEKLY_AUDIT_2026_11_28.md) — latest weekly drift review.
- [`WEEKLY_AUDIT_2026_11_21.md`](WEEKLY_AUDIT_2026_11_21.md) — previous weekly drift review.
- [`WEEKLY_AUDIT_2026_11_07.md`](WEEKLY_AUDIT_2026_11_07.md) — latest weekly drift review.
- [`skill-compatibility-matrix.json`](skill-compatibility-matrix.json) — workflow-to-skill status, action, and evidence.
- [`tool-integration-matrix.json`](tool-integration-matrix.json) — current/proposed tool use, gaps, risks, tests, and rollback.
- [`WEEKLY_AUDIT_2026_10_31.md`](WEEKLY_AUDIT_2026_10_31.md) — latest weekly drift review, affected repositories, compatibility disposition, validation, and next watch list.
- [`WEEKLY_AUDIT_2026_10_10.md`](WEEKLY_AUDIT_2026_10_10.md) — previous weekly drift review, affected repositories, compatibility disposition, validation, and next watch list.
- [`WEEKLY_AUDIT_2026_10_03.md`](WEEKLY_AUDIT_2026_10_03.md) — previous weekly drift review.
- [`WEEKLY_AUDIT_2026_09_26.md`](WEEKLY_AUDIT_2026_09_26.md) — previous weekly drift review.
- [`WEEKLY_AUDIT_2026_09_19.md`](WEEKLY_AUDIT_2026_09_19.md) — previous weekly drift review.
- [`WEEKLY_AUDIT_2026_09_12.md`](WEEKLY_AUDIT_2026_09_12.md) — previous weekly drift review.
- [`WEEKLY_AUDIT_2026_09_05.md`](WEEKLY_AUDIT_2026_09_05.md) — previous weekly drift review.
- [`WEEKLY_AUDIT_2026_08_29.md`](WEEKLY_AUDIT_2026_08_29.md) — previous weekly drift review.
- [`WEEKLY_AUDIT_2026_08_22.md`](WEEKLY_AUDIT_2026_08_22.md) — previous weekly drift review.
- [`WEEKLY_AUDIT_2026_08_15.md`](WEEKLY_AUDIT_2026_08_15.md) — previous weekly drift review.
- [`WEEKLY_AUDIT_2026_08_08.md`](WEEKLY_AUDIT_2026_08_08.md) — previous weekly drift review.
- [`WEEKLY_AUDIT_2026_08_01.md`](WEEKLY_AUDIT_2026_08_01.md) — earlier weekly drift review.
- [`markdown-cleanup-summary-2026-07-28.md`](markdown-cleanup-summary-2026-07-28.md) — durable policy and outcome from the July Markdown cleanup; exact bulk inventories remain available in Git history.

Validate from the repository root:

```bash
python3 scripts/validate_catalog.py --json
python3 scripts/validate_docs.py
python3 -m unittest discover -s tests -p 'test_*.py'
```
