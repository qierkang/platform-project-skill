#!/usr/bin/env python3
"""Prepare Spec Kit in isolation, then apply only a reviewed, recoverable file plan."""
from __future__ import annotations

import argparse
import json
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile

from project_safety import Plan, Project, SafetyError, encoded, rollback

ROOT = Path(__file__).resolve().parent.parent
ALLOWED = (".specify/", ".agents/skills/speckit-", ".claude/skills/speckit-", ".codex/skills/speckit-")


def tree_files(root: Path):
    """Do not follow symlinks, including directory links."""
    for directory, dirs, files in os.walk(root, followlinks=False):
        for name in dirs + files:
            candidate = Path(directory) / name
            if candidate.is_symlink():
                raise SafetyError(f"Spec Kit tree contains a symlink: {candidate.relative_to(root)}")
        for name in files:
            yield Path(directory) / name


def preserves(old, new):
    if isinstance(old, dict) and isinstance(new, dict):
        return all(key in new and preserves(value, new[key]) for key, value in old.items())
    if isinstance(old, list) and isinstance(new, list):
        return all(value in new for value in old)
    return old == new


def prepare(plan: Plan):
    cli = shutil.which("specify")
    if not cli:
        raise SafetyError("specify CLI not found; install the reviewed specify-cli separately")
    project = plan.project
    # All staging is project-local to this helper, never in the system /tmp.
    workspace = Project(ROOT)
    try:
        workspace.mkdir("tmp")
    finally:
        workspace.close()
    with tempfile.TemporaryDirectory(prefix="spec-kit-", dir=ROOT / "tmp") as folder:
        stage = Path(folder)
        original = {}
        for prefix in (".specify", ".agents", ".claude", ".codex"):
            if project.directory(prefix)["kind"] == "missing":
                continue
            for source in tree_files(project.root / prefix):
                name = source.relative_to(project.root).as_posix()
                if not name.startswith(ALLOWED):
                    continue
                state, data = project.read(name)
                if project.ignored(name):
                    raise SafetyError(f"Spec Kit required path is ignored: {name}")
                original[name] = (state, data)
                dest = stage / name
                dest.parent.mkdir(parents=True, exist_ok=True)
                dest.write_bytes(data)
                dest.chmod(state["mode"])

        def run(*args):
            result = subprocess.run([cli, *args], cwd=stage, capture_output=True, text=True, timeout=120)
            if result.returncode:
                # Do not print arbitrary CLI output: it may contain credentials or private paths.
                raise SafetyError(f"specify {' '.join(args)} failed (exit {result.returncode}); target unchanged")
            return result.stdout

        if not (stage / ".specify").exists():
            run("init", "--here", "--force", "--non-interactive", "--integration", "codex", "--ignore-agent-tools")
        for integration in ("codex", "claude"):
            run("integration", "install", integration)
        status = json.loads(run("integration", "status", "--json"))
        if status.get("status") != "ok" or not {"codex", "claude"} <= set(status.get("installed_integrations", [])):
            raise SafetyError("Spec Kit integration status is not fully healthy; target unchanged")
        outputs = {file.relative_to(stage).as_posix(): file for file in tree_files(stage)}
        if not original.keys() <= outputs.keys():
            raise SafetyError("Spec Kit removed an existing file in staging")
        for name, file in sorted(outputs.items()):
            if not name.startswith(ALLOWED):
                raise SafetyError(f"unexpected Spec Kit output: {name}")
            if project.ignored(name):
                raise SafetyError(f"Spec Kit output is ignored: {name}")
            data = file.read_bytes()
            if os.fsencode(stage) in data:
                raise SafetyError(f"Spec Kit output contains a staging path: {name}")
            if name in original and data != original[name][1]:
                if name != ".specify/init-options.json" or not preserves(json.loads(original[name][1]), json.loads(data)):
                    raise SafetyError(f"Spec Kit would overwrite existing content: {name}")
            # Installation timestamps are receipt metadata, not a source of plan drift.
            if name not in original and name.endswith(".json") and (
                name.startswith(".specify/integrations/") or name == ".specify/workflows/workflow-registry.json"
            ):
                def without_dates(value):
                    if isinstance(value, dict):
                        return {key: without_dates(val) for key, val in value.items() if key not in ("installed_at", "updated_at")}
                    if isinstance(value, list):
                        return [without_dates(val) for val in value]
                    return value
                data = encoded(without_dates(json.loads(data)))
                file.write_bytes(data)
            plan.file(name, data, file.stat().st_mode & 0o777, overwrite=True)
        # Metadata normalization must not invalidate the CLI's own integrity checks.
        status = json.loads(run("integration", "status", "--json"))
        if status.get("status") != "ok" or not {"codex", "claude"} <= set(status.get("installed_integrations", [])):
            raise SafetyError("normalized Spec Kit integration is not healthy; target unchanged")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("project", type=Path)
    mode = parser.add_mutually_exclusive_group()
    mode.add_argument("--apply", action="store_true")
    mode.add_argument("--dry-run", action="store_true")
    parser.add_argument("--expect-plan")
    parser.add_argument("--rollback", metavar="RECEIPT")
    parser.add_argument("--json", action="store_true")
    args = parser.parse_args()
    project = Project(args.project)
    try:
        if args.rollback:
            rollback(project, args.rollback)
            print("STATE=rolled_back")
            return
        plan = Plan(project, "spec-kit-bootstrap", "0.9.0")
        prepare(plan)
        print(encoded(plan.document()).decode() if args.json else "PLAN_ID=" + plan.document()["plan_id"])
        if args.apply:
            receipt = plan.apply("docs/方案与交接/AI治理记录/升级事务", expected_id=args.expect_plan)
            print("RECEIPT=" + receipt + "\nSPEC_KIT_READY=1")
        elif not args.json:
            print("STATE=planned\nSPEC_KIT_READY=0 (not applied)")
    finally:
        project.close()


if __name__ == "__main__":
    try:
        main()
    except (SafetyError, OSError, ValueError, subprocess.SubprocessError) as exc:
        print(f"error: {exc}", file=sys.stderr)
        sys.exit(1)
