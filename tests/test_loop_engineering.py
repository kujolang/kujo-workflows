import csv
import os
from pathlib import Path
import subprocess
import tempfile
import unittest


ROOT = Path(__file__).resolve().parents[1]
RUNNER = ROOT / "loop-engineering/scripts/run-workflow.sh"
INITIALIZER = RUNNER.with_name("init-repo-loop.sh")
ACCEPTANCE = 'eval_gates:\n  - id: acceptance\n    command: "true"\n'
COMMIT = 'commit:\n  enabled: true\n  paths:\n    - product.txt\n'


class LoopEngineeringTests(unittest.TestCase):
    def setUp(self):
        directory = tempfile.TemporaryDirectory(prefix="loop-engineering-test-")
        self.addCleanup(directory.cleanup)
        self.repo = Path(directory.name) / "target"
        self.repo.mkdir()
        self.git("init", "-q", "-b", "main")
        self.git("config", "user.name", "Loop Fixture")
        self.git("config", "user.email", "fixture@example.invalid")
        self.git("config", "commit.gpgsign", "false")
        self.git("commit", "--allow-empty", "-qm", "base")
        self.base = self.git("rev-parse", "HEAD")
        self.state = self.repo / ".loop-engineering"
        self.state.mkdir()

    def git(self, *args):
        return subprocess.run(
            ["git", *args], cwd=self.repo, capture_output=True, text=True, check=True
        ).stdout.strip()

    def execute(self, config, action=None, *, mode="--config", checklist=None, **extra_env):
        (self.state / "loop.yml").write_text('objective: "fixture"\n' + config)
        env = {**os.environ, **extra_env}
        env.pop("LOOP_ENGINEERING_DIR", None)
        env.pop("LOOP_ACT_CMD", None)
        if action is not None:
            env["LOOP_ACT_CMD"] = action
        arg = checklist if checklist is not None else self.state / "loop.yml"
        return subprocess.run(
            ["bash", RUNNER, mode, arg], cwd=self.repo, env=env,
            capture_output=True, text=True, timeout=25,
        )

    def run_fixture(self, config=ACCEPTANCE, action=None, **kwargs):
        result = self.execute(config, action, **kwargs)
        self.assertEqual(result.returncode, 0, result.stderr)
        run_dir = Path(result.stdout.splitlines()[0].removeprefix("Workflow complete: "))
        self.assertTrue(run_dir.is_dir(), result.stdout)
        self.assertEqual(run_dir.parent, self.state.resolve() / "runs")
        return run_dir

    def outcome(self, run_dir):
        return dict(line.split(": ", 1) for line in (run_dir / "outcome.yml").read_text().splitlines())

    def gate_rows(self, run_dir, iteration="001"):
        with (run_dir / "iterations" / iteration / "gates.tsv").open() as rows:
            return list(csv.DictReader(rows, delimiter="\t"))

    def test_unverified_without_required_acceptance(self):
        for config in (
            "eval_gates: []\n",
            'eval_gates:\n  - id: diff_check\n    command: "git diff --check"\n',
            ACCEPTANCE + "    required: false\n",
            ACCEPTANCE + '    when_files_match:\n      - "src/**"\n',
        ):
            with self.subTest(config=config):
                receipt = self.outcome(self.run_fixture(config))
                self.assertEqual(receipt["verdict"], "unverified")
                self.assertEqual(receipt["verification"], "unverified")

    def test_added_path_with_spaces_selects_gate(self):
        config = "max_iterations: 1\n" + ACCEPTANCE.replace('command: "true"', 'command: "exit 9"')
        config += '    when_files_match:\n      - "src/**"\n'
        run_dir = self.run_fixture(config, "mkdir src && touch 'src/new file.txt'")
        self.assertEqual(self.outcome(run_dir)["verification"], "failed")
        self.assertEqual(self.gate_rows(run_dir)[0]["exit_code"], "9")

    def test_each_invocation_preserves_predecessor(self):
        config = ACCEPTANCE.replace('command: "true"', 'command: "cat product.txt"')
        first = self.run_fixture(config, "echo first > product.txt")
        second = self.run_fixture(config, "echo second > product.txt")
        self.assertNotEqual(first, second)
        self.assertIn("first", (first / "iterations/001/eval.log").read_text())
        self.assertIn("second", (second / "iterations/001/eval.log").read_text())
        self.assertEqual((self.state / "outcome.yml").read_text(), (second / "outcome.yml").read_text())

    def test_legacy_tracked_evidence_is_outside_product_diff(self):
        legacy = self.state / "SUMMARY.md"
        legacy.write_text("legacy\n")
        self.git("add", ".loop-engineering/SUMMARY.md")
        self.git("commit", "-qm", "track legacy evidence")
        legacy.write_text("legacy with whitespace  \n")
        config = ACCEPTANCE + '  - id: diff_check\n    command: "git diff --check"\n'
        run_dir = self.run_fixture(config)
        self.assertEqual(self.outcome(run_dir)["verdict"], "success")
        self.assertEqual(legacy.read_text(), "legacy with whitespace  \n")
        self.assertEqual((run_dir / "iterations/001/diff.patch").read_text(), "")

    def test_builtin_diff_gate_checks_new_files_for_whitespace(self):
        config = ACCEPTANCE + '  - id: diff_check\n    command: "git diff --check"\n'
        run_dir = self.run_fixture("max_iterations: 1\n" + config, "echo 'bad  ' > product.txt")
        self.assertEqual(self.gate_rows(run_dir)[1]["status"], "failed")
        self.assertIn("trailing whitespace", (run_dir / "iterations/001/gate-diff_check.log").read_text())

    def test_retry_requires_a_new_candidate(self):
        config = ACCEPTANCE.replace('command: "true"', 'command: "exit 9"')
        run_dir = self.run_fixture(config)
        self.assertEqual(len(list((run_dir / "iterations").iterdir())), 1)
        run_dir = self.run_fixture(config, "echo same > product.txt")
        self.assertEqual(len(list((run_dir / "iterations").iterdir())), 2)
        self.assertEqual(self.gate_rows(run_dir, "002"), [])
        self.assertIn("previously evaluated", self.outcome(run_dir)["stop_reason"])

    def test_repair_gets_feedback_and_final_candidate_is_rechecked(self):
        config = ACCEPTANCE.replace('command: "true"', 'command: "grep -qx fixed product.txt"')
        action = (
            'if [ "$LOOP_ITERATION" = 1 ]; then echo broken; '
            'else test -s "$LOOP_PREVIOUS_GATE_RESULTS" && echo fixed; fi > product.txt'
        )
        run_dir = self.run_fixture(config, action)
        self.assertEqual(self.outcome(run_dir)["verdict"], "success")
        self.assertEqual(self.gate_rows(run_dir)[0]["status"], "failed")
        self.assertEqual(self.gate_rows(run_dir, "002")[0]["status"], "pass")

    def test_gate_cannot_mutate_the_verified_candidate(self):
        config = ACCEPTANCE.replace('command: "true"', 'command: "touch product.txt"')
        run_dir = self.run_fixture(config)
        self.assertEqual(self.outcome(run_dir)["verification"], "unverified")

    def test_optional_external_failure_and_required_blocker(self):
        config = (
            'eval_gates:\n  - id: external\n    command: "echo 403 forbidden; exit 9"\n'
            "    required: false\n" + ACCEPTANCE.split("\n", 1)[1]
        )
        run_dir = self.run_fixture(config)
        self.assertEqual(self.outcome(run_dir)["verdict"], "success")
        self.assertEqual(self.gate_rows(run_dir)[0]["status"], "optional-blocked")
        blocked = self.run_fixture(config.replace("required: false", "required: true"))
        self.assertEqual(self.outcome(blocked)["verdict"], "blocked")
        self.assertEqual(self.gate_rows(blocked)[1]["status"], "not-run")
        self.assertIn('evidence: "iterations/001/gate-external.log"', (blocked / "blockers.md").read_text())

    def test_checklist_uses_post_action_state(self):
        checklist = self.repo / "tasks.md"
        checklist.write_text("- [ ] Confirm behavior\n")
        run_dir = self.run_fixture(
            ACCEPTANCE, "printf '%s\\n' '- [x] Confirm behavior' > tasks.md",
            mode="--checklist", checklist=checklist,
        )
        self.assertEqual(self.outcome(run_dir)["verdict"], "success")
        self.assertIn("[marked done]", (run_dir / "SUMMARY.md").read_text())
        self.assertIn("local-fixable", (run_dir / "iterations/001/checklist-before.tsv").read_text())

    def test_commit_requires_success_and_exact_file_scope(self):
        config = ACCEPTANCE + COMMIT
        failure = self.run_fixture(config.replace('command: "true"', 'command: "exit 9"'), "touch product.txt")
        self.assertEqual(self.outcome(failure)["delivery"], "withheld")
        outside = self.run_fixture(config, "touch unrelated.txt")
        self.assertEqual(self.outcome(outside)["delivery"], "commit-failed")
        self.assertEqual(self.git("rev-parse", "HEAD"), self.base)
        self.assertEqual(self.git("diff", "--cached", "--name-only"), "")
        (self.repo / "unrelated.txt").unlink()
        success = self.run_fixture(config)
        self.assertEqual(self.outcome(success)["delivery"], "committed")
        self.assertEqual(self.git("diff-tree", "--no-commit-id", "--name-only", "-r", "HEAD"), "product.txt")

    def test_existing_index_is_preserved(self):
        (self.repo / "unrelated.txt").touch()
        self.git("add", "unrelated.txt")
        run_dir = self.run_fixture(ACCEPTANCE + COMMIT, "touch product.txt")
        self.assertEqual(self.outcome(run_dir)["delivery"], "commit-failed")
        self.assertEqual(self.git("diff", "--cached", "--name-only"), "unrelated.txt")

    def test_push_failure_reports_verified_commit_without_amending(self):
        config = ACCEPTANCE + COMMIT.replace("  paths:", "  push: true\n  paths:")
        run_dir = self.run_fixture(config, "echo product > product.txt")
        receipt = self.outcome(run_dir)
        self.assertEqual(receipt["verdict"], "blocked")
        self.assertEqual(receipt["verification"], "passed")
        self.assertEqual(receipt["delivery"], "push-blocked")
        self.assertEqual(receipt["commit"], f'"{self.git("rev-parse", "HEAD")}"')
        self.assertEqual(self.git("rev-list", "--count", f"{self.base}..HEAD"), "1")
        self.assertIn('evidence: "push.log"', (run_dir / "blockers.md").read_text())

    def test_successful_local_push_records_exact_commit(self):
        remote = self.repo.parent / "remote.git"
        self.git("init", "--bare", "-q", str(remote))
        self.git("remote", "add", "origin", str(remote))
        config = ACCEPTANCE + COMMIT.replace("  paths:", "  push: true\n  paths:")
        run_dir = self.run_fixture(config, "echo product > product.txt")
        self.assertEqual(self.outcome(run_dir)["delivery"], "pushed")
        self.assertEqual(self.git("--git-dir", str(remote), "rev-parse", "main"), self.git("rev-parse", "HEAD"))

    def test_invalid_gate_fails_before_action(self):
        result = self.execute("eval_gates:\n  - id: missing-command\n", "touch product.txt")
        self.assertEqual(result.returncode, 2, result.stderr)
        self.assertFalse((self.repo / "product.txt").exists())
        self.assertIn("nonempty single-line command", result.stderr)

    def test_gate_globstar_matches_root_and_literal_punctuation(self):
        config = ACCEPTANCE + '    when_files_match:\n      - "**/artifact[1]?.txt"\n'
        run_dir = self.run_fixture(config, "touch 'artifact[1]x.txt'")
        self.assertEqual(self.outcome(run_dir)["verdict"], "success")

    def test_fail_fast_prerequisite_skips_expensive_gate(self):
        config = (
            'eval_gates:\n  - id: preflight\n    command: "exit 4"\n'
            "    fail_fast: true\n" + ACCEPTANCE.split("\n", 1)[1]
        )
        run_dir = self.run_fixture(config)
        self.assertEqual(self.outcome(run_dir)["verdict"], "failed")
        self.assertEqual(self.gate_rows(run_dir)[1]["status"], "not-run")

    def test_lock_preserves_current_run(self):
        (self.repo / ".git/kujo-loop-engineering.lock").mkdir()
        result = self.execute(ACCEPTANCE, "touch product.txt")
        self.assertEqual(result.returncode, 2, result.stderr)
        self.assertIn("another loop holds", result.stderr)
        self.assertFalse((self.repo / "product.txt").exists())

    def test_memory_hook_observes_final_outcome(self):
        config = ACCEPTANCE + "memory:\n  enabled: true\n  provider: strata\n"
        run_dir = self.run_fixture(
            config,
            LOOP_MEMORY_CMD="grep -q '^Verdict: success' ",
        )
        self.assertEqual(
            (run_dir / "evidence/strata-memory.status").read_text().strip(), "hook-completed"
        )

    def test_initializer_leaves_unconfigured_project_unverified(self):
        subprocess.run(["bash", INITIALIZER], cwd=self.repo, check=True, capture_output=True)
        result = subprocess.run(
            ["bash", RUNNER, "--config", self.state / "loop.yml"],
            cwd=self.repo, capture_output=True, text=True, check=True,
        )
        self.assertIn("Verdict: unverified", result.stdout)


if __name__ == "__main__":
    unittest.main()
