#!/usr/bin/env python3
from __future__ import annotations

import argparse
import hashlib
import json
import os
from datetime import datetime, timezone
from pathlib import Path


CHECKS = (
    "content_accuracy",
    "text_readability",
    "locale_consistency",
    "relationship_accuracy",
    "visual_consistency",
    "privacy_security",
    "readme_rendering",
)


def load_json(path: Path) -> dict:
    return json.loads(path.read_text(encoding="utf-8"))


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("project")
    parser.add_argument("image")
    parser.add_argument("--reviewer", required=True)
    parser.add_argument("--result", required=True, choices=("pass", "fail"))
    parser.add_argument("--notes", default="")
    parser.add_argument("--failed-check", action="append", choices=CHECKS, default=[])
    args = parser.parse_args()

    project = Path(args.project).resolve()
    manifest_path = project / "assets" / "asset-manifest.json"
    acceptance_path = project / "assets" / "visual-acceptance.json"
    image_rel = args.image
    if image_rel.startswith("assets/style-previews/"):
        raise SystemExit("style previews are excluded from formal visual acceptance")
    image_path = (project / image_rel).resolve()
    image_path.relative_to(project)

    if not manifest_path.is_file() or not image_path.is_file():
        raise SystemExit("manifest or image file is missing")
    if args.reviewer == "ci-fixture" and os.environ.get("PLATFORM_ALLOW_TEST_ASSET_FIXTURES") != "1":
        raise SystemExit("ci-fixture reviewer is allowed only in explicit regression mode")
    if args.result == "fail" and not args.notes.strip():
        raise SystemExit("failed acceptance requires --notes")

    manifest = load_json(manifest_path)
    manifest_entries = manifest.get("required", []) + manifest.get("extra", [])
    manifest_entry = next((entry for entry in manifest_entries if entry.get("path") == image_rel), None)
    if manifest_entry is None:
        raise SystemExit(f"image is not registered in asset manifest: {image_rel}")

    actual_sha = hashlib.sha256(image_path.read_bytes()).hexdigest()
    if manifest_entry.get("sha256") != actual_sha:
        raise SystemExit(f"manifest hash mismatch: {image_rel}")

    if acceptance_path.is_file():
        acceptance = load_json(acceptance_path)
    else:
        acceptance = {"schema_version": 1, "project_slug": manifest.get("project_slug"), "entries": []}

    failed = set(args.failed_check)
    if args.result == "fail" and not failed:
        failed = set(CHECKS)
    checks = {
        name: "pass" if args.result == "pass" else "fail" if name in failed else "pending"
        for name in CHECKS
    }
    now = datetime.now(timezone.utc).isoformat(timespec="seconds")
    record = {
        "image_type": manifest_entry.get("image_type"),
        "locale": manifest_entry.get("locale"),
        "scope": manifest_entry.get("scope") or "root",
        "path": image_rel,
        "sha256": actual_sha,
        "result": args.result,
        "checks": checks,
        "reviewer": args.reviewer,
        "reviewed_at": now,
        "notes": args.notes,
    }
    entries = acceptance.setdefault("entries", [])
    for index, entry in enumerate(entries):
        if entry.get("path") == image_rel:
            entries[index] = record
            break
    else:
        entries.append(record)
    acceptance["updated_at"] = now
    acceptance_path.write_text(json.dumps(acceptance, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print(f"RECORDED path={image_rel} result={args.result} reviewer={args.reviewer}")


if __name__ == "__main__":
    main()
