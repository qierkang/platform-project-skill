#!/usr/bin/env bash
set -euo pipefail

# 用法:
#   create-platform-project.sh <project-slug> <target-parent> [display-name] [chinese-name]
#
# 例:
#   create-platform-project.sh my-platform /path/to/parent "My Platform" "我的平台"
#
# 派生后产物:
#   <target-parent>/<project-slug>/
#       ├── <base>-front/
#       ├── <base>-mobile/
#       ├── <base>-server/
#       └── ...

PROJECT_SLUG="${1:-}"
TARGET_PARENT="${2:-}"
DISPLAY_NAME_ARG="${3:-}"
CHINESE_NAME_ARG="${4:-}"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SKILL_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
TEMPLATE_DIR="$SKILL_ROOT/assets/templates/omni-platform"

if [[ -z "$PROJECT_SLUG" || -z "$TARGET_PARENT" ]]; then
  echo "usage: create-platform-project.sh <project-slug> <target-parent> [display-name] [chinese-name]" >&2
  exit 2
fi

if [[ "$PROJECT_SLUG" != *-platform ]]; then
  echo "error: project slug should end with -platform: $PROJECT_SLUG" >&2
  exit 2
fi

if [[ ! "$PROJECT_SLUG" =~ ^[a-z0-9][a-z0-9-]*$ ]]; then
  echo "error: project slug must be lowercase kebab-case: $PROJECT_SLUG" >&2
  exit 2
fi

if [[ ! -d "$TEMPLATE_DIR" ]]; then
  echo "error: template not found: $TEMPLATE_DIR" >&2
  exit 1
fi

if [[ -L "$TARGET_PARENT/$PROJECT_SLUG" ]]; then
  echo "error: target must not be a symlink" >&2
  exit 1
fi
if find "$TEMPLATE_DIR" -type d \( -name node_modules -o -name dist -o -name tmp -o -name .git -o -name screenshots \) -prune -o -type l -print -quit | grep -q .; then
  echo "error: template contains a symlink; review before deriving" >&2
  exit 1
fi

mkdir -p "$TARGET_PARENT"
TARGET_DIR="$(cd "$TARGET_PARENT" && pwd)/$PROJECT_SLUG"

if [[ -e "$TARGET_DIR" && -n "$(find "$TARGET_DIR" -mindepth 1 -maxdepth 1 -print -quit 2>/dev/null)" ]]; then
  echo "error: target directory exists and is not empty: $TARGET_DIR" >&2
  exit 1
fi

mkdir -p "$TARGET_DIR"
rsync -a --delete \
  --exclude ".DS_Store" \
  --exclude "node_modules" \
  --exclude "dist" \
  --exclude "tmp" \
  --exclude "/screenshots" \
  --exclude "pnpm-lock.yaml" \
  --exclude "yarn.lock" \
  --exclude "package-lock.json" \
  "$TEMPLATE_DIR/" "$TARGET_DIR/"

# 把 Spec Kit bootstrap 保留在派生项目内，避免自然语言路由依赖当前电脑的 skill 源码路径。
for helper in ensure-spec-kit.sh spec_kit_bootstrap.py project_safety.py; do
  cp "$SKILL_ROOT/scripts/$helper" "$TARGET_DIR/scripts/$helper"
done
chmod +x "$TARGET_DIR/scripts/ensure-spec-kit.sh"

SKILL_VERSION="$(awk '$1 == "version:" {gsub(/"/, "", $2); print $2; exit}' "$SKILL_ROOT/SKILL.md")"
if [[ -z "$SKILL_VERSION" ]]; then
  echo "error: unable to read platform-project-skill version" >&2
  exit 1
fi
node - "$TARGET_DIR/.agents/skills/manifest.json" "$SKILL_VERSION" <<'NODE_SKILL_VERSION'
const fs = require('node:fs')
const file = process.argv[2]
const version = process.argv[3]
const manifest = JSON.parse(fs.readFileSync(file, 'utf8'))
manifest.generator.version = version
fs.writeFileSync(file, JSON.stringify(manifest, null, 2) + '\n')
NODE_SKILL_VERSION

