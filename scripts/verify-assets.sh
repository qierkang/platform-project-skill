#!/usr/bin/env bash
set -euo pipefail

# 用法:
#   verify-assets.sh <project-path>
#
# 校验项 (任何一条失败 → 非零退出):
#   A. assets/asset-manifest.json 存在
#   A2. schema v2 required 与 .asset-todo.json 中确认的5类简体中文项目认知图一致
#   B. manifest.required 全部 generated_at != null
#   C. manifest 中每条记录的图片文件存在 且 sha256 匹配文件实际 hash
#   D. manifest 中每条记录的 sha256 不在 governance/template-image-hashes.json 中 (模板占位图复用)
#   E. README*.md 中所有本地图片引用 都能在 manifest (required + extra) 中找到 (杜绝孤儿图)
#   F. required 中文图必须被根 README 引用
#   G. assets/social-preview.png 小于 1 MiB，避免 GitHub Settings 上传失败
#
# 退出码:
#   0 → STATE=asset_done
#   1 → STATE=asset_failed (有 FAIL)
#   2 → 用法错误

PROJECT_PATH="${1:-}"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SKILL_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
HASH_REGISTRY="$SKILL_ROOT/governance/template-image-hashes.json"

if [[ -z "$PROJECT_PATH" ]]; then
  echo "usage: verify-assets.sh <project-path>" >&2
  exit 2
fi
if [[ ! -d "$PROJECT_PATH" ]]; then
  echo "FAIL project path not found: $PROJECT_PATH" >&2
  exit 1
fi
PROJECT_PATH="$(cd "$PROJECT_PATH" && pwd)"

if ! python3 "$SCRIPT_DIR/verify-style-previews.py" "$PROJECT_PATH"; then
  echo "FAIL formal assets require STATE=style_preview_done"
  echo "STATE=asset_failed"
  exit 1
fi
if ! python3 "$SCRIPT_DIR/verify-style-direction.py" "$PROJECT_PATH"; then
  echo "FAIL formal assets require STATE=style_direction_done"
  echo "STATE=asset_failed"
  exit 1
fi

python3 - "$PROJECT_PATH" "$HASH_REGISTRY" <<'PY'
import hashlib, json, os, re, sys
from pathlib import Path

project = Path(sys.argv[1]).resolve()
hash_registry_path = Path(sys.argv[2])
SOCIAL_PREVIEW_MAX_BYTES = 1024 * 1024
ALLOW_TEST_FIXTURES = os.environ.get("PLATFORM_ALLOW_TEST_ASSET_FIXTURES") == "1"

manifest_path = project / "assets" / "asset-manifest.json"
fails = []
warns = []
oks = []

# A: manifest 存在
if not manifest_path.is_file():
    print("FAIL A. assets/asset-manifest.json 不存在")
    print("STATE=asset_failed")
    sys.exit(1)
oks.append("A. asset-manifest.json 存在")

manifest = json.loads(manifest_path.read_text(encoding="utf-8"))
required = manifest.get("required", []) or []
extra = manifest.get("extra", []) or []

def project_asset(rel, label):
    if not isinstance(rel, str) or not rel or Path(rel).is_absolute():
        fails.append(f"{label} 必须是项目内相对路径: {rel!r}")
        return None
    candidate = (project / rel).resolve()
    try:
        normalized = candidate.relative_to(project)
    except ValueError:
        fails.append(f"{label} 越出项目边界: {rel}")
        return None
    if not normalized.parts or normalized.parts[0] != "assets":
        fails.append(f"{label} 必须位于 assets/: {rel}")
        return None
    return candidate

