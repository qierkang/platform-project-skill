"""Adversarial, project-local regressions. No network or real database required."""
from __future__ import annotations

import hashlib
import json
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "scripts"))
from project_safety import Plan, Project, SafetyError, rollback


def files(root):
    return {p.relative_to(root).as_posix(): hashlib.sha256(p.read_bytes()).hexdigest() for p in root.rglob("*") if p.is_file() and not p.is_symlink() and ".git" not in p.relative_to(root).parts}


class UpgradeTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        (ROOT / "tmp").mkdir(exist_ok=True)
        cls.workspace = Path(tempfile.mkdtemp(prefix="upgrade-safety-", dir=ROOT / "tmp"))
        print("SAFETY_EVIDENCE=" + str(cls.workspace))

    def setUp(self):
        self.base = self.workspace / self.id().split(".")[-1]
        self.base.mkdir()
        self.project = self.base / "project"
        self.project.mkdir()
        (self.project / "README.md").write_text("# Existing project\n")
        (self.project / "src").mkdir()
        (self.project / "src/user.txt").write_text("dirty user work\n")

    def run_cli(self, *args, ok=True, script="upgrade-existing-project.sh", env=None):
        result = subprocess.run(["bash", str(ROOT / "scripts" / script), str(self.project), *args], cwd=self.base, capture_output=True, text=True, env={**os.environ, **(env or {}), "PYTHONDONTWRITEBYTECODE": "1"})
        (self.base / f"command-{len(list(self.base.glob('command-*'))):03}.log").write_text(result.stdout + result.stderr)
        self.assertEqual(result.returncode == 0, ok, result.stdout + result.stderr)
        return result

    def init_git(self):
        subprocess.run(["git", "init", "-q", str(self.project)], check=True)

    def test_default_is_complete_plan_without_writes(self):
        (self.project / "AGENTS.md").write_text("# Custom rules\n")
        before = files(self.project)
        document = json.loads(self.run_cli("--json").stdout)
        self.assertEqual(next(item["action"] for item in document["entries"] if item["path"] == "AGENTS.md"), "update")
        self.assertEqual(files(self.project), before)

    def test_apply_and_idempotence(self):
        first = json.loads(self.run_cli("--json", "--with-platform-docs").stdout)
        result = self.run_cli("--apply", "--with-platform-docs", "--expect-plan", first["plan_id"])
        self.assertIn("STATE=upgrade_done", result.stdout)
        second = json.loads(self.run_cli("--json", "--with-platform-docs").stdout)
        self.assertTrue(all(item["action"] in ("keep", "keep-dir") for item in second["entries"]))
        self.assertEqual((self.project / "src/user.txt").read_text(), "dirty user work\n")

    def test_file_symlink_rejected_before_writes(self):
        external = self.base / "outside.txt"
        external.write_text("sentinel")
        (self.project / "AGENTS.md").symlink_to(external)
        self.run_cli("--apply", ok=False)
        self.assertEqual(external.read_text(), "sentinel")
        self.assertFalse((self.project / "scripts").exists())

    def test_directory_symlink_rejected_before_writes(self):
        external = self.base / "outside"
        external.mkdir()
        (self.project / "docs").symlink_to(external, target_is_directory=True)
        self.run_cli("--apply", "--with-platform-docs", ok=False)
        self.assertEqual(list(external.iterdir()), [])
        self.assertFalse((self.project / "AGENTS.md").exists())

    def test_path_collision_preflight(self):
        (self.project / "docs").write_text("not a directory")
        before = files(self.project)
        self.run_cli("--apply", ok=False)
        self.assertEqual(files(self.project), before)

    def test_individual_and_nested_gitignore(self):
        self.init_git()
        (self.project / ".gitignore").write_text("AGENTS.md\nCLAUDE.md\nscripts/ensure-spec-kit.sh\ndocs/测试与验收/\n")
        result = self.run_cli("--apply", "--with-platform-docs")
        for name in ("AGENTS.md", "CLAUDE.md", "scripts/ensure-spec-kit.sh", "docs/测试与验收"):
            self.assertFalse((self.project / name).exists(), name)
        self.assertIn("STATE=upgrade_partial", result.stdout)

    def test_gitignored_audit_fails_closed(self):
        self.init_git()
        (self.project / ".gitignore").write_text("docs/\n")
        before = files(self.project)
        self.run_cli("--apply", ok=False)
        self.assertEqual(files(self.project), before)

    def test_non_git_ignore_requires_explicit_git_setup(self):
        (self.project / ".gitignore").write_text("AGENTS.md\n")
        self.assertIn("no local Git metadata", self.run_cli("--apply", ok=False).stderr)
        self.assertFalse((self.project / "AGENTS.md").exists())

    def test_mid_apply_failure_restores_files(self):
        (self.project / "AGENTS.md").write_text("user rules\n")
        result = self.run_cli("--apply", ok=False, env={"PLATFORM_UPGRADE_TESTING": "1", "PLATFORM_TEST_FAIL_AFTER": "3"})
        self.assertIn("injected failure", result.stderr)
        self.assertEqual((self.project / "AGENTS.md").read_text(), "user rules\n")
        self.assertFalse((self.project / "CLAUDE.md").exists())
        receipts = list(self.project.rglob("receipt.json"))
        self.assertEqual(json.loads(receipts[0].read_bytes())["state"], "rolled_back")

    def test_explicit_rollback_and_repeat(self):
        (self.project / "AGENTS.md").write_text("user rules\n")
        (self.project / "AGENTS.md").chmod(0o640)
        result = self.run_cli("--apply")
        receipt = next(line[8:] for line in result.stdout.splitlines() if line.startswith("RECEIPT="))
        self.run_cli("--rollback", receipt)
        self.run_cli("--rollback", receipt)
        self.assertEqual((self.project / "AGENTS.md").read_text(), "user rules\n")
        self.assertEqual((self.project / "AGENTS.md").stat().st_mode & 0o777, 0o640)
        self.assertTrue(all(p.stat().st_mode & 0o777 == 0o600 for p in self.project.rglob("before-*.bin")))
        self.assertFalse((self.project / "CLAUDE.md").exists())

    def test_hard_interruption_recovers_from_receipt(self):
        (self.project / "AGENTS.md").write_text("user rules\n")
        result = self.run_cli("--apply", ok=False, env={"PLATFORM_UPGRADE_TESTING": "1", "PLATFORM_TEST_CRASH_AFTER": "3"})
        self.assertEqual(result.returncode, 99)
        receipt = next(self.project.rglob("receipt.json"))
        self.assertEqual(json.loads(receipt.read_bytes())["state"], "applying")
        self.run_cli("--rollback", receipt.relative_to(self.project).as_posix())
        self.assertEqual((self.project / "AGENTS.md").read_text(), "user rules\n")
        self.assertFalse((self.project / "CLAUDE.md").exists())

    def test_corrupt_receipt_is_rejected_before_restoration(self):
        result = self.run_cli("--apply")
        name = next(line[8:] for line in result.stdout.splitlines() if line.startswith("RECEIPT="))
        receipt = self.project / name
        data = json.loads(receipt.read_bytes())
        data["operation"] = "corrupt operation"
        receipt.write_text(json.dumps(data))
        before = files(self.project)
        self.run_cli("--rollback", name, ok=False)
        self.assertEqual(files(self.project), before)

    def test_project_path_with_chinese_and_spaces(self):
        renamed = self.base / "中文项目 带空格"
        self.project.rename(renamed)
        self.project = renamed
        self.run_cli("--apply", "--with-platform-docs", "--with-agent-skills")
        self.assertTrue((self.project / ".agents/skills/manifest.json").exists())

    def test_git_worktree_metadata_file_and_ignore(self):
        upstream = self.base / "upstream"
        upstream.mkdir()
        subprocess.run(["git", "init", "-q", str(upstream)], check=True)
        subprocess.run(["git", "-C", str(upstream), "-c", "user.name=Local Fixture", "-c", "user.email=fixture@example.invalid", "-c", "commit.gpgsign=false", "commit", "--allow-empty", "-qm", "fixture"], check=True)
        worktree = self.base / "worktree"
        subprocess.run(["git", "-C", str(upstream), "worktree", "add", "--detach", "-q", str(worktree)], check=True)
        self.project = worktree
        self.assertTrue((worktree / ".git").is_file())
        (worktree / ".gitignore").write_text("AGENTS.md\n")
        self.run_cli("--apply")
        self.assertFalse((worktree / "AGENTS.md").exists())

    def test_rollback_preserves_later_edits(self):
        result = self.run_cli("--apply")
        receipt = next(line[8:] for line in result.stdout.splitlines() if line.startswith("RECEIPT="))
        (self.project / "AGENTS.md").write_text("later user edit\n")
        self.run_cli("--rollback", receipt, ok=False)
        self.assertEqual((self.project / "AGENTS.md").read_text(), "later user edit\n")

    def test_stale_plan_rejected(self):
        plan = json.loads(self.run_cli("--json").stdout)
        (self.project / "AGENTS.md").write_text("new user input")
        before = files(self.project)
        self.run_cli("--apply", "--expect-plan", plan["plan_id"], ok=False)
        self.assertEqual(files(self.project), before)

    def test_custom_helper_not_overwritten(self):
        (self.project / "scripts").mkdir()
        (self.project / "scripts/ensure-spec-kit.sh").write_text("custom helper")
        before = files(self.project)
        self.run_cli("--apply", ok=False)
        self.assertEqual(files(self.project), before)

    def test_no_false_generator_version_bump(self):
        location = self.project / ".agents/skills/manifest.json"
        location.parent.mkdir(parents=True)
        location.write_text(json.dumps({"schema_version": 2, "generator": {"name": "platform-project-skill", "version": "0.6.0"}, "baseline": []}))
        original = location.read_bytes()
        self.run_cli("--apply")
        self.assertEqual(location.read_bytes(), original)

    def test_explicit_old_skill_manifest_upgrade(self):
        location = self.project / ".agents/skills/manifest.json"
        location.parent.mkdir(parents=True)
        location.write_text(json.dumps({"schema_version": 2, "generator": {"name": "platform-project-skill", "version": "0.6.0"}, "baseline": [], "custom_setting": "keep"}))
        custom = location.parent / "business-rules/SKILL.md"
        custom.parent.mkdir()
        custom.write_text("custom business instructions")
        self.run_cli("--apply", "--with-agent-skills")
        manifest = json.loads(location.read_bytes())
        self.assertEqual(manifest["schema_version"], 3)
        self.assertEqual(len(manifest["baseline"]), 8)
        self.assertIn("ui-interaction-components", manifest["profiles"])
        self.assertTrue((location.parent / "frontend-interaction-components/SKILL.md").is_file())
        self.assertEqual(manifest["custom_setting"], "keep")
        self.assertIn("business-rules", manifest["optional_skills"])
        self.assertEqual(custom.read_text(), "custom business instructions")
        route = subprocess.check_output([
            "bash", str(self.project / "scripts/util-select-agent-profiles.sh"),
            "--surface", "data", "--stack", "react", "--motion", "micro",
            "--phase", "build", "--artifact", "implementation",
        ], text=True)
        self.assertIn("PROFILE=ui-interaction-components", route)
        self.assertIn("SKILL=frontend-interaction-components", route)
        second = json.loads(self.run_cli("--with-agent-skills", "--json").stdout)
        self.assertTrue(all(item["action"] == "keep" for item in second["entries"]))

    def test_customized_skill_is_not_replaced(self):
        custom = self.project / ".agents/skills/backend-development/SKILL.md"
        custom.parent.mkdir(parents=True)
        custom.write_text("user customized backend skill")
        before = files(self.project)
        self.run_cli("--apply", "--with-agent-skills", ok=False)
        self.assertEqual(files(self.project), before)

    def test_skill_upgrade_preserves_legacy_experience_evidence(self):
        relative = "docs/testing/frontend-experience.json"
        target = self.project / relative
        target.parent.mkdir(parents=True)
        original = (ROOT / "assets/templates/omni-platform/docs/测试与验收/frontend-experience.json").read_bytes()
        target.write_bytes(original)
        self.run_cli("--apply", "--with-agent-skills")
        self.assertEqual(target.read_bytes(), original)
        self.assertFalse((self.project / "docs/测试与验收/frontend-experience.json").exists())

    def test_ignored_skill_cannot_be_reported_ready(self):
        self.init_git()
        (self.project / ".gitignore").write_text(".agents/skills/backend-development/\n")
        self.run_cli("--apply", "--with-agent-skills", ok=False)
        self.assertFalse((self.project / "AGENTS.md").exists())

    def test_legacy_report_location_preserved(self):
        report = self.project / "docs/ai-upgrade/report-老项目AI能力升级.md"
        report.parent.mkdir(parents=True)
        report.write_text("legacy sentinel")
        self.run_cli("--apply")
        self.assertEqual(report.read_text(), "legacy sentinel")
        self.assertFalse((self.project / "docs/方案与交接/AI治理记录/report-老项目AI能力升级.md").exists())

    def test_existing_nested_claude_preserved(self):
        target = self.project / ".claude/CLAUDE.md"
        target.parent.mkdir()
        target.write_text("user Claude rules\n")
        self.run_cli("--apply")
        self.assertTrue(target.read_text().startswith("user Claude rules\n"))
        self.assertFalse((self.project / "CLAUDE.md").exists())

    def test_concurrent_mutation_blocks_before_any_managed_write(self):
        project = Project(self.project)
        try:
            plan = Plan(project, "test", "0.9.0")
            plan.file("AGENTS.md", "planned")
            (self.project / "AGENTS.md").write_text("concurrent edit")
            with self.assertRaises(SafetyError):
                plan.apply("docs/audit")
            self.assertEqual((self.project / "AGENTS.md").read_text(), "concurrent edit")
            self.assertFalse((self.project / "docs").exists())
        finally:
            project.close()

    def test_lock_excludes_second_upgrade(self):
        first, second = Project(self.project), Project(self.project)
        try:
            with first.locked():
                with self.assertRaises(SafetyError):
                    with second.locked():
                        pass
        finally:
            first.close()
            second.close()

    def test_file_delete_rollback_restores_regular_file(self):
        target = self.project / "obsolete.txt"
        target.write_text("preserve on rollback")
        project = Project(self.project)
        try:
            plan = Plan(project, "sync-test", "0.9.0")
            plan.remove("obsolete.txt")
            receipt = plan.apply("docs/audit")
            self.assertFalse(target.exists())
            rollback(project, receipt)
            self.assertEqual(target.read_text(), "preserve on rollback")
        finally:
            project.close()


if __name__ == "__main__":
    unittest.main(verbosity=2)
