#!/usr/bin/env bash
set -euo pipefail

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
BIN="$PROJECT_ROOT/.local-tools/codebase-memory-mcp/bin/codebase-memory-mcp"

export CBM_CACHE_DIR="$PROJECT_ROOT/.codebase-memory/cache"
export CBM_ALLOWED_ROOT="$PROJECT_ROOT"
export CBM_WORKERS="${CBM_WORKERS:-1}"
export CBM_INDEX_SINGLE_THREAD="${CBM_INDEX_SINGLE_THREAD:-1}"
export CBM_MEM_BUDGET_MB="${CBM_MEM_BUDGET_MB:-2048}"
export CBM_INDEX_WORKER_TIMEOUT_S="${CBM_INDEX_WORKER_TIMEOUT_S:-120}"
export CBM_DIAGNOSTICS="${CBM_DIAGNOSTICS:-1}"
export TMPDIR="$PROJECT_ROOT/tmp/codebase-memory-mcp"

mkdir -p "$CBM_CACHE_DIR" "$TMPDIR"

require_binary() {
  if [[ ! -x "$BIN" ]]; then
    cat >&2 <<EOF
项目级 codebase-memory-mcp 尚未安装：$BIN
请先获得用户明确授权，再把已校验的官方二进制安装到该路径。
禁止注册全局 MCP、开启 auto_index/auto_watch 或扫描工作区根目录。
EOF
    exit 1
  fi
}

resolve_target() {
  local input="${1:-}"
  if [[ -z "$input" ]]; then
    echo "必须显式指定项目内子目录，禁止默认索引整个多项目根目录。" >&2
    exit 2
  fi

  python3 - "$PROJECT_ROOT" "$input" <<'PY'
from pathlib import Path
import sys

root = Path(sys.argv[1]).resolve()
raw = Path(sys.argv[2])
target = (raw if raw.is_absolute() else root / raw).resolve()
try:
    target.relative_to(root)
except ValueError:
    raise SystemExit(f"拒绝索引项目边界外路径：{target}")
if not target.is_dir():
    raise SystemExit(f"目标目录不存在：{target}")
if target == root:
    raise SystemExit("拒绝默认索引整个项目根；请逐个指定 front/mobile/server 等子目录")
print(target)
PY
}

usage() {
  cat <<'EOF'
用法：
  util-codebase-memory.sh doctor
  util-codebase-memory.sh index <项目内子目录> [fast|moderate|full]
  util-codebase-memory.sh list
  util-codebase-memory.sh search <项目名> <名称正则> [数量]
  util-codebase-memory.sh tool <工具名> [JSON参数]

安全约束：
  - 不负责下载二进制，不注册全局 MCP，不自动索引，不启动 watcher。
  - 缓存只写入当前项目 .codebase-memory/cache。
  - 默认单 worker、单线程、2 GiB 内存预算、120 秒 worker 超时。
  - index 必须显式指定项目内子目录。
EOF
}

case "${1:-}" in
  doctor)
    require_binary
    "$BIN" --version
    echo "PROJECT_ROOT=$PROJECT_ROOT"
    echo "CBM_CACHE_DIR=$CBM_CACHE_DIR"
    echo "CBM_ALLOWED_ROOT=$CBM_ALLOWED_ROOT"
    echo "CBM_WORKERS=$CBM_WORKERS"
    echo "CBM_INDEX_SINGLE_THREAD=$CBM_INDEX_SINGLE_THREAD"
    echo "CBM_MEM_BUDGET_MB=$CBM_MEM_BUDGET_MB"
    echo "CBM_INDEX_WORKER_TIMEOUT_S=$CBM_INDEX_WORKER_TIMEOUT_S"
    "$BIN" config list
    ;;
  index)
    target="$(resolve_target "${2:-}")"
    require_binary
    mode="${3:-fast}"
    case "$mode" in
      fast|moderate|full) ;;
      *) echo "不支持的索引模式：$mode" >&2; exit 2 ;;
    esac
    name="$(basename "$target")"
    "$BIN" cli --progress index_repository --repo-path "$target" --mode "$mode" --name "$name"
    ;;
  list)
    require_binary
    "$BIN" cli list_projects
    ;;
  search)
    require_binary
    [[ -n "${2:-}" && -n "${3:-}" ]] || { usage >&2; exit 2; }
    "$BIN" cli search_graph --project "$2" --name-pattern "$3" --limit "${4:-20}"
    ;;
  tool)
    require_binary
    [[ -n "${2:-}" ]] || { usage >&2; exit 2; }
    "$BIN" cli "$2" "${3:-{}}"
    ;;
  *)
    usage
    exit 2
    ;;
esac