# A2: schema v2 根 README 5 类简体中文认知图。
# 第四类允许非工单项目在风格确认后替换为真实核心业务对象状态图，
# 因此以项目内 .asset-todo.json.required 作为已确认的资产契约，
# 同时保留4类所有平台都必须具备的认知图硬约束。
if manifest.get("schema_version") == 2:
    mandatory_types = {
        "project-hero",
        "business-collaboration-flow",
        "system-architecture",
        "deployment-integration-topology",
    }
    todo_path = project / "assets" / ".asset-todo.json"
    if not todo_path.is_file():
        fails.append("A2. schema v2 缺少 assets/.asset-todo.json，无法确认5类认知图契约")
        todo_required = []
    else:
        todo = json.loads(todo_path.read_text(encoding="utf-8"))
        todo_required = todo.get("required", []) or []
    expected_pairs = {
        (entry.get("image_type"), entry.get("locale")) for entry in todo_required
    }
    actual_pairs = {(entry.get("image_type"), entry.get("locale")) for entry in required}
    expected_types = {image_type for image_type, locale in expected_pairs if locale == "zh-CN"}
    if (
        len(todo_required) != 5
        or len(expected_pairs) != 5
        or any(locale != "zh-CN" for _, locale in expected_pairs)
        or not mandatory_types.issubset(expected_types)
    ):
        fails.append(
            "A2. .asset-todo.json.required 必须为5类简体中文认知图，"
            f"且包含固定4类: pairs={sorted(expected_pairs)}"
        )
    elif len(required) != 5 or actual_pairs != expected_pairs:
        missing = sorted(expected_pairs - actual_pairs)
        unexpected = sorted(actual_pairs - expected_pairs)
        fails.append(f"A2. schema v2 required 必须匹配已确认的5类简体中文认知图: missing={missing} unexpected={unexpected} count={len(required)}")
    elif len({entry.get("path") for entry in required}) != 5:
        fails.append("A2. schema v2 required 路径必须5项互不重复")
    else:
        oks.append("A2. 5类简体中文项目认知图契约有效")
    english_entries = [entry.get("path") for entry in required + extra if entry.get("locale") == "en"]
    if english_entries:
        fails.append(f"A4. schema v2 默认不得登记英文图片: {english_entries}")

# 模板 hash 集合
template_hashes = set()
if hash_registry_path.is_file():
    reg = json.loads(hash_registry_path.read_text(encoding="utf-8"))
    template_hashes = {e["sha256"] for e in reg.get("images", [])}

# B + C + D
for entry in required:
    rel = entry.get("path", "")
    sha = entry.get("sha256")
    generated_at = entry.get("generated_at")
    generated_by = entry.get("generated_by")
    prompt_rel = entry.get("prompt_file")
    image_abs = project_asset(rel, "B. required 图片路径")
    if image_abs is None:
        continue

    if not generated_at:
        fails.append(f"B. required 未生成: {rel} (generated_at=null)")
        continue
    if generated_by != "image_gen" and not (
        ALLOW_TEST_FIXTURES and generated_by == "ci-fixture"
    ):
        fails.append(f"B. required 生成来源无效: {rel} (generated_by={generated_by!r})")
        continue
    prompt_abs = project_asset(prompt_rel, "B. required 提示词路径") if prompt_rel else None
    if prompt_abs is None or not prompt_abs.is_file():
        fails.append(f"B. required 正式提示词缺失: {rel} prompt={prompt_rel!r}")
        continue
    if "style-direction.md" not in prompt_abs.read_text(encoding="utf-8", errors="ignore"):
        fails.append(f"B. required 提示词未继承 style-direction.md: {prompt_rel}")
        continue
    if not image_abs.is_file():
        fails.append(f"C. required 文件缺失: {rel}")
        continue
    real_sha = hashlib.sha256(image_abs.read_bytes()).hexdigest()
    if sha and sha != real_sha:
        fails.append(f"C. sha256 不匹配 {rel}: manifest={sha[:12]} actual={real_sha[:12]}")
        continue
    if real_sha in template_hashes:
        fails.append(f"D. 占位图复用 (与母版 hash 相同): {rel} sha={real_sha[:12]}")
        continue
    if rel == "assets/social-preview.png" and image_abs.stat().st_size >= SOCIAL_PREVIEW_MAX_BYTES:
        fails.append(f"G. social-preview.png 超过 1 MiB: {rel} size={image_abs.stat().st_size} max={SOCIAL_PREVIEW_MAX_BYTES - 1}")
        continue
    oks.append(f"B+C+D ok required: {rel}")

