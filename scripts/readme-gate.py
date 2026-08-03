#!/usr/bin/env python3
from __future__ import annotations

import argparse
import json
import re
from pathlib import Path


ZH_SECTION_GROUPS = [
    ("项目概述", ["项目概述"]),
    ("核心特色", ["核心特色"]),
    ("项目状态", ["项目状态"]),
    ("功能模块", ["功能模块"]),
    ("技术栈", ["技术栈"]),
    ("系统架构", ["系统架构"]),
    ("目录结构", ["目录结构"]),
    ("快速开始", ["快速开始"]),
    ("开发指南", ["开发指南"]),
    ("开发与验证", ["开发与验证", "测试与构建"]),
    ("版本说明", ["版本说明", "Roadmap", "路线图"]),
    ("许可证", ["许可证", "License"]),
]
EN_SECTION_GROUPS = [
    ("Overview", ["Overview"]),
    ("Features", ["Features", "Core Features"]),
    ("Project Status", ["Project Status", "Status"]),
    ("Modules", ["Modules", "Components"]),
    ("Tech Stack", ["Tech Stack", "Technology"]),
    ("Architecture", ["Architecture"]),
    ("Project Structure", ["Project Structure", "Directory Structure"]),
    ("Quick Start", ["Quick Start", "Getting Started"]),
    ("Development Guide", ["Development Guide", "Development"]),
    ("Validation", ["Validation", "Testing"]),
    ("Version", ["Version", "Roadmap"]),
    ("License", ["License"]),
]

HEADING_RE = re.compile(r"^(#{1,6})\s+(.*\S)\s*$")
IMAGE_RE = re.compile(r"!\[[^\]]*\]\(([^)]+)\)")
FENCED_IMAGE_RE = re.compile(
    r"```(?:md|markdown)\s+.*?!\[[^\]]+\]\([^)]+\).*?```", re.S
)
PLACEHOLDER_TOKENS = ("{{", "}}", "TODO", "待补充")


def normalize(text: str) -> str:
    collapsed = re.sub(r"\s+", "", text).lower()
    return re.sub(r"[^0-9a-z\u4e00-\u9fff]+", "", collapsed)


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--readme", required=True)
    parser.add_argument("--profile", choices=("zh-project", "en-project"), default="zh-project")
    parser.add_argument("--min-headings", type=int)
    parser.add_argument("--min-bytes", type=int)
    args = parser.parse_args()

    readme = Path(args.readme).resolve()
    if not readme.is_file():
        print(json.dumps({"readme": str(readme), "pass": False, "error": "file not found"}, ensure_ascii=False))
        raise SystemExit(2)

    content = readme.read_text(encoding="utf-8")
    section_groups = ZH_SECTION_GROUPS if args.profile == "zh-project" else EN_SECTION_GROUPS
    min_headings = args.min_headings if args.min_headings is not None else 10
    min_bytes = args.min_bytes if args.min_bytes is not None else 2500
    headings = [
        match.group(2).strip()
        for line in content.splitlines()
        if (match := HEADING_RE.match(line.strip()))
    ]
    normalized_headings = [normalize(item) for item in headings]
    missing_sections = [
        name
        for name, aliases in section_groups
        if not any(
            any(normalize(alias) in heading for heading in normalized_headings)
            for alias in aliases
        )
    ]
    placeholder_hits = [token for token in PLACEHOLDER_TOKENS if token in content]
    fenced_images = bool(FENCED_IMAGE_RE.search(content))
    missing_images = []
    for image_path in IMAGE_RE.findall(content):
        if image_path.startswith(("http://", "https://", "#")):
            continue
        if not (readme.parent / image_path).resolve().is_file():
            missing_images.append(image_path)

    result = {
        "readme": str(readme),
        "profile": args.profile,
        "pass": (
            not missing_sections
            and not placeholder_hits
            and not fenced_images
            and not missing_images
            and content.lstrip().startswith("# ")
            and len(content.encode("utf-8")) >= min_bytes
            and len(headings) >= min_headings
        ),
        "missing_sections": missing_sections,
        "placeholder_hits": placeholder_hits,
        "fenced_images": fenced_images,
        "missing_images": missing_images,
        "heading_count": len(headings),
        "bytes": len(content.encode("utf-8")),
    }
    print(json.dumps(result, ensure_ascii=False))
    if not result["pass"]:
        raise SystemExit(2)


if __name__ == "__main__":
    main()
