#!/usr/bin/env bash
set -euo pipefail

usage() {
  echo "usage: validate-platform-project.sh [--open-source] <project-path>" >&2
}

OPEN_SOURCE=0
while [[ $# -gt 0 ]]; do
  case "$1" in
    --open-source) OPEN_SOURCE=1; shift ;;
    -h|--help) usage; exit 0 ;;
    -*) usage; exit 2 ;;
    *) break ;;
  esac
done

PROJECT_PATH="${1:-}"
if [[ -z "$PROJECT_PATH" || ! -d "$PROJECT_PATH" ]]; then
  usage
  exit 2
fi

PROJECT_PATH="$(cd "$PROJECT_PATH" && pwd)"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
status=0

run_check() {
  local label="$1"
  shift
  echo "---- $label ----"
  if "$@"; then
    echo "OK $label"
  else
    echo "FAIL $label"
    status=1
  fi
}

AGENT_VERIFIER="$PROJECT_PATH/scripts/util-verify-agent-skills.sh"
if [[ -f "$AGENT_VERIFIER" ]]; then
  run_check "Agent Skills baseline" bash "$AGENT_VERIFIER" --baseline
  run_check "Agent Skill Profiles" bash "$AGENT_VERIFIER" --profiles
else
  echo "FAIL missing scripts/util-verify-agent-skills.sh"
  status=1
fi

PROFILE_SELECTOR="$PROJECT_PATH/scripts/util-select-agent-profiles.sh"
if [[ -f "$PROFILE_SELECTOR" ]]; then
  run_check "deterministic implementation Profile selection" bash "$PROFILE_SELECTOR" \
    --surface data --stack react --motion micro --phase plan --artifact implementation
  run_check "deterministic HTML prototype Profile selection" bash "$PROFILE_SELECTOR" \
    --surface data --stack react --motion advanced --phase review --artifact prototype
else
  echo "FAIL missing scripts/util-select-agent-profiles.sh"
  status=1
fi

FRONTEND_EXPERIENCE_VERIFIER="$PROJECT_PATH/scripts/util-verify-frontend-experience.sh"
if [[ -f "$FRONTEND_EXPERIENCE_VERIFIER" ]]; then
  run_check "frontend experience contract" bash "$FRONTEND_EXPERIENCE_VERIFIER" --contract
else
  echo "FAIL missing scripts/util-verify-frontend-experience.sh"
  status=1
fi

run_check "style previews" python3 "$SCRIPT_DIR/verify-style-previews.py" "$PROJECT_PATH"
run_check "style direction" python3 "$SCRIPT_DIR/verify-style-direction.py" "$PROJECT_PATH"
run_check "assets" bash "$SCRIPT_DIR/verify-assets.sh" "$PROJECT_PATH"
run_check "visual acceptance" python3 "$SCRIPT_DIR/verify-visual-acceptance.py" "$PROJECT_PATH"

baseline_args=(--strict)
if [[ "$OPEN_SOURCE" -eq 1 ]]; then
  baseline_args+=(--open-source)
fi
run_check "structural baseline" bash "$SCRIPT_DIR/check-project-baseline.sh" "${baseline_args[@]}" "$PROJECT_PATH"

readmes=("$PROJECT_PATH/README.md")
for package_kind in front mobile server; do
  package_readme="$(find "$PROJECT_PATH" -mindepth 2 -maxdepth 2 -type f -path "*-${package_kind}/README.md" -print -quit 2>/dev/null || true)"
  if [[ -n "$package_readme" ]]; then
    readmes+=("$package_readme")
  else
    echo "FAIL missing *-${package_kind}/README.md"
    status=1
  fi
done

for readme in "${readmes[@]}"; do
  run_check "README gate: ${readme#"$PROJECT_PATH"/}" python3 "$SCRIPT_DIR/readme-gate.py" --readme "$readme"
done
if [[ -f "$PROJECT_PATH/docs/README_en.md" ]]; then
  run_check "README gate: docs/README_en.md" \
    python3 "$SCRIPT_DIR/readme-gate.py" --profile en-project --readme "$PROJECT_PATH/docs/README_en.md"
else
  echo "FAIL missing docs/README_en.md"
  status=1
fi

if [[ ! -f "$PROJECT_PATH/docker-compose.yml" ]]; then
  echo "FAIL missing docker-compose.yml"
  status=1
elif ! command -v docker >/dev/null 2>&1 || ! docker compose version >/dev/null 2>&1; then
  echo "FAIL docker compose is required for platform validation"
  status=1
else
  run_check "Docker Compose default" docker compose -f "$PROJECT_PATH/docker-compose.yml" config -q
  run_check "Docker Compose standalone-infra" docker compose -f "$PROJECT_PATH/docker-compose.yml" --profile standalone-infra config -q
fi

if [[ "$status" -eq 0 ]]; then
  echo "STATE=validation_done"
else
  echo "STATE=validation_failed"
fi

exit "$status"
