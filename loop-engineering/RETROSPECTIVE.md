# Loop Engineering field review

Baseline examined on December 7, 2026 at Kujo Workflows `402cb6b`. The Bash driver at that revision matches the driver introduced in `80d2215`. This review covers the repository-local driver. Host integrations and the portable [loop specification](loop.spec.yml) can impose additional controls.

The [operator guide](HOWTO.md) documents the current runner and migration from the audited baseline. Use the observations below as regression criteria.

## What held up in practice

Repository-specific gates gave maintainers a repeatable verification step. Focused acceptance tests, clean-install checks, browser flows, and release checks supplied stronger evidence when they ran against an identifiable revision. A loop could close its local objective and still retain a separately named publication or infrastructure blocker. The strongest runs paired the receipt with Git and independent evidence such as CI, acceptance tests, or a benchmark.

Many retained runs used the driver to verify work implemented by an agent outside the Bash action hook. Treat the driver as a gate runner in that mode. A successful gate run is evidence about the checks that executed. Attribute implementation, release, or performance gains only when the corresponding evidence is available.

## Where the driver added rework

| Observation | Impact | Acceptance criterion |
| --- | --- | --- |
| Reusing a state directory restarts iteration numbering at 001. The ledger appends rows while the old files are overwritten. | Later evidence can replace the failure that motivated a correction. This was observed in project ledgers and reproduced with two invocations. | Each invocation and iteration gets a stable ID and immutable evidence path. A second invocation leaves all prior receipts readable. |
| Empty gate lists and entirely skipped gates can yield `success`. Change detection also omits untracked files. | The summary can claim success with zero acceptance checks. A new source file can bypass its applicable gate. Both paths reproduced in disposable repositories. | A real objective has a required acceptance check bound to the candidate. Empty or insufficient coverage yields an explicit unverified outcome. Newly added paths participate in matching. |
| Generated receipts can enter the product diff when tracked. | Some projects had to repair their diff gates or repeat checks that had already passed. | Evidence paths are isolated from product diffs and staging, even when a legacy checkout tracks the state directory. Retain Git status for pre-existing changes separately. |
| The default retry can run three byte-identical failing checks with no action hook. Progress increments only after required gates pass. | Identical deterministic failures spend time without producing a new candidate. A task with partial improvement has no way to report that progress. | A verification-only run performs one attempt by default. A repair retry needs a relevant input or candidate change, measurable checkpoint improvement, or an explicitly retryable transient failure with a separate bound. |
| The checklist report uses classification from before the action. An optional gate with an external error can also produce a blocked run. | An item fixed in the action can still appear open, and optional infrastructure can prevent an otherwise valid local result. Both reproduced in disposable repositories. | Refresh item state after evaluation and distinguish verified completion from a checked box. Preserve optional failures and their evidence without treating them as required blockers. |
| Publication runs after the summary is written. The commit path stages broadly and can run after an unsuccessful gate verdict. | Local verification and successful delivery can diverge. Unrelated work may be included in a commit. | Require verified scope before staging, stage explicit task paths, report revision and push outcome independently, and write the final receipt after the outcome is known. |

Known required external failures stopped immediately in a control fixture and retained a named blocker. Preserve this behavior while distinguishing external blockers from product failures and optional capability gaps. The current CLI uses an exit status of zero for a clean stop, including a blocked run. The current machine-readable outcome and compatibility exit behavior are described in the [HOWTO](HOWTO.md).

## Hardening order

1. **Make results trustworthy.** Define the outcome states and acceptance coverage, assign run IDs, and isolate evidence and Git changes. Establish fixture coverage for fresh runs, reruns, interruption, skipped gates, failed gates, and publication failure before changing default behavior.
2. **Remove avoidable work.** Preflight prerequisites once. Run cheap, diagnostic checks early. Revalidate only checks affected by a relevant candidate change during repair and run the full required acceptance set on the final candidate. Capture first failure, per-gate duration, retry reason, and reused evidence.
3. **Measure candidate improvement.** Provide phase-level checkpoints and a deterministic score or explicit item completion. Retain the last verified candidate, repair the failing component, and stop at the budget if the best score does not improve. Keep held-out criteria independent from repair feedback.
4. **Keep integrations aligned.** Specify which controls the local runner enforces and which a caller owns. Add conformance tests for success, partial results, blocked prerequisites, retries, and handoff receipts before extending to another host.

For the follow-up benchmark, compare verification-only, the current default loop, and a revised loop on the same pinned tasks. Include a clean pass, a deterministic failure, an approved transient recovery, a real flaw caught by a focused gate, and a multi-phase workload. Record first-pass acceptance, final held-out acceptance, duplicate failure attempts, evidence coverage, and elapsed time per accepted result. Count model calls and tokens only for runs with a measured action hook. Use paired runs with matched revisions and environments. Study cold and warm runs separately and publish medians and p95 only with sufficient samples. The minimum pass criteria are complete traceability, zero false successes in negative controls, and zero unchanged deterministic retries unless an explicit transient policy applies.