BASE_SLUG="${PROJECT_SLUG%-platform}"
BASE_SLUG_UNDERSCORE="$(printf '%s' "$BASE_SLUG" | tr '-' '_')"
SLUG_UNDERSCORE="${BASE_SLUG_UNDERSCORE}_platform"

front_slug="${BASE_SLUG}-front"
mobile_slug="${BASE_SLUG}-mobile"
server_slug="${BASE_SLUG}-server"

# 显示名: 缺省时把 base slug 转成 Title Case
if [[ -z "$DISPLAY_NAME_ARG" ]]; then
  DISPLAY_NAME="$(printf '%s' "$BASE_SLUG" | awk -F'-' '{for(i=1;i<=NF;i++){$i=toupper(substr($i,1,1)) substr($i,2)} print}' OFS=' ') Platform"
else
  DISPLAY_NAME="$DISPLAY_NAME_ARG"
fi

# 中文名: 缺省时复用 PROJECT_SLUG 作为中文识别（用户应显式提供，避免空中文名）
if [[ -z "$CHINESE_NAME_ARG" ]]; then
  CHINESE_NAME="$PROJECT_SLUG"
  echo "warning: chinese name not provided, falling back to slug: $CHINESE_NAME" >&2
else
  CHINESE_NAME="$CHINESE_NAME_ARG"
fi

# 1) 重命名子工程目录
[[ -d "$TARGET_DIR/omni-platform-front" ]]  && mv "$TARGET_DIR/omni-platform-front"  "$TARGET_DIR/$front_slug"
[[ -d "$TARGET_DIR/omni-platform-mobile" ]] && mv "$TARGET_DIR/omni-platform-mobile" "$TARGET_DIR/$mobile_slug"
[[ -d "$TARGET_DIR/omni-platform-server" ]] && mv "$TARGET_DIR/omni-platform-server" "$TARGET_DIR/$server_slug"

# 2) 重命名 assets 子目录
[[ -d "$TARGET_DIR/assets/omni-platform-front" ]]  && mv "$TARGET_DIR/assets/omni-platform-front"  "$TARGET_DIR/assets/$front_slug"
[[ -d "$TARGET_DIR/assets/omni-platform-mobile" ]] && mv "$TARGET_DIR/assets/omni-platform-mobile" "$TARGET_DIR/assets/$mobile_slug"
[[ -d "$TARGET_DIR/assets/omni-platform-server" ]] && mv "$TARGET_DIR/assets/omni-platform-server" "$TARGET_DIR/assets/$server_slug"

# 3) 字面量替换：不把用户输入拼进 Perl 或 Shell 表达式。
python3 - "$TARGET_DIR" "$front_slug" "$mobile_slug" "$server_slug" "$SLUG_UNDERSCORE" "$PROJECT_SLUG" "$CHINESE_NAME" "$DISPLAY_NAME" <<'PY_RENAME'
import json, sys
from pathlib import Path
root = Path(sys.argv[1])
replacements = list(zip(("omni-platform-front", "omni-platform-mobile", "omni-platform-server", "omni_platform", "omni-platform", "通用平台项目初始化模板", "Omni Platform"), sys.argv[2:]))
def replace(text):
    for source, target in replacements:
        text = text.replace(source, target)
    return text
def structured(value):
    if isinstance(value, str):
        return replace(value)
    if isinstance(value, list):
        return [structured(item) for item in value]
    if isinstance(value, dict):
        return {replace(key): structured(item) for key, item in value.items()}
    return value
for file in root.rglob('*'):
    if not file.is_file() or file.suffix in ('.png','.jpg','.jpeg','.webp','.gif','.pdf','.zip','.ico','.woff','.woff2','.ttf','.otf','.mp4','.mp3','.lock') or file.name in ('pnpm-lock.yaml','yarn.lock','package-lock.json'):
        continue
    try:
        old = file.read_text(encoding='utf-8')
    except UnicodeDecodeError:
        continue
    new = replace(old)
    if new != old:
        if file.suffix == '.json':
            new = json.dumps(structured(json.loads(old)), ensure_ascii=False, indent=2) + '\n'
        file.write_text(new, encoding='utf-8')
PY_RENAME

