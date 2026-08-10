#!/usr/bin/env python3
from __future__ import annotations

import hashlib
import json
import os
import re
import struct
import sys
from datetime import datetime
from pathlib import Path


def fail(messages: list[str]) -> None:
    for message in messages:
        print(f"FAIL {message}")
    print("STATE=style_preview_failed")
    raise SystemExit(1)


def frontmatter(path: Path) -> dict[str, str]:
    if not path.is_file():
        return {}
    lines = path.read_text(encoding="utf-8").splitlines()
    if not lines or lines[0].strip() != "---":
        return {}
    result: dict[str, str] = {}
    for line in lines[1:]:
        if line.strip() == "---":
            break
        if ":" in line and not line.startswith((" ", "\t")):
            key, value = line.split(":", 1)
            result[key.strip()] = value.strip().strip('"\'')
    return result


def png_size(path: Path) -> tuple[int, int] | None:
    header = path.read_bytes()[:24]
    if len(header) < 24 or header[:8] != b"\x89PNG\r\n\x1a\n" or header[12:16] != b"IHDR":
        return None
    return struct.unpack(">II", header[16:24])


SKIP_WALK_DIRS = {
    ".git", ".next", ".cache", ".turbo", ".venv", "build", "coverage",
    "dist", "node_modules", "screenshots", "tmp",
}


def production_readme_leaks(project: Path) -> list[str]:
    leaks: list[str] = []
    for root, dirs, files in os.walk(project):
        root_path = Path(root)
        rel_root = root_path.relative_to(project)
        dirs[:] = [
            name for name in dirs
            if name not in SKIP_WALK_DIRS
            and not (rel_root.parts == ("assets",) and name == "style-previews")
        ]
        for name in files:
            if not (name.startswith("README") and name.endswith(".md")):
                continue
            readme = root_path / name
            text = readme.read_text(encoding="utf-8", errors="ignore")
            if re.search(r"!\[[^\]]*\]\([^)]*assets/style-previews/[^)]*\)", text):
                leaks.append(readme.relative_to(project).as_posix())
    return leaks


def project_file(project: Path, rel: str, label: str) -> tuple[Path | None, str | None]:
    if not rel or Path(rel).is_absolute():
        return None, f"{label} must be a project-relative path: {rel!r}"
    candidate = (project / rel).resolve()
    try:
        candidate.relative_to(project)
    except ValueError:
        return None, f"{label} escapes the project: {rel}"
    return candidate, None


def parse_timestamp(value: object, label: str) -> tuple[datetime | None, str | None]:
    if not isinstance(value, str):
        return None, f"{label} must be an ISO-8601 timestamp"
    try:
        parsed = datetime.fromisoformat(value.replace("Z", "+00:00"))
    except ValueError:
        return None, f"{label} must be an ISO-8601 timestamp"
    if parsed.utcoffset() is None:
        return None, f"{label} must include a timezone"
    return parsed, None


