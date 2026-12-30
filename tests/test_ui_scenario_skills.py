"""Verify page-skill availability and routing in an actual offline scaffold."""
import json
from pathlib import Path
import subprocess
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[1]
SCENARIOS = {
    "brand-landing": "hallmark",
    "interface-polish": "jakub-interface",
    "presentation": "frontend-slides",
    "reference-rebuild": "clone-website",
}


class ScenarioScaffold(unittest.TestCase):
    def test_scaffold(self):
        scratch = ROOT / "tmp"
        scratch.mkdir(exist_ok=True)
        with tempfile.TemporaryDirectory(dir=scratch) as folder:
            def run(*args):
                return subprocess.check_output(args, text=True)
            run("bash", ROOT / "scripts/create-platform-project.sh",
                "scenario-check-platform", folder, "Scenario Check", "技能验收")
            project = Path(folder) / "scenario-check-platform"
            skills = project / ".agents/skills"
            manifest = json.loads((skills / "manifest.json").read_text())
            self.assertEqual(len(manifest["baseline"]), 8)
            self.assertIn("STATE=agent_ready_done", run("bash", project / "scripts/util-verify-agent-skills.sh"))
            command = ["bash", project / "scripts/util-select-agent-profiles.sh",
                       "--surface", "standard", "--stack", "react", "--motion", "none", "--phase", "build"]
            interaction_output = run(*command).splitlines()
            self.assertIn("PROFILE=ui-interaction-components", interaction_output)
            self.assertIn("SKILL=frontend-interaction-components", interaction_output)
            self.assertTrue((skills / "frontend-interaction-components" / "SKILL.md").is_file())
            orchestrator = skills / "ui-experience-orchestrator"
            guide = orchestrator / "references/motion-patterns.md"
            self.assertIn("references/motion-patterns.md", (orchestrator / "SKILL.md").read_text())
            source = ROOT / "assets/templates/omni-platform" / guide.relative_to(project)
            self.assertEqual(guide.read_bytes(), source.read_bytes())
            for name in ("Sliding Active Indicator", "AI Blueprint Reveal", "Agent Build"):
                self.assertIn(name, guide.read_text())
            for surface, motion, artifact, expected in (
                ("admin", "micro", "implementation", False),
                ("data", "rich", "implementation", True),
                ("data", "none", "implementation", False),
                ("brand", "rich", "prototype", False),
            ):
                with self.subTest(surface=surface, motion=motion, artifact=artifact):
                    selected = run("bash", project / "scripts/util-select-agent-profiles.sh",
                                   "--surface", surface, "--stack", "react", "--motion", motion,
                                   "--phase", "build", "--artifact", artifact).splitlines()
                    self.assertIn("SKILL=ui-experience-orchestrator", selected)
                    self.assertEqual("PROFILE=motion-gsap" in selected, expected)
            for scenario, name in SCENARIOS.items():
                with self.subTest(scenario=scenario):
                    self.assertTrue((skills / name / "SKILL.md").is_file())
                    self.assertTrue((skills / name / "LICENSE").is_file())
                    self.assertIn(name, manifest["optional_skills"])
                    out = run(*command, "--scenario", scenario).splitlines()
                    self.assertEqual([k for k in SCENARIOS.values() if "SKILL="+k in out], [name])
            for extra in ([], ["--artifact", "prototype"]):
                out = run(*command, *extra).splitlines()
                self.assertFalse(any("SKILL="+k in out for k in SCENARIOS.values()))
            prototype_output = run(*command, "--artifact", "prototype").splitlines()
            self.assertNotIn("PROFILE=ui-interaction-components", prototype_output)
            self.assertNotIn("SKILL=frontend-interaction-components", prototype_output)
            with self.assertRaises(subprocess.CalledProcessError):
                run(*command, "--scenario", "unknown")