# 4) 更新 VERSION.md 元数据
if [[ -f "$TARGET_DIR/VERSION.md" ]]; then
  cat > "$TARGET_DIR/VERSION.md" <<EOF
# ${DISPLAY_NAME} (Derived from omni-platform)

- Project slug: \`${PROJECT_SLUG}\`
- Display name: \`${DISPLAY_NAME}\`
- Chinese name: \`${CHINESE_NAME}\`
- Derived from: \`omni-platform\` (platform-project-skill)
- Derived date: \`$(date +%F)\`
- Next: run \`pnpm install\` then \`docker compose config -q\` to verify.
EOF
fi

# 5) 重置 graphify 占位报告
if [[ -f "$TARGET_DIR/graphify-out/GRAPH_REPORT.md" ]]; then
  cat > "$TARGET_DIR/graphify-out/GRAPH_REPORT.md" <<EOF
# Graph Report - ${PROJECT_SLUG}

> 派生后占位报告。请运行 \`python3 -c "from graphify.watch import _rebuild_code; from pathlib import Path; _rebuild_code(Path('.'))"\` 或对应 graphify 命令重新生成。
EOF
fi

# 6) 删除母版自带的 PNG（这些是占位图，必须由 image_gen 替换），保留目录骨架
if [[ -d "$TARGET_DIR/assets" ]]; then
  find "$TARGET_DIR/assets" -type f -name "*.png" -delete
fi

# 7) 创建简体中文资产目录（默认不派生英文图片目录）
mkdir -p \
  "$TARGET_DIR/assets/platform/cognition/zh-CN" \
  "$TARGET_DIR/assets/platform/architecture/zh-CN" \
  "$TARGET_DIR/assets/platform/design/zh-CN" \
  "$TARGET_DIR/assets/$front_slug/design/zh-CN" \
  "$TARGET_DIR/assets/$front_slug/screenshots/zh-CN" \
  "$TARGET_DIR/assets/$mobile_slug/design/zh-CN" \
  "$TARGET_DIR/assets/$mobile_slug/screenshots/zh-CN" \
  "$TARGET_DIR/assets/$server_slug/architecture/zh-CN" \
  "$TARGET_DIR/assets/$server_slug/design/zh-CN"

# 8) 生成 .asset-todo.json（根 README 5 类简体中文认知图；子项目图按需）
cat > "$TARGET_DIR/assets/.asset-todo.json" <<EOF
{
  "schema_version": 2,
  "project_slug": "${PROJECT_SLUG}",
  "created_at": "$(date -u +%FT%TZ)",
  "required": [
    { "image_type": "project-hero",                         "locale": "zh-CN", "path": "assets/platform/cognition/zh-CN/${PROJECT_SLUG}-project-hero.png" },
    { "image_type": "business-collaboration-flow",          "locale": "zh-CN", "path": "assets/platform/cognition/zh-CN/${PROJECT_SLUG}-business-collaboration-flow.png" },
    { "image_type": "system-architecture",                  "locale": "zh-CN", "path": "assets/platform/cognition/zh-CN/${PROJECT_SLUG}-system-architecture.png" },
    { "image_type": "ticket-status-flow",                   "locale": "zh-CN", "path": "assets/platform/cognition/zh-CN/${PROJECT_SLUG}-ticket-status-flow.png" },
    { "image_type": "deployment-integration-topology",      "locale": "zh-CN", "path": "assets/platform/cognition/zh-CN/${PROJECT_SLUG}-deployment-integration-topology.png" }
  ],
  "optional": [
    { "scope": "front",  "image_type": "ui",         "paths": { "zh-CN": "assets/${front_slug}/design/zh-CN/front-ui.png" }, "prompt_files": { "zh-CN": "assets/prompts/subproject-image-prompt-zh-CN.md" } },
    { "scope": "front",  "image_type": "module-map", "paths": { "zh-CN": "assets/${front_slug}/design/zh-CN/front-module-map.png" }, "prompt_files": { "zh-CN": "assets/prompts/subproject-image-prompt-zh-CN.md" } },
    { "scope": "mobile", "image_type": "ui",         "paths": { "zh-CN": "assets/${mobile_slug}/design/zh-CN/mobile-ui.png" }, "prompt_files": { "zh-CN": "assets/prompts/subproject-image-prompt-zh-CN.md" } },
    { "scope": "mobile", "image_type": "module-map", "paths": { "zh-CN": "assets/${mobile_slug}/design/zh-CN/mobile-module-map.png" }, "prompt_files": { "zh-CN": "assets/prompts/subproject-image-prompt-zh-CN.md" } },
    { "scope": "server", "image_type": "ui",         "paths": { "zh-CN": "assets/${server_slug}/design/zh-CN/server-ui.png" }, "prompt_files": { "zh-CN": "assets/prompts/subproject-image-prompt-zh-CN.md" } },
    { "scope": "server", "image_type": "module-map", "paths": { "zh-CN": "assets/${server_slug}/architecture/zh-CN/server-module-map.png" }, "prompt_files": { "zh-CN": "assets/prompts/subproject-image-prompt-zh-CN.md" } }
  ],
  "note": "先完成5张风格预览和用户确认的 style-direction，再由 Codex 原生 imagegen 生成、登记 required 5张简体中文正式图并被中文 README 引用。默认不生成英文 README、英文图片或英文提示词。style-previews 永不登记。optional 仅在对应子项目真实需要时生成并登记到 manifest.extra。"
}
EOF

# 9) 注入项目专属的 asset-manifest.json (替换 __PROJECT_*__ 占位符)
MANIFEST="$TARGET_DIR/assets/asset-manifest.json"
STYLE_PREVIEW_MANIFEST="$TARGET_DIR/assets/style-previews/manifest.json"
python3 - "$MANIFEST" "$STYLE_PREVIEW_MANIFEST" "$PROJECT_SLUG" "$front_slug" "$mobile_slug" "$server_slug" <<'PY_MANIFEST'
import json, sys
from pathlib import Path
pairs = list(zip(('__PROJECT_SLUG__','__PROJECT_FRONT__','__PROJECT_MOBILE__','__PROJECT_SERVER__'), sys.argv[3:]))
for name in sys.argv[1:3]:
    file = Path(name)
    if not file.is_file():
        continue
    data = file.read_text()
    for source, target in pairs:
        data = data.replace(source, target)
    json.loads(data)
    file.write_text(data)
PY_MANIFEST

# 10) 创建可机读的图片人工验收记录（初始均为 pending）
python3 - "$MANIFEST" "$TARGET_DIR/assets/visual-acceptance.json" <<'PY'
import json
import sys
from pathlib import Path

manifest_path = Path(sys.argv[1])
output_path = Path(sys.argv[2])
manifest = json.loads(manifest_path.read_text(encoding="utf-8"))
checks = {
    "content_accuracy": "pending",
    "text_readability": "pending",
    "locale_consistency": "pending",
    "relationship_accuracy": "pending",
    "visual_consistency": "pending",
    "privacy_security": "pending",
    "readme_rendering": "pending",
}
entries = []
for item in manifest.get("required", []):
    entries.append({
        "image_type": item.get("image_type"),
        "locale": item.get("locale"),
        "scope": "root",
        "path": item.get("path"),
        "sha256": None,
        "result": "pending",
        "checks": checks.copy(),
        "reviewer": None,
        "reviewed_at": None,
        "notes": "",
    })
output_path.write_text(json.dumps({
    "schema_version": 1,
    "project_slug": manifest.get("project_slug"),
    "updated_at": None,
    "entries": entries,
}, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
PY

# 11) 保存已安装的托管文件指纹；将来的升级只能替换已知未改动文件。
python3 - "$TARGET_DIR" "$SKILL_VERSION" <<'PY_MANAGED'
from pathlib import Path
import hashlib, json, sys
root = Path(sys.argv[1])
files = [p for p in (root / '.agents').rglob('*') if p.is_file() and p.name not in ('manifest.json', 'platform-managed.json')]
files += [root / 'scripts' / name for name in ('ensure-spec-kit.sh', 'spec_kit_bootstrap.py', 'project_safety.py', 'util-verify-agent-skills.sh', 'util-select-agent-profiles.sh', 'util-verify-task-scope.py', 'util-verify-frontend-experience.sh')]
registry = {p.relative_to(root).as_posix(): hashlib.sha256(p.read_bytes()).hexdigest() for p in files}
(root / '.agents/platform-managed.json').write_text(json.dumps({'schema_version': 1, 'version': sys.argv[2], 'files': registry}, ensure_ascii=False, sort_keys=True, indent=2) + '\n')
PY_MANAGED

# 12) 输出结果（明确 STATE）
cat <<EOF
STATE=scaffold_done
CREATED=$TARGET_DIR
SLUG=$PROJECT_SLUG
DISPLAY_NAME=$DISPLAY_NAME
CHINESE_NAME=$CHINESE_NAME
FRONT=$front_slug
MOBILE=$mobile_slug
SERVER=$server_slug
DB_NAME=$SLUG_UNDERSCORE

ASSET_TODO=$TARGET_DIR/assets/.asset-todo.json
ASSET_MANIFEST=$TARGET_DIR/assets/asset-manifest.json
VISUAL_ACCEPTANCE=$TARGET_DIR/assets/visual-acceptance.json
STYLE_PREVIEW_MANIFEST=$TARGET_DIR/assets/style-previews/manifest.json
STYLE_DIRECTION_TEMPLATE=$TARGET_DIR/assets/style-direction.template.md
CODEBASE_MEMORY=optional_project_local_not_installed

WARN scaffold 完成 ≠ 初始化完成。还差 6 步:
  1) 跑项目内 Agent baseline、Profile 和前端体验契约校验，确认路由与门禁可用
  2) 为同一项目概览生成5张 16:9 normal/1K 风格预览与提示词，展示后等待用户选择
  3) 一次性确认视觉选项并生成 assets/style-direction.md，达到 style_direction_done
  4) 对 .asset-todo.json.required 的5张简体中文认知图运行 Codex 原生 imagegen；落盘后用 register-asset.sh 登记
  5) 按 docs/测试与验收/checklist-图片人工验收.md 逐张正式图验收并用 record-visual-acceptance.py 留证
  6) 跑 Skill 的 validate-platform-project.sh，统一完成 Agent、风格、资产、体验、结构、README 与双 Compose 校验

NEXT_AGENT_VERIFY=bash "$TARGET_DIR/scripts/util-verify-agent-skills.sh" --baseline && bash "$TARGET_DIR/scripts/util-verify-agent-skills.sh" --profiles
NEXT_UI_PROFILE=bash "$TARGET_DIR/scripts/util-select-agent-profiles.sh" --surface data --stack react --motion micro --phase plan
NEXT_FRONTEND_EXPERIENCE=bash "$TARGET_DIR/scripts/util-verify-frontend-experience.sh" --contract
NEXT_CODEBASE_MEMORY=after explicit approval, install a verified binary under "$TARGET_DIR/.local-tools/codebase-memory-mcp/bin/" and run scripts/util-codebase-memory.sh doctor
NEXT_SPEC_KIT=for complex projects, initialize project Git if needed, then run bash "$TARGET_DIR/scripts/ensure-spec-kit.sh" "$TARGET_DIR" to review a plan; apply explicitly with --apply --expect-plan
NEXT_STYLE_PREVIEW=write assets/style-previews/project-overview-brief.md → generate five saved-prompt previews → python3 "$SKILL_ROOT/scripts/record-style-preview.py" ... → verify-style-previews.py → show and wait
NEXT_STYLE_DIRECTION=after user selection, create assets/style-direction.md → python3 "$SKILL_ROOT/scripts/verify-style-direction.py" "$TARGET_DIR"
NEXT_GENERATE=after style_direction_done, for each assets/.asset-todo.json.required item: Codex native imagegen → bash "$SKILL_ROOT/scripts/register-asset.sh" "$TARGET_DIR" <image-path> <saved-prompt-path>
NEXT_VISUAL_ACCEPTANCE=python3 "$SKILL_ROOT/scripts/record-visual-acceptance.py" "$TARGET_DIR" <image-path> --reviewer <name> --result pass
NEXT_VERIFY=bash "$SKILL_ROOT/scripts/validate-platform-project.sh" "$TARGET_DIR"
EOF
