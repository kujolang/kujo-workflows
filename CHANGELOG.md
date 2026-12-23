# Changelog

All notable changes to Kujo Workflows are documented here.

The format follows Keep a Changelog and Semantic Versioning.

## [0.6.3] - 2026-12-23

- Verify compatibility with the official Kujo 1.11.0 release.
- Bind Loop Engineering verdicts to verified candidates, resolve the configured VideoOps Producer and scope temporary paths. The workflow kits remain a local technical preview.
## [0.6.2] - 2026-10-22

- Require patched Node.js versions for workflow tooling.
- Qualify the Publishing House Skills dependency and clean-install lock against
  the current 0.7.1 maintenance source; preserve strict revision validation.
- Clean temporary VideoOps release-gate outputs on success and failure.
- Preserve the existing technical-preview, provider, host and approval boundaries.

## [0.6.1] - 2026-10-19

### Fixed

- Refresh the locked Kujo runtime to 1.8.2 for ReaderSignal directory-durability
  APIs; retain fail-closed storage checks.

- Honor the explicit `KUJO_BIN` selection in Agency Runner and VideoOps fixture receipts; pin the Publishing
  House installation to the released Kujo Agents 1.5.0 contract checkout.

- Route production media execution to canonical `kujo-agents/videoops/tools`,
  with sibling discovery and explicit agent/tools root overrides. Remove the
  retired standalone runtime dependency from production instructions.

- Restore the locked Publishing House publication fixture, installer pins, and
  compatible runtime evidence references.

### Changed

- Refresh weekly workflow capability audits through October.

## [0.6.0] - 2026-09-06

### Added

- Explicit production media-generation/import bridge to the shared VideoOps runtime, versioned receipts and scoped provider authorization.
- Shared normalized media receipt integration and exact-candidate incomplete-review handoffs.
- Observed Docker security evidence and rootful/rootless workspace identity selection for the bounded Workcell gate.

- Add the Kujo-native `videoops-production` initializer for preserving an
  arbitrary mega prompt and emitting a harness-neutral VideoOps Producer
  invocation without injecting fixture content.

### Changed

- Keep fixture execution explicit; production media never substitutes fixture content or synthetic critique.

## [0.5.0] - 2026-09-04

### Added

- Five Kujo-native VideoOps workflow kits covering creative planning, asset
  resolution, explicit media generation, current HyperFrames editing, and
  independent quality review.
- A credential-free end-to-end fixture with PackWrite, Spec, Eval, Howl,
  RunLedger, real 1080p30 HyperFrames rendering, deterministic audio muxing,
  ffprobe checks, fail-closed asset gates, and a bounded FAIL/fix/PASS loop.
- Provider-neutral economical model routing, quality thresholds, workflow
  contracts, fixtures, and a cross-repository VideoOps validator.

### Changed

- Expanded the workflow catalog from 38 to 43 entries without changing the
  existing WebOps, Publishing House, or general workflow contracts.

## [0.4.0] - 2026-09-02

### Added

- The Publishing House Operator control layer with portable publication and
  voice profiles for RobertDeVore.com, kujolang.ai, docs.kujolang.ai, and
  agents.kujolang.ai; SourcePack intake; StoryDesk plan import; dependency-aware
  daily ticks; event commissioning; exact-version approval routing; local
  leases and checkpoints; exception notifications; scheduler templates; Eval
  gates; fixtures; tests; and operating documentation.
- A live phase-adapter boundary with checksum-bound receipt validation, bounded
  retries, explicit blocked-item resume, and readiness diagnostics.
- An executable Owned Agent Project lifecycle kit with pinned installation,
  doctor, inspection, fixture execution, Eval, and retained JSON evidence.
- Governance, adaptation, and format-production workflow kits complete the
  eleven-stage Publishing House lifecycle and cover the four previously
  unbound specialist roles.
- Canonical role, shared-contract, role-skill, and workflow-skill loading for
  every Agents SDK step, with checksum-bound execution receipts.
- Canonical Watchdog v2 workflow output proof and WebOps platform packaging and
  implementation guidance.

### Changed

- Expanded the workflow catalog from 34 to 38 entries and the locked
  Publishing House installation from eight to eleven kits.
- Refreshed all locked Publishing House tool, agent, and skill checkouts to the
  exact tested commits.
- Made host-dependent integration checks skip cleanly when their locked
  dependencies are unavailable.

## [0.3.0] - 2026-08-14

### Added

- Eight composable Publishing House workflow kits covering daily routing,
  commissioning, evidence, primary and asset production, editorial revision,
  checksum-bound human approval and publication, and post-publication learning.
- Versioned Publishing House transport contracts, exact tool compatibility
  records, role bindings, deterministic fixtures, and an all-eight integration
  proof with bounded revision, pause/resume, idempotency, and no-network gates.
- A locked local installer and Kujo-native doctor that verify the runtime and
  ten pinned dependencies before running the complete offline fixture.

### Changed

- Expanded the active workflow catalog from 26 to 34 workflows.
- Documented the Publishing House live-adapter and human-approval boundaries
  separately from the verified offline installation contract.

## [0.2.0] - 2026-08-11

- Add ten fixture-first, resumable WebOps workflow kits.
- Add generalized WebOps site-profile, finding, history, permission, capability, and run-evidence contracts.
- Add cross-repository validation for 28 agents, 83 skills, three website-intelligence tools, workflows, and public-site source content.
- Add synchronized WebOps tool schema/version contracts and first-release
  qualification evidence against the immutable zero-finding public-site baseline.
- Keep fixture workflows runnable in standalone clean checkouts through bounded,
  explicitly labeled embedded evidence when sibling tool repositories are absent.

## [0.1.0] - 2026-08-08

### Added

- Fifteen local workflow kits spanning agency, developer, AI application, knowledge, governance, handoff, and bounded-execution scenarios.
- Versioned Tribunal, Relay, and Workcell evidence contracts with deterministic examples.
- Catalog, compatibility, contract, and representative workflow validation.
- A canonical release-readiness Spec and generated Eval contract.
- Continuous validation for repository metadata, documentation links, contracts, tests, static syntax, clean checkouts, and generated-artifact leakage.
- Public contribution, support, security, and conduct guidance.

### Changed

- Reworked the README around portable setup, workflow discovery, repository verification, release scope, and support boundaries.
- Made public workflow instructions portable across local checkout paths.
- Replaced dated Markdown-cleanup inventories with a concise audit summary.
- Refreshed launch claims and verification guidance for the supported technical-preview scope.

### Fixed

- Removed references to deleted Loop Engineering documentation.
- Made the Agency Verified Fix Loop strict gate deterministic and independent of untracked local directories.

### Security

- Kept live credentials, hosted execution, public release operations, and production claims outside the technical-preview boundary.
