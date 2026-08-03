#!/usr/bin/env python3
from __future__ import annotations

import hashlib
import json
import os
import sys
from pathlib import Path


CHECKS = {
    "content_accuracy",
    "text_readability",
    "locale_consistency",
    "relationship_accuracy",
    "visual_consistency",
    "privacy_security",
    "readme_rendering",
}


def main() -> None:
    if len(sys.argv) != 2:
        raise SystemExit("usage: verify-visual-acceptance.py <project-path>")
    project = Path(sys.argv[1]).resolve()
    manifest_path = project / "assets" / "asset-manifest.json"
    acceptance_path = project / "assets" / "visual-acceptance.json"
    failures: list[str] = []

    if not manifest_path.is_file() or not acceptance_path.is_file():
        print("FAIL asset manifest or visual acceptance record is missing")
        print("STATE=visual_acceptance_failed")
        raise SystemExit(1)

    manifest = json.loads(manifest_path.read_text(encoding="utf-8"))
    acceptance = json.loads(acceptance_path.read_text(encoding="utf-8"))
    manifest_entries = manifest.get("required", []) + manifest.get("extra", [])
    acceptance_entries = acceptance.get("entries", [])
    records = {entry.get("path"): entry for entry in acceptance_entries}
    if len(records) != len(acceptance_entries):
        failures.append("duplicate visual acceptance paths")
    manifest_paths = {entry.get("path") for entry in manifest_entries}

    stale = set(records) - manifest_paths
    if stale:
        failures.append(f"stale acceptance records: {sorted(stale)}")

    allow_fixture = os.environ.get("PLATFORM_ALLOW_TEST_ASSET_FIXTURES") == "1"
    for entry in manifest_entries:
        rel = entry.get("path")
        record = records.get(rel)
        image = project / rel
        if record is None:
            failures.append(f"missing acceptance record: {rel}")
            continue
        if not image.is_file():
            failures.append(f"accepted image is missing: {rel}")
            continue
        actual_sha = hashlib.sha256(image.read_bytes()).hexdigest()
        if record.get("sha256") != actual_sha or entry.get("sha256") != actual_sha:
            failures.append(f"acceptance hash is stale: {rel}")
        if record.get("result") != "pass":
            failures.append(f"acceptance result is not pass: {rel}")
        checks = record.get("checks") or {}
        if set(checks) != CHECKS or any(value != "pass" for value in checks.values()):
            failures.append(f"acceptance checks incomplete: {rel}")
        reviewer = record.get("reviewer")
        if not reviewer or (reviewer == "ci-fixture" and not allow_fixture):
            failures.append(f"invalid reviewer: {rel}")
        if not record.get("reviewed_at"):
            failures.append(f"missing reviewed_at: {rel}")

    if failures:
        for failure in failures:
            print(f"FAIL {failure}")
        print("STATE=visual_acceptance_failed")
        raise SystemExit(1)

    print(f"OK {len(manifest_entries)} visual assets have current human acceptance evidence")
    print("STATE=visual_acceptance_done")


if __name__ == "__main__":
    main()
