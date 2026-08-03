#!/usr/bin/env bash
set -euo pipefail

# 用法:
#   register-asset.sh <project-path> <image-relative-path> [prompt-file-relative]
#     [--generated-by image_gen] [--image-type extra] [--locale zh-CN|en] [--scope front|mobile|server]
#
# 示例:
#   register-asset.sh <project> assets/platform/cognition/zh-CN/demo-platform-project-hero.png
#   register-asset.sh <project> assets/demo-front/design/zh-CN/front-ui.png --image-type front-ui --locale zh-CN --scope front
#
# 作用:
#   把指定图片登记到 <project>/assets/asset-manifest.json:
#     - 若该路径在 required 列表 → 更新对应 entry
#     - 否则 → 追加到 extra
#   同时计算 sha256，自动填 generated_at（当前时间 ISO8601）。
#   `assets/social-preview.png` 必须小于 1 MiB，避免 GitHub Settings 上传失败。
#
# 退出码:
#   0 成功；2 用法错误；1 图片不存在或 manifest 缺失

PROJECT_PATH=""
IMAGE_REL=""
PROMPT_REL=""
GENERATED_BY="image_gen"
IMAGE_TYPE=""
LOCALE=""
SCOPE=""

while [[ $# -gt 0 ]]; do
  case "$1" in
    --generated-by) GENERATED_BY="$2"; shift 2 ;;
    --image-type) IMAGE_TYPE="$2"; shift 2 ;;
    --locale) LOCALE="$2"; shift 2 ;;
    --scope) SCOPE="$2"; shift 2 ;;
    -h|--help) sed -n '1,20p' "$0"; exit 0 ;;
    *)
      if [[ -z "$PROJECT_PATH" ]]; then PROJECT_PATH="$1"
      elif [[ -z "$IMAGE_REL" ]]; then IMAGE_REL="$1"
      elif [[ -z "$PROMPT_REL" ]]; then PROMPT_REL="$1"
      else echo "error: unexpected arg: $1" >&2; exit 2; fi
      shift ;;
  esac
done

if [[ -z "$PROJECT_PATH" || -z "$IMAGE_REL" ]]; then
  echo "usage: register-asset.sh <project-path> <image-relative-path> [prompt-file-relative] [--generated-by name] [--image-type type] [--locale zh-CN|en] [--scope scope]" >&2
  exit 2
fi

PROJECT_PATH="$(cd "$PROJECT_PATH" && pwd)"
IMG_ABS="$PROJECT_PATH/$IMAGE_REL"
MANIFEST="$PROJECT_PATH/assets/asset-manifest.json"

[[ -f "$IMG_ABS" ]]    || { echo "error: image not found: $IMG_ABS" >&2; exit 1; }
[[ -f "$MANIFEST" ]]   || { echo "error: manifest not found: $MANIFEST" >&2; exit 1; }

if [[ "$IMAGE_REL" == "assets/social-preview.png" ]]; then
  size_bytes="$(wc -c < "$IMG_ABS" | tr -d '[:space:]')"
  if [[ "$size_bytes" -ge 1048576 ]]; then
    echo "error: assets/social-preview.png is too large for GitHub upload: ${size_bytes} bytes (must be < 1048576)" >&2
    exit 1
  fi
fi

python3 - "$MANIFEST" "$IMAGE_REL" "${PROMPT_REL:-}" "$GENERATED_BY" "$IMG_ABS" "$IMAGE_TYPE" "$LOCALE" "$SCOPE" <<'PY'
import hashlib, json, sys
from datetime import datetime, timezone
from pathlib import Path

manifest_path, image_rel, prompt_rel, generated_by, image_abs, image_type, locale, scope = sys.argv[1:9]
sha = hashlib.sha256(Path(image_abs).read_bytes()).hexdigest()
now = datetime.now(timezone.utc).isoformat(timespec="seconds")

m = json.loads(Path(manifest_path).read_text(encoding="utf-8"))
hit = False
for entry in m.get("required", []):
    if entry.get("path") == image_rel:
        entry["sha256"] = sha
        entry["generated_at"] = now
        entry["generated_by"] = generated_by
        if prompt_rel:
            entry["prompt_file"] = prompt_rel
        hit = True
        break
if not hit:
    for entry in m.setdefault("extra", []):
        if entry.get("path") == image_rel:
            entry["sha256"] = sha
            entry["generated_at"] = now
            entry["generated_by"] = generated_by
            entry["prompt_file"] = prompt_rel or None
            if image_type:
                entry["image_type"] = image_type
            if locale:
                entry["locale"] = locale
            if scope:
                entry["scope"] = scope
            hit = True
            break
if not hit:
    m.setdefault("extra", []).append({
        "image_type": image_type or "extra",
        "locale": locale or None,
        "scope": scope or None,
        "path": image_rel,
        "prompt_file": prompt_rel or None,
        "sha256": sha,
        "generated_at": now,
        "generated_by": generated_by,
    })
if m.get("generated_at") is None:
    m["generated_at"] = now
Path(manifest_path).write_text(json.dumps(m, ensure_ascii=False, indent=2), encoding="utf-8")
print(f"REGISTERED path={image_rel} sha={sha[:12]}")
PY
