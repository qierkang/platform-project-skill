#!/usr/bin/env python3
"""Validate a mother template before planning any replace/delete operation."""
from __future__ import annotations

import argparse
import json
import os
from pathlib import Path
import sys

from project_safety import Plan, Project, SafetyError, digest, encoded, rollback

ROOT = Path(__file__).resolve().parent.parent
PREFIX = "assets/templates/omni-platform"
CATEGORIES = ("正式需求文档", "架构与设计", "部署与运维", "测试与验收", "方案与交接", "历史归档", "维护脚本")
EXCLUDED = {".git", ".DS_Store", "node_modules", "dist", "tmp", "__pycache__", ".venv", "pnpm-lock.yaml", "yarn.lock", "package-lock.json"}


def inventory(project):
    files = {}
    for directory, dirs, names in os.walk(project.root, followlinks=False):
        base = Path(directory).relative_to(project.root)
        dirs[:] = [name for name in dirs if name not in EXCLUDED and not (base == Path(".") and name == "screenshots")]
        for name in dirs:
            project.directory((base / name).as_posix())
        for name in names:
            if name in EXCLUDED or (name.startswith(".env") and name != ".env.example" and not name.endswith(".example")):
                continue
            relative = (base / name).as_posix()
            state, data = project.read(relative)
            files[relative] = (state, data)
    return files


def validate(source):
    for name in ("product", "engineering", "delivery", "testing", "ai-upgrade"):
        if os.path.lexists(source.root / "docs" / name):
            raise SafetyError("source contains legacy docs directory: docs/" + name)
    for name in ["omni-platform-front", "omni-platform-mobile", "omni-platform-server"] + ["docs/" + name for name in CATEGORIES]:
        if source.directory(name)["kind"] == "missing":
            raise SafetyError("invalid template: missing directory " + name)
    for name in ("package.json", "docker-compose.yml", "docs/README.md", "README.md", "AGENTS.md", ".agents/skills/manifest.json"):
        if source.read(name)[1] is None:
            raise SafetyError("invalid template: missing file " + name)
    manifest = json.loads(source.read(".agents/skills/manifest.json")[1])
    if manifest.get("schema_version") != 3 or manifest.get("skill_routing", {}).get("allow_global_fallback") is not False:
        raise SafetyError("template has an invalid Skill routing contract")
    declared = set(manifest.get("baseline", []))
    for profile in manifest.get("profiles", {}).values():
        declared.update(profile["skills"])
    if len(manifest.get("baseline", [])) != 8:
        raise SafetyError("template must declare the reviewed eight baseline Skills")
    for skill in declared:
        for suffix in ("SKILL.md", "agents/openai.yaml"):
            if source.read(f".agents/skills/{skill}/{suffix}")[1] is None:
                raise SafetyError(f"missing Skill component: {skill}/{suffix}")
    lock = json.loads(source.read(".agents/vendor-skills.lock.json")[1] or b"{}")
    if not lock.get("sources"):
        raise SafetyError("missing vendor provenance")
    for vendor in lock["sources"]:
        checksums = {skill + "/SKILL.md": value for skill, value in vendor.get("local_checksums", {}).items()}
        checksums.update(vendor.get("local_reference_checksums", {}))
        for name, expected in checksums.items():
            data = source.read(".agents/skills/" + name)[1]
            if data is None or "sha256:" + digest(data) != expected:
                raise SafetyError("source vendor checksum mismatch: " + name)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("source", type=Path, nargs="?")
    mode = parser.add_mutually_exclusive_group()
    mode.add_argument("--apply", action="store_true")
    mode.add_argument("--dry-run", action="store_true")
    parser.add_argument("--expect-plan")
    parser.add_argument("--rollback", metavar="RECEIPT")
    parser.add_argument("--json", action="store_true")
    args = parser.parse_args()
    root = Project(ROOT)
    try:
        if args.rollback:
            rollback(root, args.rollback)
            print("STATE=rolled_back")
            return
        if not args.source:
            raise SafetyError("source path is required")
        source = Project(args.source)
        target = Project(ROOT / PREFIX)
        try:
            if source.root == target.root or source.root in target.root.parents or target.root in source.root.parents:
                raise SafetyError("source and template must be separate, non-nested directories")
            # Validate first: no delete, write or staging before all source checks succeed.
            validate(source)
            wanted, current = inventory(source), inventory(target)
            wanted = {name: item for name, item in wanted.items() if name != "docs/README_en.md" and not (name.startswith("assets/") and ("/en/" in name or name.endswith("-en.md")))}
            plan = Plan(root, "template-sync", "0.9.0")
            for name, (state, data) in wanted.items():
                relative = PREFIX + "/" + name
                if root.ignored(relative):
                    raise SafetyError("template output is ignored: " + relative)
                plan.file(relative, data, state["mode"], overwrite=True)
            for name in current.keys() - wanted.keys():
                plan.remove(PREFIX + "/" + name)
            images = [{"path": name, "sha256": state["sha256"], "size": len(data)} for name, (state, data) in sorted(wanted.items()) if name.startswith("assets/") and name.endswith(".png")]
            plan.file("governance/template-image-hashes.json", encoded({"schema_version": 1, "source": PREFIX + "/", "note": "Template image hashes; derived images must not match these placeholders.", "images": images}), overwrite=True)
            document = plan.document()
            if args.json:
                print(encoded(document).decode(), end="")
            else:
                print("PLAN_ID=" + document["plan_id"])
                for item in document["entries"]:
                    if item["action"] != "keep":
                        print(item["action"].upper() + " " + item["path"])
            if args.apply:
                if not args.expect_plan:
                    raise SafetyError("template replacement requires --expect-plan from a reviewed plan")
                receipt = plan.apply("governance/sync-transactions", expected_id=args.expect_plan)
                print("RECEIPT=" + receipt + "\nSTATE=template_synced")
            elif not args.json:
                print("STATE=planned (no target writes)")
        finally:
            source.close()
            target.close()
    finally:
        root.close()


if __name__ == "__main__":
    try:
        main()
    except (SafetyError, OSError, ValueError) as exc:
        print(f"error: {exc}", file=sys.stderr)
        sys.exit(1)
