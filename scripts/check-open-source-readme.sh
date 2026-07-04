#!/usr/bin/env bash
set -euo pipefail

# 用法:
#   check-open-source-readme.sh <project-path>
#
# 校验公开仓库派生 / 产品化 fork 的 README 交付基线：
# - 根 README 默认简体中文，并使用 open-source README 母版结构
# - docs/README_en.md 是完整英文对照，不是摘要
# - README 顶部有 social preview
# - 中文 README 引用 zh-CN 图片，英文 README 引用 en 图片
# - 所有 README 图片已登记到 assets/asset-manifest.json（由 verify-assets.sh 负责严格检查）

PROJECT_PATH="${1:-}"
if [[ -z "$PROJECT_PATH" ]]; then
  echo "usage: check-open-source-readme.sh <project-path>" >&2
  exit 2
fi
if [[ ! -d "$PROJECT_PATH" ]]; then
  echo "FAIL project path not found: $PROJECT_PATH" >&2
  exit 1
fi

PROJECT_PATH="$(cd "$PROJECT_PATH" && pwd)"

python3 - "$PROJECT_PATH" <<'PY'
import re
import sys
from pathlib import Path

root = Path(sys.argv[1])
readme = root / "README.md"
readme_en = root / "docs" / "README_en.md"
manifest = root / "assets" / "asset-manifest.json"
fails = []
warns = []
oks = []

def read(path: Path) -> str:
    try:
        return path.read_text(encoding="utf-8", errors="ignore")
    except OSError:
        return ""

if not readme.is_file():
    fails.append("README.md missing")
    root_text = ""
else:
    root_text = read(readme)
    oks.append("README.md exists")

if not readme_en.is_file():
    fails.append("docs/README_en.md missing")
    en_text = ""
else:
    en_text = read(readme_en)
    oks.append("docs/README_en.md exists")

if not manifest.is_file():
    fails.append("assets/asset-manifest.json missing")
else:
    oks.append("assets/asset-manifest.json exists")

root_required = [
    "# ",
    "<!-- Keywords:",
    "<div align=\"center\">",
    "assets/social-preview",
    "## 为什么需要",
    "## 项目概述",
    "## 核心特色",
    "## 与同类方案对比",
    "## 工作流总览",
    "## 快速开始",
    "## 功能模块",
    "## 技术栈",
    "## 系统架构",
    "## 目录结构",
    "## 命令参考",
    "## 开发指南",
    "## 开发与验证",
    "## 项目状态",
    "## 常见问题",
    "## 参与贡献",
    "## 版本说明",
    "## 致谢",
    "## Star History",
    "## 许可证",
    "## 作者",
]
for token in root_required:
    if token not in root_text:
        fails.append(f"root README missing required token: {token}")

if "Original README follows" in root_text:
    fails.append("root README uses 'Original README follows' instead of rebuilding the canonical structure")

if not re.search(r'<img\s+src="\./assets/social-preview\.(png|svg)(\?v=\d+)?"', root_text):
    fails.append("root README missing top social preview image under ./assets/social-preview.*")

if "/zh-CN/" not in root_text:
    fails.append("root README does not reference zh-CN localized README images")

if len(root_text.encode("utf-8")) < 6000:
    fails.append("root README is too short for the open-source baseline")

en_required = [
    "# ",
    "<!-- Keywords:",
    "<div align=\"center\">",
    "../assets/social-preview",
    "Why",
    "Overview",
    "Features",
    "Comparison",
    "Workflow",
    "Quick Start",
    "Modules",
    "Tech Stack",
    "Architecture",
    "Directory",
    "Commands",
    "Development Guide",
    "Validation",
    "Project Status",
    "FAQ",
    "Contributing",
    "Version",
    "Acknowledgements",
    "Star History",
    "License",
    "Author",
]
for token in en_required:
    if token not in en_text:
        fails.append(f"English README missing required token: {token}")

if "/en/" not in en_text:
    fails.append("English README does not reference en localized README images")

if len(en_text.encode("utf-8")) < 6000:
    fails.append("English README is too short; it looks like a summary instead of a counterpart")

social_png = root / "assets" / "social-preview.png"
if social_png.is_file():
    size = social_png.stat().st_size
    if size >= 1024 * 1024:
        fails.append(f"assets/social-preview.png exceeds 1 MiB: {size} bytes")
    else:
        oks.append("assets/social-preview.png is under 1 MiB")
else:
    warns.append("assets/social-preview.png missing; SVG may be acceptable for README, but GitHub social upload needs PNG")

for line in oks:
    print(f"OK {line}")
for line in warns:
    print(f"WARN {line}")
for line in fails:
    print(f"FAIL {line}")

if fails:
    print("STATE=open_source_readme_failed")
    sys.exit(1)
print("STATE=open_source_readme_done")
PY
