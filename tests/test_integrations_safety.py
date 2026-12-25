"""Offline integration regressions for Spec Kit, mother sync, scope and old baselines."""
import hashlib
import json
import os
from pathlib import Path
import shutil
import subprocess
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[1]
IGNORE = shutil.ignore_patterns("node_modules", "dist", "tmp", "__pycache__", ".git", "*.png")


class IntegrationTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.workspace = Path(tempfile.mkdtemp(prefix="integration-safety-", dir=ROOT / "tmp"))
        print("INTEGRATION_EVIDENCE=" + str(cls.workspace))

    def setUp(self):
        self.base = self.workspace / self.id().split(".")[-1]
        self.base.mkdir()
        self.project = self.base / "project"
        self.project.mkdir()
        self.env = {**os.environ, "PYTHONDONTWRITEBYTECODE": "1"}

    def run_cmd(self, command, ok=True):
        result = subprocess.run(command, cwd=self.base, env=self.env, capture_output=True, text=True)
        (self.base / f"command-{len(list(self.base.glob('command-*'))):03}.log").write_text(result.stdout + result.stderr)
        self.assertEqual(result.returncode == 0, ok, result.stdout + result.stderr)
        return result

    def fake_specify(self):
        binary = self.base / "bin"
        binary.mkdir()
        executable = binary / "specify"
        executable.write_text('''#!/usr/bin/env python3
import json,os,sys
from pathlib import Path
args=sys.argv[1:]
if args[:2]==['integration','status']:
 print(json.dumps({'status':os.environ.get('FAKE_STATUS','ok'),'installed_integrations':['codex','claude']}));sys.exit(0)
if os.environ.get('FAKE_FAIL')=='1': sys.exit(7)
root=Path.cwd()
if args[0]=='init':
 p=root/'.specify/memory/constitution.md';p.parent.mkdir(parents=True,exist_ok=True);p.write_text('initial constitution')
if args[:2]==['integration','install']:
 name=args[2];p=root/('.agents' if name=='codex' else '.claude')/'skills/speckit-plan/SKILL.md';p.parent.mkdir(parents=True,exist_ok=True);p.write_text('plan guidance')
 if os.environ.get('FAKE_OVERWRITE')=='1': (root/'.specify/memory/constitution.md').write_text('overwritten')
''')
        executable.chmod(0o755)
        self.env["PATH"] = str(binary) + os.pathsep + self.env["PATH"]

    def spec(self, *args, ok=True):
        return self.run_cmd(["bash", str(ROOT / "scripts/ensure-spec-kit.sh"), str(self.project), *args], ok)

    def test_spec_dry_run_is_not_ready(self):
        self.fake_specify()
        result = self.spec("--dry-run")
        self.assertNotIn("SPEC_KIT_READY=1", result.stdout)
        self.assertEqual(list(self.project.iterdir()), [])

    def test_spec_path_does_not_execute_shell(self):
        self.fake_specify()
        self.project = self.base / "literal-$(touch PATH_EVALUATED)"
        self.project.mkdir()
        plan = json.loads(self.spec("--json").stdout)
        result = self.spec("--apply", "--expect-plan", plan["plan_id"])
        self.assertIn("SPEC_KIT_READY=1", result.stdout)
        self.assertFalse((self.base / "PATH_EVALUATED").exists())
        self.assertTrue((self.project / ".specify/memory/constitution.md").is_file())

    def test_spec_failure_does_not_mutate_target(self):
        self.fake_specify()
        self.env["FAKE_FAIL"] = "1"
        self.spec("--apply", ok=False)
        self.assertEqual(list(self.project.iterdir()), [])

    def test_spec_warning_is_not_ready(self):
        self.fake_specify()
        self.env["FAKE_STATUS"] = "warning"
        self.spec("--apply", ok=False)
        self.assertEqual(list(self.project.iterdir()), [])

    def test_spec_constitution_preserved(self):
        self.fake_specify()
        target = self.project / ".specify/memory/constitution.md"
        target.parent.mkdir(parents=True)
        target.write_text("custom constitution")
        self.spec("--apply")
        self.assertEqual(target.read_text(), "custom constitution")

    def test_spec_constitution_overwrite_is_blocked(self):
        self.fake_specify()
        target = self.project / ".specify/memory/constitution.md"
        target.parent.mkdir(parents=True)
        target.write_text("custom constitution")
        self.env["FAKE_OVERWRITE"] = "1"
        self.spec("--apply", ok=False)
        self.assertEqual(target.read_text(), "custom constitution")
        self.assertFalse((self.project / ".agents").exists())

    def scope_setup(self):
        (self.project / "scripts").mkdir()
        shutil.copy2(ROOT / "assets/templates/omni-platform/scripts/util-verify-task-scope.py", self.project / "scripts")
        self.run_cmd(["git", "init", "-q", str(self.project)])
        (self.project / ".gitignore").write_text("tmp/\n")
        (self.project / "src").mkdir()
        (self.project / "src/example.txt").write_text("existing dirty work")
        (self.project / "contract.json").write_text(json.dumps({"goal": "targeted change", "non_goals": ["no database writes"], "allow_paths": ["src/*"], "forbid_paths": ["src/private/*"], "acceptance": ["focused tests"]}))
        self.scope("init")

    def scope(self, action, ok=True):
        return self.run_cmd(["python3", str(self.project / "scripts/util-verify-task-scope.py"), action, "--contract", "contract.json", "--snapshot", "tmp/scope.json"], ok)

    def test_scope_allows_task_change_not_existing_dirty_state(self):
        self.scope_setup()
        self.scope("check")
        (self.project / "src/example.txt").write_text("requested fix")
        self.assertIn("STATE=scope_verified", self.scope("check").stdout)

    def test_scope_rejects_new_untracked_outside_file(self):
        self.scope_setup()
        (self.project / "unexpected.txt").write_text("outside")
        self.scope("check", ok=False)

    def test_scope_forbidden_overrides_allowed(self):
        self.scope_setup()
        (self.project / "src/private").mkdir()
        (self.project / "src/private/secret.txt").write_text("test fixture, not a credential")
        self.scope("check", ok=False)

    def test_scope_contract_changes_require_new_approval(self):
        self.scope_setup()
        with (self.project / "contract.json").open("a") as stream:
            stream.write("\n")
        self.assertIn("contract changed", self.scope("check", ok=False).stderr)

    def sync_setup(self):
        self.skill = self.base / "isolated-skill"
        (self.skill / "scripts").mkdir(parents=True)
        for name in ("sync_template.py", "sync-omni-template.sh", "project_safety.py"):
            shutil.copy2(ROOT / "scripts" / name, self.skill / "scripts" / name)
        self.source = self.base / "source"
        self.target = self.skill / "assets/templates/omni-platform"
        shutil.copytree(ROOT / "assets/templates/omni-platform", self.source, ignore=IGNORE)
        shutil.copytree(self.source, self.target)
        (self.target / "local-sentinel.txt").write_text("must be reviewed before deletion")

    def sync(self, *args, ok=True):
        return self.run_cmd(["bash", str(self.skill / "scripts/sync-omni-template.sh"), str(self.source), *args], ok)

    def test_sync_invalid_source_cannot_delete_target(self):
        self.sync_setup()
        (self.source / "docs/product").mkdir()
        self.sync("--apply", ok=False)
        self.assertTrue((self.target / "local-sentinel.txt").is_file())
        self.assertFalse((self.skill / "governance").exists())

    def test_sync_requires_reviewed_plan_and_supports_rollback(self):
        self.sync_setup()
        result = self.sync("--json")
        plan = json.loads(result.stdout)
        self.assertTrue((self.target / "local-sentinel.txt").is_file())
        self.sync("--apply", ok=False)
        applied = self.sync("--apply", "--expect-plan", plan["plan_id"])
        self.assertFalse((self.target / "local-sentinel.txt").exists())
        receipt = next(line[8:] for line in applied.stdout.splitlines() if line.startswith("RECEIPT="))
        self.sync("--rollback", receipt)
        self.assertEqual((self.target / "local-sentinel.txt").read_text(), "must be reviewed before deletion")

    def test_sync_same_path_rejected(self):
        self.sync_setup()
        self.source = self.target
        self.sync(ok=False)
        self.assertTrue((self.target / "local-sentinel.txt").exists())

    def test_known_unmodified_08_skill_can_upgrade_after_derivation(self):
        shutil.copytree(ROOT / "assets/templates/omni-platform/.agents", self.project / ".agents")
        (self.project / ".agents/platform-managed.json").unlink(missing_ok=True)
        old = (ROOT / "tests/fixtures/backend-development-0.8.0.md").read_bytes()
        expected = json.loads((ROOT / "assets/upgrade-baselines/0.8.0.json").read_bytes())["files"][".agents/skills/backend-development/SKILL.md"]
        self.assertEqual(hashlib.sha256(old).hexdigest(), expected)
        (self.project / "package.json").write_text('{"name":"sample-platform"}')
        (self.project / ".agents/skills/backend-development/SKILL.md").write_bytes(old.replace(b"omni-platform-server", b"sample-server"))
        command = ["bash", str(ROOT / "scripts/upgrade-existing-project.sh"), str(self.project), "--with-agent-skills", "--apply"]
        self.run_cmd(command)
        self.assertIn("existing server stack", (self.project / ".agents/skills/backend-development/SKILL.md").read_text())

    def test_derived_display_name_is_literal_not_evaluated(self):
        name = 'Literal $(touch DISPLAY_EVALUATED) "quote" \\ / $1 @value'
        self.run_cmd(["bash", str(ROOT / "scripts/create-platform-project.sh"), "literal-platform", str(self.base), name, "中文 字面量"])
        target = self.base / "literal-platform"
        self.assertFalse((self.base / "DISPLAY_EVALUATED").exists())
        self.assertIn(name, (target / "VERSION.md").read_text())
        for file in target.rglob("*.json"):
            json.loads(file.read_bytes())

    def test_derive_rejects_symlink_destination(self):
        external = self.base / "outside"
        external.mkdir()
        (self.base / "linked-platform").symlink_to(external, target_is_directory=True)
        self.run_cmd(["bash", str(ROOT / "scripts/create-platform-project.sh"), "linked-platform", str(self.base)], ok=False)
        self.assertEqual(list(external.iterdir()), [])

    def test_skill_inventory_has_no_exact_duplicates_or_database_skill(self):
        root = ROOT / "assets/templates/omni-platform/.agents/skills"
        manifest = json.loads((root / "manifest.json").read_bytes())
        skills = sorted(root.glob("*/SKILL.md"))
        self.assertEqual(len(skills), 21)
        self.assertEqual(len(manifest["baseline"]), 8)
        self.assertEqual(len(manifest["profiles"]), 13)
        self.assertIn("ui-interaction-components", manifest["profiles"])
        self.assertTrue((root / "frontend-interaction-components" / "SKILL.md").is_file())
        self.assertEqual(len({hashlib.sha256(skill.read_bytes()).hexdigest() for skill in skills}), len(skills))
        self.assertFalse((root / "database-migrations").exists())
        self.assertFalse((ROOT / "assets/templates/omni-platform/database/alembic.ini").exists())


if __name__ == "__main__":
    unittest.main(verbosity=2)
