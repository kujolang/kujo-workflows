# Loop Engineering HOWTO

Run the Bash driver from the target repository with Git available. The [loop specification](loop.spec.yml) describes the portable workflow contract.

## Configure acceptance

Run `/path/to/loop-engineering/scripts/init-repo-loop.sh` and edit `.loop-engineering/loop.yml`. The template starts with an empty gate list. Set an objective and add checks that test whether it has been achieved.

```yaml
objective: "Verify that the package passes its offline acceptance suite."
eval_gates:
  - id: diff_check
    command: "git diff --check"
    required: true
    acceptance: false
  - id: offline_acceptance
    command: "make test-offline"
    required: true
```

```bash
/path/to/loop-engineering/scripts/run-workflow.sh --config .loop-engineering/loop.yml
```

The driver reads the block-list config shown above. Each gate has a unique ID, a single-line shell command, and optional `required` and `acceptance` booleans. Both default to true. The standard whitespace check always counts as hygiene. Use `acceptance: false` for checks that do not verify the objective. Optional `when_files_match` block-list globs match repository-relative paths, including new non-ignored files, staged changes, renames and deletions. Use an unconditional acceptance gate when verifying an existing revision. Place inexpensive checks first. Use `fail_fast: true` on required prerequisites to stop after failure. Known required external failures also short-circuit the remaining gates. Optional failures are recorded separately.

Commands and hooks run as the current operator. Use trusted configs and scripts. The adapter or host runtime owns permissions, isolation, and approval for side effects.

## Checklist mode

```bash
/path/to/loop-engineering/scripts/run-workflow.sh --checklist docs/checklist.md
```

The driver snapshots checkbox classifications before the action and refreshes them after verification. `checklist.tsv` records `local-fixable`, `already-done`, `external-blocked`, `policy-blocked`, `requires-human-approval`, `out-of-repo`, `needs-contract-first`, or `needs-release-pipeline`. A checked item records the checklist author's declaration. Gate receipts record acceptance. A verified run with unchecked items is `partial`.

## Repair and evaluation

Without an action hook the driver evaluates once. To run a bounded repair loop, supply a trusted command.

```bash
LOOP_ACT_CMD="./repair.sh" \
  /path/to/loop-engineering/scripts/run-workflow.sh --config .loop-engineering/loop.yml
```

The action receives `LOOP_ITERATION`, `LOOP_RUN_DIR`, `LOOP_PREVIOUS_GATE_RESULTS`, and `LOOP_PREVIOUS_EVAL_LOG`. The two previous-evidence values are empty for the first action. After a required check fails, an action may propose a different candidate. A previously evaluated fingerprint stops the run before another gate invocation. Required-pass count bounds stalled repairs alongside `max_iterations` and `max_consecutive_failures`. Each accepted candidate must pass the applicable required gates in its own iteration. Gates should leave product inputs unchanged and put generated outputs in ignored locations. The runner detects candidate changes across evaluation and records an unverified outcome.

## Evidence and automation

Read the invocation directory printed by the driver. By default it is `.loop-engineering/runs/<run-id>/`. Set `LOOP_ENGINEERING_DIR` to use another state directory. That directory is outside the product diff and path matching. Each run retains its own config snapshot, `SUMMARY.md`, `outcome.yml`, ledger, blockers, and numbered iteration receipts. Iterations include a candidate fingerprint, Git revision, product patch, and per-gate status, exit code, and duration. The run directory and receipts form the history. Existing tracked legacy receipts are preserved. Untracked state-root summary and outcome files are convenience copies of the latest completed run.

A completed invocation exits zero, including for a blocked, failed, or unverified verdict. Automation should read the invocation's `outcome.yml` and require `verdict: success` for success. `verification` and `delivery` explain the result independently. An interrupted invocation leaves its own incomplete receipt and preserves previous runs. The checkout lock prevents concurrent driver invocations. After an unclean process stop, check that the previous runner is gone before removing an abandoned lock directory and starting a new run.

## Commit and push policy

```yaml
commit:
  enabled: true
  push: false
  paths:
    - "src/feature.kujo"
    - "tests/feature_tests.kujo"
```

Automated commits require an existing Git revision, an unstaged index, a successful overall verdict, and an explicit list covering every changed product file. The driver stages only those verified file paths. It records the commit SHA and never amends it to add generated receipts. With `push: true`, the driver pushes the recorded SHA to the corresponding named branch on `origin`. A failed push produces a blocked verdict and preserves the verified local commit.

## Optional Strata hook

```yaml
memory:
  enabled: true
  provider: strata
  project: "Agent Notes"
  mode: consolidate
  retrieval_tests: true
```

The driver writes `evidence/strata-memory-request.md` after finalizing the run. It passes the request path to `LOOP_MEMORY_CMD` if configured and records hook status separately. The hook is responsible for durable writes and retrieval checks.
