#!/usr/bin/env bash
set -euo pipefail

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
REPORT="$PROJECT_ROOT/graphify-out/GRAPH_REPORT.md"

has_graphify() {
  python3 -c 'import graphify' >/dev/null 2>&1
}

status_report() {
  if [[ ! -f "$REPORT" ]] || grep -qE '派生后占位报告|母版自带的占位报告' "$REPORT"; then
    echo "STATE=graphify_not_built"
    return 1
  fi
  if [[ "$(wc -c < "$REPORT" | tr -d '[:space:]')" -lt 500 ]]; then
    echo "FAIL graph report is too small to provide useful architecture evidence" >&2
    echo "STATE=graphify_failed"
    return 1
  fi
  echo "REPORT=$REPORT"
  echo "STATE=graphify_ready"
}

case "${1:-}" in
  doctor)
    if has_graphify; then
      echo "GRAPHIFY=available"
    else
      echo "GRAPHIFY=unavailable"
    fi
    set +e
    status_report
    report_status=$?
    set -e
    echo "PROJECT_ROOT=$PROJECT_ROOT"
    if [[ "$report_status" -ne 0 ]]; then
      echo "Graphify is optional until explicit architecture analysis or a lifecycle checkpoint requires it."
    fi
    ;;
  status)
    status_report
    ;;
  build)
    has_graphify || { echo "FAIL Python graphify package is unavailable" >&2; exit 1; }
    echo "Explicitly rebuilding graphify for: $PROJECT_ROOT"
    (
      cd "$PROJECT_ROOT"
      python3 -c "from graphify.watch import _rebuild_code; from pathlib import Path; _rebuild_code(Path('.'))"
    )
    status_report
    ;;
  verify)
    status_report
    ;;
  *)
    echo "usage: util-graphify.sh doctor|status|build|verify" >&2
    exit 2
    ;;
esac
