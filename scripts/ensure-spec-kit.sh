#!/usr/bin/env bash
set -euo pipefail

# 在已有项目中安全补齐 Spec Kit 项目结构。
# 只创建缺失的 Spec Kit 文件，不覆盖已有 spec/plan/tasks/constitution。
# 用法：ensure-spec-kit.sh <project-path> [--dry-run]

PROJECT_PATH=""
DRY_RUN=0
while [[ $# -gt 0 ]]; do
  case "$1" in
    --dry-run) DRY_RUN=1; shift ;;
    -h|--help)
      sed -n '1,12p' "$0"
      exit 0
      ;;
    *)
      if [[ -z "$PROJECT_PATH" ]]; then
        PROJECT_PATH="$1"
      else
        echo "error: unexpected argument: $1" >&2
        exit 2
      fi
      shift
      ;;
  esac
done

if [[ -z "$PROJECT_PATH" || ! -d "$PROJECT_PATH" ]]; then
  echo "usage: ensure-spec-kit.sh <project-path> [--dry-run]" >&2
  exit 2
fi

PROJECT_PATH="$(cd "$PROJECT_PATH" && pwd)"
if ! command -v specify >/dev/null 2>&1; then
  echo "error: specify CLI not found; install specify-cli before bootstrapping Spec Kit" >&2
  exit 1
fi

run() {
  if [[ "$DRY_RUN" -eq 1 ]]; then
    printf '[DRY-RUN]'
    printf ' %q' "$@"
    printf '\n'
  else
    "$@"
  fi
}

if [[ ! -d "$PROJECT_PATH/.specify" ]]; then
  run bash -c "cd \"$PROJECT_PATH\" && specify init --here --force --non-interactive --integration codex --ignore-agent-tools"
else
  echo "KEEP $PROJECT_PATH/.specify (already exists)"
fi

install_integration() {
  local key="$1"
  if [[ "$DRY_RUN" -eq 1 ]]; then
    echo "[DRY-RUN] specify integration install $key (when missing)"
    return 0
  fi
  local temp_log
  temp_log="$(mktemp "/tmp/specify-install-$key.XXXXXX")"
  if ! (cd "$PROJECT_PATH" && specify integration install "$key" >"$temp_log" 2>&1); then
    if ! (cd "$PROJECT_PATH" && specify integration status --json | grep -q "\"$key\""); then
      cat "$temp_log" >&2
      exit 1
    fi
  fi
}

install_integration codex
install_integration claude

if [[ "$DRY_RUN" -eq 1 ]]; then
  echo 'DRY_RUN=1'
else
  (cd "$PROJECT_PATH" && specify integration status --json)
fi

echo "SPEC_KIT_PROJECT=$PROJECT_PATH"
echo "SPEC_KIT_READY=1"
