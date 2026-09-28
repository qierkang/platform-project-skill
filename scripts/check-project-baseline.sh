#!/usr/bin/env bash
set -euo pipefail

# 用法:
#   check-project-baseline.sh [--strict|--existing] [--open-source] <project-path>
#
# 模式:
#   --strict   (默认) 严格模式 — node_modules/dist/.DS_Store 视为 FAIL
#   --existing 老项目模式 — 上述视为 WARN

MODE="strict"
OPEN_SOURCE=0
while [[ $# -gt 0 ]]; do
  case "$1" in
    --existing) MODE="existing"; shift ;;
    --strict) MODE="strict"; shift ;;
    --open-source) OPEN_SOURCE=1; shift ;;
    --) shift; break ;;
    -*) echo "usage: check-project-baseline.sh [--strict|--existing] [--open-source] <project-path>" >&2; exit 2 ;;
    *) break ;;
  esac
done

PROJECT_PATH="${1:-}"

if [[ -z "$PROJECT_PATH" ]]; then
  echo "usage: check-project-baseline.sh [--strict|--existing] [--open-source] <project-path>" >&2
  exit 2
fi

if [[ ! -d "$PROJECT_PATH" ]]; then
  echo "FAIL project path not found: $PROJECT_PATH" >&2
  exit 1
fi

PROJECT_PATH="$(cd "$PROJECT_PATH" && pwd)"
status=0
IS_PLATFORM_SCAFFOLD=0
if [[ -f "$PROJECT_PATH/pnpm-workspace.yaml" ]] && \
   find "$PROJECT_PATH" -mindepth 1 -maxdepth 1 -type d -name '*-front' -print -quit | grep -q . && \
   find "$PROJECT_PATH" -mindepth 1 -maxdepth 1 -type d -name '*-mobile' -print -quit | grep -q . && \
   find "$PROJECT_PATH" -mindepth 1 -maxdepth 1 -type d -name '*-server' -print -quit | grep -q .; then
  IS_PLATFORM_SCAFFOLD=1
fi

check_required_file() {
  local path="$1"
  if [[ -f "$PROJECT_PATH/$path" ]]; then
    echo "OK $path"
  elif [[ "$MODE" == "existing" ]]; then
    echo "WARN missing or not a file: $path"
  else
    echo "FAIL missing or not a file: $path"
    status=1
  fi
}

check_required_dir() {
  local path="$1"
  if [[ -d "$PROJECT_PATH/$path" ]]; then
    echo "OK $path"
  elif [[ "$MODE" == "existing" ]]; then
    echo "WARN missing or not a directory: $path"
  else
    echo "FAIL missing or not a directory: $path"
    status=1
  fi
}

check_absent_path() {
  local path="$1"
  if [[ ! -e "$PROJECT_PATH/$path" ]]; then
    echo "OK absent $path"
  elif [[ "$MODE" == "existing" ]]; then
    echo "WARN legacy translated path preserved in existing project: $path"
  else
    echo "FAIL generated projects are Chinese-only; remove: $path"
    status=1
  fi
}

check_required_file "README.md"
check_required_file "AGENTS.md"
if [[ -f "$PROJECT_PATH/CLAUDE.md" || -f "$PROJECT_PATH/.claude/CLAUDE.md" ]]; then
  echo "OK CLAUDE.md"
elif [[ "$MODE" == "existing" ]]; then
  echo "WARN missing CLAUDE.md"
else
  echo "FAIL missing CLAUDE.md"
  status=1
fi
# LICENSE：新项目必须存在（缺失即 FAIL），老项目降级为 WARN
if [[ -f "$PROJECT_PATH/LICENSE" || -f "$PROJECT_PATH/LICENSE.md" || -f "$PROJECT_PATH/LICENSE.txt" ]]; then
  echo "OK LICENSE"
elif [[ "$MODE" == "existing" ]]; then
  echo "WARN missing LICENSE"
else
  echo "FAIL missing LICENSE"
  status=1
fi
check_required_dir "assets"
check_required_dir "docs"

if [[ "$IS_PLATFORM_SCAFFOLD" -eq 1 ]]; then
  check_required_file ".agents/skills/manifest.json"
  check_required_file ".agents/vendor-skills.lock.json"
  check_required_file ".agents/VENDOR-NOTICES.md"
  check_required_file "scripts/util-verify-agent-skills.sh"
  check_required_file "scripts/util-verify-task-scope.py"
  check_required_file "scripts/ensure-spec-kit.sh"
  check_required_file "scripts/spec_kit_bootstrap.py"
  check_required_file "scripts/project_safety.py"
  check_required_file "scripts/util-select-agent-profiles.sh"
  check_required_file "scripts/util-verify-frontend-experience.sh"
  check_required_file "docs/README.md"
  check_required_file "docs/INDEX.md"
  check_required_dir "docs/正式需求文档"
  check_required_dir "docs/架构与设计"
  check_required_dir "docs/部署与运维"
  check_required_dir "docs/测试与验收"
  check_required_dir "docs/方案与交接"
  check_required_dir "docs/历史归档"
  check_required_dir "docs/维护脚本"
  check_required_file "docs/测试与验收/checklist-前端体验验收.md"
  check_required_file "docs/测试与验收/frontend-experience.json"
  check_required_file "docs/方案与交接/交接记录/README.md"
  check_required_file "assets/style-previews/manifest.json"
  check_required_file "assets/style-previews/README.md"
  check_required_file "assets/style-previews/project-overview-brief.template.md"
  check_required_file "assets/style-direction.template.md"
  check_absent_path "docs/README_en.md"
  check_absent_path "docs/product"
  check_absent_path "docs/engineering"
  check_absent_path "docs/delivery"
  check_absent_path "docs/testing"
  check_absent_path "docs/ai-upgrade"
  check_absent_path "assets/prompts/project-cognition-image-prompt-en.md"
  check_absent_path "assets/prompts/subproject-image-prompt-en.md"
  if find "$PROJECT_PATH/assets" -type d -name en -print -quit 2>/dev/null | grep -q .; then
    if [[ "$MODE" == "existing" ]]; then
      echo "WARN legacy English asset directories preserved in existing project"
    else
      echo "FAIL generated projects must not contain assets/**/en directories"
      status=1
    fi
  else
    echo "OK no English asset directories"
  fi