def main() -> None:
    if len(sys.argv) != 2:
        raise SystemExit("usage: verify-style-previews.py <project-path>")
    project = Path(sys.argv[1]).resolve()
    preview_dir = project / "assets" / "style-previews"
    manifest_path = preview_dir / "manifest.json"
    direction_path = project / "assets" / "style-direction.md"

    direction = frontmatter(direction_path)
    if direction.get("preview_mode") == "skipped":
        failures = []
        if direction.get("selected_preview") != "direct":
            failures.append("skipped preview mode requires selected_preview: direct")
        if direction.get("confirmed_by") != "user":
            failures.append("skipped preview mode requires confirmed_by: user")
        if not direction.get("skip_authorization_quote"):
            failures.append("skipped preview mode requires the user's explicit authorization quote")
        leaked_readmes = production_readme_leaks(project)
        if leaked_readmes:
            failures.append(f"style previews must not be referenced by production README files: {leaked_readmes}")
        formal_manifest = project / "assets" / "asset-manifest.json"
        if formal_manifest.is_file():
            data = json.loads(formal_manifest.read_text(encoding="utf-8"))
            leaked = sorted(
                entry.get("path") for entry in data.get("required", []) + data.get("extra", [])
                if (entry.get("path") or "").startswith("assets/style-previews/")
            )
            if leaked:
                failures.append(f"style previews must not be registered as formal assets: {leaked}")
        acceptance_path = project / "assets" / "visual-acceptance.json"
        if acceptance_path.is_file():
            acceptance = json.loads(acceptance_path.read_text(encoding="utf-8"))
            leaked = sorted(
                entry.get("path") for entry in acceptance.get("entries", [])
                if (entry.get("path") or "").startswith("assets/style-previews/")
            )
            if leaked:
                failures.append(f"style previews must not enter visual acceptance: {leaked}")
        if failures:
            fail(failures)
        print("OK style preview explicitly skipped by the user and recorded in style-direction.md")
        print("STATE=style_preview_done")
        return

    failures: list[str] = []
    leaked_readmes = production_readme_leaks(project)
    if leaked_readmes:
        failures.append(f"style previews must not be referenced by production README files: {leaked_readmes}")
    if not manifest_path.is_file():
        fail(["assets/style-previews/manifest.json is missing"])
    brief_path = preview_dir / "project-overview-brief.md"
    if not brief_path.is_file():
        fail(["assets/style-previews/project-overview-brief.md is missing"])
    manifest = json.loads(manifest_path.read_text(encoding="utf-8"))
    entries = manifest.get("entries", [])
    if len(entries) != 5 or {entry.get("index") for entry in entries} != set(range(1, 6)):
        failures.append("preview manifest must contain indices 1..5 exactly once")

    brief_sha = hashlib.sha256(brief_path.read_bytes()).hexdigest()
    allow_fixture = os.environ.get("PLATFORM_ALLOW_TEST_ASSET_FIXTURES") == "1" or \
        os.environ.get("PLATFORM_ALLOW_TEST_STYLE_PREVIEW_FIXTURES") == "1"
    styles: set[str] = set()
    renderings: set[str] = set()
    compositions: set[str] = set()
    dark_neon = 0
    preview_paths: set[str] = set()
    prompt_paths: set[str] = set()
    image_hashes: set[str] = set()
    starts: list[datetime] = []
    ends: list[datetime] = []
    durations: list[float] = []

    for entry in entries:
        index = entry.get("index")
        for key in ("style_family", "rendering", "composition", "palette", "image_path", "prompt_path", "generated_at", "image_sha256", "started_at", "completed_at", "duration_seconds"):
            if not entry.get(key):
                failures.append(f"preview {index} missing {key}")
        if entry.get("aspect_ratio") != "16:9" or entry.get("quality") != "normal" or entry.get("image_size") != "1K":
            failures.append(f"preview {index} must declare 16:9 + normal + 1K")
        if entry.get("content_sha256") != brief_sha:
            failures.append(f"preview {index} does not use the current shared project brief")
        generated_by = entry.get("generated_by")
        if generated_by != "image_gen" and not (allow_fixture and generated_by == "ci-fixture"):
            failures.append(f"preview {index} has invalid generated_by={generated_by!r}")

        image_rel = entry.get("image_path", "")
        prompt_rel = entry.get("prompt_path", "")
        if not image_rel.startswith("assets/style-previews/") or not prompt_rel.startswith("assets/style-previews/"):
            failures.append(f"preview {index} paths must stay under assets/style-previews/")
            continue
        image, image_error = project_file(project, image_rel, f"preview {index} image_path")
        prompt, prompt_error = project_file(project, prompt_rel, f"preview {index} prompt_path")
        if image_error:
            failures.append(image_error)
        if prompt_error:
            failures.append(prompt_error)
        if image is None or prompt is None:
            continue
        preview_paths.add(image_rel)
        prompt_paths.add(prompt_rel)
        if not image.is_file() or not prompt.is_file():
            failures.append(f"preview {index} image or prompt is missing")
            continue
        real_image_sha = hashlib.sha256(image.read_bytes()).hexdigest()
        image_hashes.add(real_image_sha)
        if real_image_sha != entry.get("image_sha256"):
            failures.append(f"preview {index} image sha256 is stale")
        size = png_size(image)
        if size is None or size[1] == 0 or abs((size[0] / size[1]) - (16 / 9)) > 0.03:
            failures.append(f"preview {index} is not a valid 16:9 PNG")
        if brief_sha not in prompt.read_text(encoding="utf-8"):
            failures.append(f"preview {index} prompt does not reference the shared brief sha256")
        styles.add(entry.get("style_family", ""))
        renderings.add(entry.get("rendering", ""))
        compositions.add(entry.get("composition", ""))
        dark_neon += int(bool(entry.get("dark_neon")))

        started, started_error = parse_timestamp(entry.get("started_at"), f"preview {index} started_at")
        completed, completed_error = parse_timestamp(entry.get("completed_at"), f"preview {index} completed_at")
        if started_error:
            failures.append(started_error)
        if completed_error:
            failures.append(completed_error)
        duration = entry.get("duration_seconds")
        if not isinstance(duration, (int, float)) or isinstance(duration, bool) or duration <= 0:
            failures.append(f"preview {index} duration_seconds must be positive")
        elif started is not None and completed is not None:
            measured = (completed - started).total_seconds()
            if measured <= 0:
                failures.append(f"preview {index} completed_at must be after started_at")
            elif abs(float(duration) - measured) > 1.0:
                failures.append(
                    f"preview {index} duration_seconds does not match its timestamps: "
                    f"recorded={duration} measured={measured}"
                )
            starts.append(started)
            ends.append(completed)
            durations.append(float(duration))

    if len(styles - {""}) != 5:
        failures.append("five previews must use five distinct style families")
    if len(renderings - {""}) < 4 or len(compositions - {""}) < 4:
        failures.append("previews must differ in rendering and composition, not only color")
    if len(preview_paths) != 5 or len(prompt_paths) != 5:
        failures.append("five previews must use five distinct image paths and five distinct prompt paths")
    if len(image_hashes) != 5:
        failures.append("five previews must be five distinct rendered images, not repeated PNG content")
    if dark_neon > 1:
        failures.append("at most one preview may use dark navy/cyan neon styling")
    if manifest.get("generation_mode") not in {"sequential", "parallel", "batch"}:
        failures.append("preview manifest must record generation_mode")
    timing = manifest.get("timing") or {}
    for key in ("total_wall_time_seconds", "sum_generation_seconds", "average_generation_seconds"):
        if not isinstance(timing.get(key), (int, float)) or timing.get(key) <= 0:
            failures.append(f"preview timing summary missing positive {key}")
    if len(starts) == 5 and len(ends) == 5 and len(durations) == 5:
        expected_timing = {
            "total_wall_time_seconds": round((max(ends) - min(starts)).total_seconds(), 3),
            "sum_generation_seconds": round(sum(durations), 3),
            "average_generation_seconds": round(sum(durations) / 5, 3),
        }
        for key, expected in expected_timing.items():
            actual = timing.get(key)
            if isinstance(actual, (int, float)) and abs(float(actual) - expected) > 0.01:
                failures.append(f"preview timing summary {key} is stale: recorded={actual} expected={expected}")

    formal_manifest = project / "assets" / "asset-manifest.json"
    if formal_manifest.is_file():
        data = json.loads(formal_manifest.read_text(encoding="utf-8"))
        formal_paths = {entry.get("path") for entry in data.get("required", []) + data.get("extra", [])}
        overlap = sorted(preview_paths & formal_paths)
        if overlap:
            failures.append(f"style previews must not be registered as formal assets: {overlap}")
    acceptance_path = project / "assets" / "visual-acceptance.json"
    if acceptance_path.is_file():
        acceptance = json.loads(acceptance_path.read_text(encoding="utf-8"))
        accepted_paths = {entry.get("path") for entry in acceptance.get("entries", [])}
        overlap = sorted(preview_paths & accepted_paths)
        if overlap:
            failures.append(f"style previews must not enter visual acceptance: {overlap}")

    if failures:
        fail(failures)
    print(
        "OK five distinct low-cost style previews and prompt records are complete "
        f"mode={manifest.get('generation_mode')} wall={timing.get('total_wall_time_seconds')}s "
        f"average={timing.get('average_generation_seconds')}s"
    )
    print("STATE=style_preview_done")


if __name__ == "__main__":
    main()
