#!/usr/bin/env python3
from __future__ import annotations

import argparse
import hashlib
import json
import os
import struct
from datetime import datetime, timezone
from pathlib import Path


def png_size(path: Path) -> tuple[int, int]:
    header = path.read_bytes()[:24]
    if len(header) < 24 or header[:8] != b"\x89PNG\r\n\x1a\n" or header[12:16] != b"IHDR":
        raise SystemExit(f"style preview must be a PNG with a valid IHDR header: {path}")
    return struct.unpack(">II", header[16:24])


def relative_preview_path(project: Path, value: str, kind: str) -> tuple[Path, str]:
    path = (project / value).resolve()
    try:
        rel = path.relative_to(project).as_posix()
    except ValueError as exc:
        raise SystemExit(f"{kind} must stay inside the project: {value}") from exc
    prefix = "assets/style-previews/"
    if not rel.startswith(prefix):
        raise SystemExit(f"{kind} must be under {prefix}: {rel}")
    if not path.is_file():
        raise SystemExit(f"{kind} is missing: {rel}")
    return path, rel


def main() -> None:
    parser = argparse.ArgumentParser(description="Record one low-cost style preview without registering it as a formal asset")
    parser.add_argument("project")
    parser.add_argument("--index", type=int, required=True, choices=range(1, 6))
    parser.add_argument("--image", required=True)
    parser.add_argument("--prompt", required=True)
    parser.add_argument("--style-family", required=True)
    parser.add_argument("--rendering", required=True)
    parser.add_argument("--composition", required=True)
    parser.add_argument("--palette", required=True)
    parser.add_argument("--dark-neon", action="store_true")
    parser.add_argument("--generated-by", default="image_gen")
    parser.add_argument("--started-at", required=True)
    parser.add_argument("--completed-at", required=True)
    parser.add_argument("--duration-seconds", type=float, required=True)
    parser.add_argument("--generation-mode", choices=("sequential", "parallel", "batch"), required=True)
    args = parser.parse_args()

    project = Path(args.project).resolve()
    preview_dir = project / "assets" / "style-previews"
    manifest_path = preview_dir / "manifest.json"
    brief_path = preview_dir / "project-overview-brief.md"
    if not manifest_path.is_file() or not brief_path.is_file():
        raise SystemExit("style preview manifest or project-overview-brief.md is missing")
    allow_fixture = os.environ.get("PLATFORM_ALLOW_TEST_ASSET_FIXTURES") == "1" or \
        os.environ.get("PLATFORM_ALLOW_TEST_STYLE_PREVIEW_FIXTURES") == "1"
    if args.generated_by != "image_gen" and not (args.generated_by == "ci-fixture" and allow_fixture):
        raise SystemExit("style previews must be generated_by=image_gen outside explicit regression mode")
    try:
        started = datetime.fromisoformat(args.started_at.replace("Z", "+00:00"))
        completed = datetime.fromisoformat(args.completed_at.replace("Z", "+00:00"))
    except ValueError as exc:
        raise SystemExit("started-at and completed-at must be ISO-8601 timestamps") from exc
    if started.utcoffset() is None or completed.utcoffset() is None:
        raise SystemExit("started-at and completed-at must include a timezone")
    measured_duration = (completed - started).total_seconds()
    if measured_duration <= 0 or args.duration_seconds <= 0:
        raise SystemExit("preview timing must have completed > started and duration-seconds > 0")
    if abs(args.duration_seconds - measured_duration) > 1.0:
        raise SystemExit(
            "duration-seconds must match completed-at minus started-at "
            f"within 1 second: provided={args.duration_seconds} measured={measured_duration}"
        )

    image, image_rel = relative_preview_path(project, args.image, "image")
    prompt, prompt_rel = relative_preview_path(project, args.prompt, "prompt")
    width, height = png_size(image)
    if height == 0 or abs((width / height) - (16 / 9)) > 0.03:
        raise SystemExit(f"style preview must be 16:9: {image_rel} is {width}x{height}")

    brief_sha = hashlib.sha256(brief_path.read_bytes()).hexdigest()
    prompt_text = prompt.read_text(encoding="utf-8")
    if brief_sha not in prompt_text:
        raise SystemExit(f"prompt must reference the current project overview brief sha256: {prompt_rel}")

    manifest = json.loads(manifest_path.read_text(encoding="utf-8"))
    entries = manifest.get("entries", [])
    if len(entries) != 5:
        raise SystemExit("style preview manifest must contain exactly five entries")
    entry = next((item for item in entries if item.get("index") == args.index), None)
    if entry is None:
        raise SystemExit(f"style preview manifest has no index {args.index}")

    entry.update({
        "style_family": args.style_family.strip(),
        "rendering": args.rendering.strip(),
        "composition": args.composition.strip(),
        "palette": args.palette.strip(),
        "dark_neon": bool(args.dark_neon),
        "aspect_ratio": "16:9",
        "quality": "normal",
        "image_size": "1K",
        "content_brief": "assets/style-previews/project-overview-brief.md",
        "content_sha256": brief_sha,
        "image_path": image_rel,
        "prompt_path": prompt_rel,
        "image_sha256": hashlib.sha256(image.read_bytes()).hexdigest(),
        "generated_by": args.generated_by,
        "generated_at": datetime.now(timezone.utc).isoformat(timespec="seconds"),
        "started_at": args.started_at,
        "completed_at": args.completed_at,
        "duration_seconds": round(measured_duration, 3),
    })
    manifest["updated_at"] = datetime.now(timezone.utc).isoformat(timespec="seconds")
    manifest["generation_mode"] = args.generation_mode
    complete = [item for item in entries if item.get("started_at") and item.get("completed_at") and item.get("duration_seconds")]
    if len(complete) == 5:
        starts = [datetime.fromisoformat(item["started_at"].replace("Z", "+00:00")) for item in complete]
        ends = [datetime.fromisoformat(item["completed_at"].replace("Z", "+00:00")) for item in complete]
        durations = [float(item["duration_seconds"]) for item in complete]
        manifest["timing"] = {
            "total_wall_time_seconds": round((max(ends) - min(starts)).total_seconds(), 3),
            "sum_generation_seconds": round(sum(durations), 3),
            "average_generation_seconds": round(sum(durations) / 5, 3),
        }
    manifest_path.write_text(json.dumps(manifest, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print(f"RECORDED style_preview={args.index} image={image_rel}")


if __name__ == "__main__":
    main()