fi

child_agents_count="$(find "$PROJECT_PATH" -mindepth 2 -maxdepth 2 -type f -name 'AGENTS.md' 2>/dev/null | wc -l | tr -d ' ')"
if [[ "$IS_PLATFORM_SCAFFOLD" -eq 0 ]]; then
  echo "SKIP child AGENTS.md gate (not a generated multi-package platform scaffold)"
elif [[ "$child_agents_count" -ge 3 ]]; then
  echo "OK child AGENTS.md ($child_agents_count)"
elif [[ "$MODE" == "existing" ]]; then
  echo "WARN child AGENTS.md coverage is optional in existing mode ($child_agents_count found)"
else
  echo "FAIL expected package-level AGENTS.md files (found $child_agents_count, need at least 3)"
  status=1
fi

# ---- noise scan (SIGPIPE 安全) ----
noise_lines=()
while IFS= read -r line; do
  noise_lines+=("$line")
  if [[ "${#noise_lines[@]}" -ge 50 ]]; then
    break
  fi
done < <(find "$PROJECT_PATH" -path "$PROJECT_PATH/tmp" -prune -o \( -name ".DS_Store" -o -name "node_modules" -o -name "dist" \) -prune -print 2>/dev/null || true)

if [[ "${#noise_lines[@]}" -gt 0 ]]; then
  if [[ "$MODE" == "existing" ]]; then
    echo "WARN generated noise exists in existing project (.DS_Store/node_modules/dist)"
    printf '  %s\n' "${noise_lines[@]}"
  else
    echo "FAIL generated noise found (.DS_Store/node_modules/dist)"
    printf '  %s\n' "${noise_lines[@]}"
    status=1
  fi
else
  echo "OK no generated noise"
fi

# ---- 残留扫描 (绝对路径 + 已知其他项目名) ----
# 注意：不能把用户当前项目中文名写死进禁用词，否则会误杀真实业务项目。
FORBIDDEN_RESIDUE_PATTERN="${PLATFORM_BASELINE_FORBIDDEN_RESIDUE_PATTERN:-/Users/[a-zA-Z0-9_.-]+/\\.codex|star-billiards-platform}"
residue=()
residue_output="$(python3 - "$PROJECT_PATH" "$FORBIDDEN_RESIDUE_PATTERN" <<'PY'
import re
import subprocess
import sys
from pathlib import Path

root = Path(sys.argv[1])
pattern = re.compile(sys.argv[2])
allowed_suffixes = {".md", ".yml", ".yaml", ".json", ".ts", ".tsx", ".js", ".jsx", ".sh"}
skip_dirs = {".git", "node_modules", "dist", "graphify-out", "tmp", "governance", "references"}

try:
    output = subprocess.check_output(
        ["git", "-C", str(root), "ls-files", "--cached", "--others", "--exclude-standard", "-z"],
        stderr=subprocess.DEVNULL,
    )
    candidates = [root / item.decode() for item in output.split(b"\0") if item]
except (subprocess.CalledProcessError, FileNotFoundError):
    candidates = list(root.rglob("*"))

hits = 0
for path in candidates:
    try:
        relative = path.relative_to(root)
    except ValueError:
        continue
    if not path.is_file() or path.suffix not in allowed_suffixes:
        continue
    if any(part in skip_dirs for part in relative.parts[:-1]):
        continue
    if path.name == "check-project-baseline.sh":
        continue
    try:
        lines = path.read_text(encoding="utf-8", errors="ignore").splitlines()
    except OSError:
        continue
    for lineno, line in enumerate(lines, 1):
        if pattern.search(line):
            print(f"{path}:{lineno}:{line}")
            hits += 1
            if hits >= 30:
                raise SystemExit(0)
PY
)"
if [[ -n "$residue_output" ]]; then
  while IFS= read -r line; do
    residue+=("$line")
  done <<< "$residue_output"
fi

if [[ "${#residue[@]}" -gt 0 ]]; then
  if [[ "$MODE" == "existing" ]]; then
    echo "WARN suspected residue (absolute path / other-project names):"
    printf '  %s\n' "${residue[@]}"
  else
    echo "FAIL residue from template source (absolute path / other-project names):"
    printf '  %s\n' "${residue[@]}"
    status=1
  fi
else
  echo "OK no template-source residue"
fi

SCRIPT_DIR_LOCAL="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# ---- open-source README baseline ----
if [[ "$OPEN_SOURCE" -eq 1 ]]; then
  echo "---- check-open-source-readme ----"
  set +e
  bash "$SCRIPT_DIR_LOCAL/check-open-source-readme.sh" "$PROJECT_PATH"
  osr_status=$?
  set -e
  if [[ "$osr_status" -ne 0 ]]; then
    status=1
  fi
fi

if [[ "$status" -eq 0 ]]; then
  echo "STATE=baseline_done"
else
  echo "STATE=baseline_failed"
fi

exit "$status"