# extra 也跑 C+D
for entry in extra:
    rel = entry.get("path", "")
    sha = entry.get("sha256")
    generated_by = entry.get("generated_by")
    prompt_rel = entry.get("prompt_file")
    image_abs = project_asset(rel, "B. extra 图片路径")
    if image_abs is None:
        continue
    if generated_by != "image_gen" and not (
        ALLOW_TEST_FIXTURES and generated_by == "ci-fixture"
    ):
        fails.append(f"B. extra 生成来源无效: {rel} (generated_by={generated_by!r})")
        continue
    prompt_abs = project_asset(prompt_rel, "B. extra 提示词路径") if prompt_rel else None
    if prompt_abs is None or not prompt_abs.is_file():
        fails.append(f"B. extra 正式提示词缺失: {rel} prompt={prompt_rel!r}")
        continue
    if "style-direction.md" not in prompt_abs.read_text(encoding="utf-8", errors="ignore"):
        fails.append(f"B. extra 提示词未继承 style-direction.md: {prompt_rel}")
        continue
    if not image_abs.is_file():
        warns.append(f"extra 文件缺失（已登记）: {rel}")
        continue
    real_sha = hashlib.sha256(image_abs.read_bytes()).hexdigest()
    if sha and sha != real_sha:
        warns.append(f"extra sha256 不匹配 {rel}: manifest={sha[:12]} actual={real_sha[:12]}")
    if real_sha in template_hashes:
        fails.append(f"D. extra 占位图复用: {rel} sha={real_sha[:12]}")
    if rel == "assets/social-preview.png" and image_abs.stat().st_size >= SOCIAL_PREVIEW_MAX_BYTES:
        fails.append(f"G. social-preview.png 超过 1 MiB: {rel} size={image_abs.stat().st_size} max={SOCIAL_PREVIEW_MAX_BYTES - 1}")

# E + F: README ↔ manifest 双向校验
SKIP_DIRS = {"assets", "references", "examples", "governance",
             "node_modules", "dist", "tmp", "graphify-out", ".git"}

readme_image_refs = []  # (readme_path, image_rel_to_project)
for readme in project.rglob("README*.md"):
    if any(p in SKIP_DIRS for p in readme.relative_to(project).parts[:-1]):
        continue
    text = readme.read_text(encoding="utf-8", errors="ignore")
    for img in re.findall(r"!\[[^\]]*\]\(([^)]+)\)", text):
        if img.startswith(("http://", "https://", "#")):
            continue
        try:
            target = (readme.parent / img).resolve()
        except Exception:
            continue
        try:
            rel = target.relative_to(project)
        except ValueError:
            continue  # 跨项目引用，忽略
        readme_image_refs.append((readme.relative_to(project), str(rel)))

manifest_paths = {e["path"] for e in required + extra}
preview_manifest_paths = sorted(path for path in manifest_paths if path and path.startswith("assets/style-previews/"))
if preview_manifest_paths:
    fails.append(f"A3. style previews cannot be formal assets: {preview_manifest_paths}")

# E: 所有 README 引用必须在 manifest (去重)
seen_e = set()
for readme_rel, img_rel in readme_image_refs:
    if img_rel in manifest_paths:
        continue
    key = (str(readme_rel), img_rel)
    if key in seen_e:
        continue
    seen_e.add(key)
    fails.append(f"E. README 引用未登记: {readme_rel} → {img_rel}")

# F: 根 README 必需项必须由中文入口直接引用（extra 不强制）
refs_by_readme = {}
for readme_rel, img_rel in readme_image_refs:
    refs_by_readme.setdefault(str(readme_rel), set()).add(img_rel)
for entry in required:
    locale = entry.get("locale")
    expected_readme = "README.md" if locale == "zh-CN" else None
    if expected_readme is None:
        fails.append(f"F. required locale 无效: {entry.get('path')} locale={locale!r}")
    elif entry.get("path") not in refs_by_readme.get(expected_readme, set()):
        fails.append(f"F. required 未被对应语言根 README 引用: {expected_readme} → {entry.get('path')}")

# ---- 输出 ----
for line in oks:
    print(f"OK {line}")
for line in warns:
    print(f"WARN {line}")
for line in fails:
    print(f"FAIL {line}")

if fails:
    print("STATE=asset_failed")
    sys.exit(1)
print("STATE=asset_done")
sys.exit(0)
PY
