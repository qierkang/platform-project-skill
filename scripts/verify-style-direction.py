#!/usr/bin/env python3
from __future__ import annotations

import json
import sys
from datetime import datetime
from pathlib import Path


REQUIRED_FIELDS = {
    "selected_preview",
    "preview_mode",
    "confirmed_by",
    "confirmed_at",
    "palette",
    "rendering",
    "mood",
    "typography",
    "text_level",
    "locales",
    "reference_images",
    "required_scope",
    "optional_scope",
    "allow_scene_layout_variation",
    "prohibited_styles",
}
REQUIRED_HEADINGS = {
    "## Project Facts",
    "## Composition",
    "## Scene Routing",
    "## Preview Prompt Paths",
    "## Final Image Rules",
}


def parse_frontmatter(text: str) -> dict[str, str]:
    lines = text.splitlines()
    if not lines or lines[0].strip() != "---":
        return {}
    data: dict[str, str] = {}
    for line in lines[1:]:
        if line.strip() == "---":
            break
        if ":" in line and not line.startswith((" ", "\t")):
            key, value = line.split(":", 1)
            data[key.strip()] = value.strip().strip('"\'')
    return data


def main() -> None:
    if len(sys.argv) != 2:
        raise SystemExit("usage: verify-style-direction.py <project-path>")
    project = Path(sys.argv[1]).resolve()
    path = project / "assets" / "style-direction.md"
    failures: list[str] = []
    if not path.is_file():
        failures.append("assets/style-direction.md is missing; wait for user selection and one-time confirmation")
    else:
        text = path.read_text(encoding="utf-8")
        data = parse_frontmatter(text)
        missing = sorted(field for field in REQUIRED_FIELDS if not data.get(field))
        if missing:
            failures.append(f"style-direction frontmatter missing values: {missing}")
        placeholders = sorted(field for field, value in data.items() if "REPLACE" in value.upper())
        if placeholders:
            failures.append(f"style-direction still contains template placeholders: {placeholders}")
        missing_headings = sorted(heading for heading in REQUIRED_HEADINGS if heading not in text)
        if missing_headings:
            failures.append(f"style-direction missing sections: {missing_headings}")
        if data.get("confirmed_by") != "user":
            failures.append("style direction must be confirmed_by: user")
        try:
            confirmed_at = datetime.fromisoformat(data.get("confirmed_at", "").replace("Z", "+00:00"))
            if confirmed_at.utcoffset() is None:
                raise ValueError
        except ValueError:
            failures.append("confirmed_at must be an ISO-8601 timestamp with timezone")
        if data.get("mood") not in {"subtle", "balanced", "bold"}:
            failures.append("mood must be subtle, balanced, or bold")
        if data.get("text_level") not in {"none", "title-only", "title-and-labels"}:
            failures.append("text_level must be none, title-only, or title-and-labels")
        if data.get("locales") != "zh-CN":
            failures.append("locales must be zh-CN; English image generation is disabled")
        if data.get("allow_scene_layout_variation") not in {"true", "false"}:
            failures.append("allow_scene_layout_variation must be true or false")
        mode = data.get("preview_mode")
        selected = data.get("selected_preview")
        if mode == "selected":
            if selected not in {"1", "2", "3", "4", "5"}:
                failures.append("selected preview mode requires selected_preview 1..5")
            manifest_path = project / "assets" / "style-previews" / "manifest.json"
            if not manifest_path.is_file():
                failures.append("selected preview mode requires the preview manifest")
            else:
                manifest = json.loads(manifest_path.read_text(encoding="utf-8"))
                entry = next((item for item in manifest.get("entries", []) if str(item.get("index")) == selected), None)
                if not entry or not entry.get("image_sha256"):
                    failures.append(f"selected preview {selected} is not a completed candidate")
                prompt_paths = [item.get("prompt_path") for item in manifest.get("entries", [])]
                missing_prompt_paths = [prompt for prompt in prompt_paths if not prompt or prompt not in text]
                if missing_prompt_paths:
                    failures.append(f"style-direction must record all five preview prompt paths: {missing_prompt_paths}")
        elif mode == "skipped":
            if selected != "direct":
                failures.append("skipped preview mode requires selected_preview: direct")
            if not data.get("skip_authorization_quote"):
                failures.append("skipped preview mode requires skip_authorization_quote")
        else:
            failures.append("preview_mode must be selected or skipped")

    if failures:
        for failure in failures:
            print(f"FAIL {failure}")
        print("STATE=style_direction_failed")
        raise SystemExit(1)
    print("OK user-confirmed project visual direction is complete")
    print("STATE=style_direction_done")


if __name__ == "__main__":
    main()
