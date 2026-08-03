#!/usr/bin/env bash
set -euo pipefail

FULL=0
if [[ "${1:-}" == "--full" ]]; then
  FULL=1
elif [[ -n "${1:-}" ]]; then
  echo "usage: run-derived-regression.sh [--full]" >&2
  exit 2
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SKILL_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
WORK_ROOT="$SKILL_ROOT/tmp/derived-regression"
PROJECT="$WORK_ROOT/regression-demo-platform"
GLOBAL_CONFIG="${CODEX_HOME:-$HOME/.codex}/config.toml"

hash_file() {
  python3 - "$1" <<'PY'
from hashlib import sha256
from pathlib import Path
import sys
path = Path(sys.argv[1])
print(sha256(path.read_bytes()).hexdigest() if path.is_file() else "MISSING")
PY
}

expect_failure() {
  local expected="$1"
  shift
  local output
  set +e
  output="$("$@" 2>&1)"
  local rc=$?
  set -e
  if [[ "$rc" -eq 0 || "$output" != *"$expected"* ]]; then
    printf '%s\n' "$output" >&2
    echo "FAIL expected non-zero result containing: $expected" >&2
    exit 1
  fi
}

[[ "$WORK_ROOT" == "$SKILL_ROOT/tmp/"* ]] || { echo "unsafe regression path" >&2; exit 1; }
rm -rf "$WORK_ROOT"
mkdir -p "$WORK_ROOT"
before_global_hash="$(hash_file "$GLOBAL_CONFIG")"

echo "==> Bash and Python syntax"
while IFS= read -r script; do bash -n "$script"; done < <(
  find "$SKILL_ROOT/scripts" "$SKILL_ROOT/assets/templates/omni-platform" -type f -name '*.sh' -print
)
python3 -m py_compile \
  "$SKILL_ROOT/scripts/readme-gate.py" \
  "$SKILL_ROOT/scripts/record-visual-acceptance.py" \
  "$SKILL_ROOT/scripts/verify-visual-acceptance.py"

echo "==> Derive a real project"
bash "$SCRIPT_DIR/create-platform-project.sh" \
  regression-demo-platform "$WORK_ROOT" "Regression Demo Platform" "派生回归平台" \
  | grep -q 'STATE=scaffold_done'

test -d "$PROJECT/regression-demo-front"
test -d "$PROJECT/regression-demo-mobile"
test -d "$PROJECT/regression-demo-server"
test ! -d "$PROJECT/omni-platform-front"
test ! -f "$PROJECT/.claude/settings.json"
rg -q '"name": "regression-demo-platform"' "$PROJECT/package.json"
graphify_doctor_output="$(bash "$PROJECT/scripts/util-graphify.sh" doctor)"
[[ "$graphify_doctor_output" == *"STATE=graphify_not_built"* ]]
python3 - "$PROJECT/assets/.asset-todo.json" "$PROJECT/assets/asset-manifest.json" <<'PY'
import json, sys
from pathlib import Path
todo = json.loads(Path(sys.argv[1]).read_text(encoding="utf-8"))
manifest = json.loads(Path(sys.argv[2]).read_text(encoding="utf-8"))
assert len(todo["required"]) == 10
assert len(todo["optional"]) == 6
assert len(manifest["required"]) == 10
required_paths = {item["path"] for item in manifest["required"]}
for item in todo["optional"]:
    assert required_paths.isdisjoint(item["paths"].values())
PY
! rg -n 'codex mcp add|auto_index=true|auto_watch=true' "$PROJECT" \
  --glob '!node_modules/**' --glob '!dist/**'

! rg -n -i 'headroom|mktemp[[:space:]]+-t[[:space:]]+handoff'   "$PROJECT/.agents/skills" "$PROJECT/.agents/vendor-skills.lock.json"

echo "==> Agent Skill validation modes and deterministic Profiles"
bash "$PROJECT/scripts/util-verify-agent-skills.sh" | grep -q 'STATE=agent_ready_done'
bash "$PROJECT/scripts/util-verify-agent-skills.sh" --baseline | grep -q 'STATE=agent_ready_done'
bash "$PROJECT/scripts/util-verify-agent-skills.sh" --profiles | grep -q 'STATE=agent_ready_done'
while IFS= read -r profile; do
  bash "$PROJECT/scripts/util-verify-agent-skills.sh" --profile "$profile"     | grep -q 'STATE=agent_ready_done'
done < <(node -e 'const m=require(process.argv[1]); console.log(Object.keys(m.profiles).join("\n"))'   "$PROJECT/.agents/skills/manifest.json")

data_profile_output="$(bash "$PROJECT/scripts/util-select-agent-profiles.sh"   --surface data --stack react --motion advanced --phase review)"
[[ "$data_profile_output" == *"PROFILE=ui-enterprise-react"* ]]
[[ "$data_profile_output" == *"PROFILE=motion-gsap-advanced"* ]]
[[ "$data_profile_output" == *"PROFILE=ui-polish"* ]]
[[ "$data_profile_output" != *"PROFILE=ui-visual-premium"* ]]
micro_profile_output="$(bash "$PROJECT/scripts/util-select-agent-profiles.sh"   --surface standard --stack react --motion micro --phase build)"
[[ "$micro_profile_output" == *"PROFILE=baseline-only"* ]]
[[ "$micro_profile_output" != *"motion-gsap"* ]]
framework_neutral_output="$(bash "$PROJECT/scripts/util-select-agent-profiles.sh"   --surface data --stack other --motion none --phase plan)"
[[ "$framework_neutral_output" == *"PROFILE=ui-data-framework-neutral"* ]]
expect_failure 'STATE=profile_selection_failed' bash "$PROJECT/scripts/util-select-agent-profiles.sh"   --surface unknown --stack react --motion micro --phase build

echo "==> Frontend experience contract"
bash "$PROJECT/scripts/util-verify-frontend-experience.sh" --contract   | grep -q 'STATE=frontend_experience_contract_done'
expect_failure 'STATE=frontend_experience_failed'   bash "$PROJECT/scripts/util-verify-frontend-experience.sh"
mkdir -p "$PROJECT/screenshots"
printf '%s\n' 'CI desktop browser evidence' > "$PROJECT/screenshots/ci-frontend-desktop.txt"
printf '%s\n' 'CI mobile browser evidence' > "$PROJECT/screenshots/ci-frontend-mobile.txt"
python3 - "$PROJECT/docs/testing/frontend-experience.json" <<'PY_EXPERIENCE'
import json, sys
from datetime import datetime, timezone
from pathlib import Path
path = Path(sys.argv[1])
data = json.loads(path.read_text(encoding="utf-8"))
data.update({
    "status": "pass",
    "scope": "CI derived frontend experience fixture",
    "profiles": ["ui-enterprise-react", "ui-polish"],
    "reviewer": "ci-fixture",
    "reviewed_at": datetime.now(timezone.utc).isoformat(),
    "commands": [{"kind": "build", "command": "pnpm build", "result": "pass"}],
    "viewports": {"desktop": "pass", "mobile": "pass"},
    "evidence": [
        {"type": "browser", "path": "screenshots/ci-frontend-desktop.txt"},
        {"type": "browser", "path": "screenshots/ci-frontend-mobile.txt"}
    ]
})
data["states"] = {key: "pass" for key in data["states"]}
data["checks"] = {key: "pass" for key in data["checks"]}
path.write_text(json.dumps(data, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
PY_EXPERIENCE
expect_failure 'ci-fixture reviewer is allowed only'   bash "$PROJECT/scripts/util-verify-frontend-experience.sh"
frontend_experience_output="$(PLATFORM_ALLOW_TEST_EXPERIENCE_FIXTURES=1   bash "$PROJECT/scripts/util-verify-frontend-experience.sh")"
[[ "$frontend_experience_output" == *"STATE=frontend_experience_done"* ]]
printf '%s\n' "$frontend_experience_output"

cp "$PROJECT/.agents/vendor-skills.lock.json" "$WORK_ROOT/vendor-skills.lock.json.bak"
python3 - "$PROJECT/.agents/vendor-skills.lock.json" <<'PY_VENDOR'
import json, sys
from pathlib import Path
path = Path(sys.argv[1])
data = json.loads(path.read_text(encoding="utf-8"))
data["policy"]["provider_hooks"] = True
path.write_text(json.dumps(data, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
PY_VENDOR
expect_failure 'vendor lock policy must disable'   bash "$PROJECT/scripts/util-verify-agent-skills.sh" --profiles
mv "$WORK_ROOT/vendor-skills.lock.json.bak" "$PROJECT/.agents/vendor-skills.lock.json"
cp "$PROJECT/.agents/skills/gsap-motion/SKILL.md" "$WORK_ROOT/gsap-motion.SKILL.md.bak"
printf '%s\n' '# tampered vendor adaptation' >> "$PROJECT/.agents/skills/gsap-motion/SKILL.md"
expect_failure 'vendor local checksum mismatch: gsap-motion'   bash "$PROJECT/scripts/util-verify-agent-skills.sh" --profiles
mv "$WORK_ROOT/gsap-motion.SKILL.md.bak" "$PROJECT/.agents/skills/gsap-motion/SKILL.md"

mkdir -p "$PROJECT/.agents/skills/regression-invalid"
printf '%s\n' '# invalid regression fixture' > "$PROJECT/.agents/skills/regression-invalid/SKILL.md"
bash "$PROJECT/scripts/util-verify-agent-skills.sh" --baseline | grep -q 'STATE=agent_ready_done'
expect_failure 'STATE=agent_ready_failed' bash "$PROJECT/scripts/util-verify-agent-skills.sh"
rm -rf "$PROJECT/.agents/skills/regression-invalid"

mv "$PROJECT/.agents/skills/backend-code-review" "$WORK_ROOT/backend-code-review.bak"
expect_failure 'STATE=agent_ready_failed' bash "$PROJECT/scripts/util-verify-agent-skills.sh" --baseline
mv "$WORK_ROOT/backend-code-review.bak" "$PROJECT/.agents/skills/backend-code-review"

echo "==> Required-file and pre-asset negative gates"
mv "$PROJECT/LICENSE" "$WORK_ROOT/LICENSE.bak"
expect_failure 'STATE=baseline_failed' bash "$SCRIPT_DIR/check-project-baseline.sh" "$PROJECT"
mv "$WORK_ROOT/LICENSE.bak" "$PROJECT/LICENSE"
mv "$PROJECT/scripts/util-select-agent-profiles.sh" "$WORK_ROOT/util-select-agent-profiles.sh.bak"
expect_failure 'STATE=baseline_failed' bash "$SCRIPT_DIR/check-project-baseline.sh" "$PROJECT"
mv "$WORK_ROOT/util-select-agent-profiles.sh.bak" "$PROJECT/scripts/util-select-agent-profiles.sh"
mv "$PROJECT/docs" "$WORK_ROOT/docs.bak"
printf '%s\n' 'not a directory' > "$PROJECT/docs"
expect_failure 'STATE=baseline_failed' bash "$SCRIPT_DIR/check-project-baseline.sh" "$PROJECT"
rm "$PROJECT/docs"
mv "$WORK_ROOT/docs.bak" "$PROJECT/docs"
expect_failure 'STATE=asset_failed' bash "$SCRIPT_DIR/verify-assets.sh" "$PROJECT"

echo "==> Codebase Memory boundary rejection"
expect_failure '拒绝索引项目边界外路径' \
  bash "$PROJECT/docs/scripts/util-codebase-memory.sh" index "$WORK_ROOT/.."
expect_failure '拒绝默认索引整个项目根' \
  bash "$PROJECT/docs/scripts/util-codebase-memory.sh" index "$PROJECT"

echo "==> Explicit CI-only image fixtures"
while IFS= read -r image_path; do
  mkdir -p "$PROJECT/$(dirname "$image_path")"
  python3 - "$PROJECT/$image_path" "$image_path" <<'PY'
from pathlib import Path
import sys
Path(sys.argv[1]).write_bytes(b"\x89PNG\r\n\x1a\nCI_FIXTURE:" + sys.argv[2].encode())
PY
  bash "$SCRIPT_DIR/register-asset.sh" \
    "$PROJECT" "$image_path" --generated-by ci-fixture >/dev/null
done < <(python3 - "$PROJECT/assets/.asset-todo.json" <<'PY'
import json, sys
from pathlib import Path
data = json.loads(Path(sys.argv[1]).read_text(encoding="utf-8"))
for item in data["required"]:
    print(item["path"])
PY
)
expect_failure 'required 生成来源无效' bash "$SCRIPT_DIR/verify-assets.sh" "$PROJECT"
cp "$PROJECT/README.md" "$WORK_ROOT/README.md.bak"
python3 - "$PROJECT/README.md" <<'PY'
from pathlib import Path
import sys
path = Path(sys.argv[1])
text = path.read_text(encoding="utf-8")
path.write_text(text.replace("![项目头图]", "[项目头图]", 1), encoding="utf-8")
PY
expect_failure 'required 未被对应语言根 README 引用' \
  env PLATFORM_ALLOW_TEST_ASSET_FIXTURES=1 bash "$SCRIPT_DIR/verify-assets.sh" "$PROJECT"
mv "$WORK_ROOT/README.md.bak" "$PROJECT/README.md"
cp "$PROJECT/assets/asset-manifest.json" "$WORK_ROOT/asset-manifest.json.bak"
python3 - "$PROJECT/assets/asset-manifest.json" <<'PY'
import json, sys
from pathlib import Path
path = Path(sys.argv[1])
data = json.loads(path.read_text(encoding="utf-8"))
data["required"].pop()
path.write_text(json.dumps(data, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
PY
expect_failure 'A2. schema v2 required 必须为5类认知图×2语言' \
  env PLATFORM_ALLOW_TEST_ASSET_FIXTURES=1 bash "$SCRIPT_DIR/verify-assets.sh" "$PROJECT"
mv "$WORK_ROOT/asset-manifest.json.bak" "$PROJECT/assets/asset-manifest.json"

echo "==> Human visual acceptance evidence"
expect_failure 'STATE=visual_acceptance_failed' \
  python3 "$SCRIPT_DIR/verify-visual-acceptance.py" "$PROJECT"
first_required="$(python3 - "$PROJECT/assets/.asset-todo.json" <<'PY'
import json, sys
from pathlib import Path
print(json.loads(Path(sys.argv[1]).read_text(encoding="utf-8"))["required"][0]["path"])
PY
)"
expect_failure 'ci-fixture reviewer is allowed only' \
  python3 "$SCRIPT_DIR/record-visual-acceptance.py" "$PROJECT" "$first_required" \
    --reviewer ci-fixture --result pass
while IFS= read -r image_path; do
  PLATFORM_ALLOW_TEST_ASSET_FIXTURES=1 \
    python3 "$SCRIPT_DIR/record-visual-acceptance.py" "$PROJECT" "$image_path" \
      --reviewer ci-fixture --result pass --notes "CI-only acceptance fixture" >/dev/null
done < <(python3 - "$PROJECT/assets/.asset-todo.json" <<'PY'
import json, sys
from pathlib import Path
for item in json.loads(Path(sys.argv[1]).read_text(encoding="utf-8"))["required"]:
    print(item["path"])
PY
)
PLATFORM_ALLOW_TEST_ASSET_FIXTURES=1 \
  python3 "$SCRIPT_DIR/verify-visual-acceptance.py" "$PROJECT" \
  | grep -q 'STATE=visual_acceptance_done'
cp "$PROJECT/$first_required" "$WORK_ROOT/accepted-image.bak"
printf '%s' 'tampered-after-acceptance' >> "$PROJECT/$first_required"
expect_failure 'acceptance hash is stale' \
  env PLATFORM_ALLOW_TEST_ASSET_FIXTURES=1 \
    python3 "$SCRIPT_DIR/verify-visual-acceptance.py" "$PROJECT"
mv "$WORK_ROOT/accepted-image.bak" "$PROJECT/$first_required"
cp "$PROJECT/docs/README_en.md" "$WORK_ROOT/README_en.md.bak"
python3 - "$PROJECT/docs/README_en.md" <<'PY'
from pathlib import Path
import sys
path = Path(sys.argv[1])
path.write_text(path.read_text(encoding="utf-8").replace("## License", "## Legal", 1), encoding="utf-8")
PY
expect_failure '"License"' \
  python3 "$SCRIPT_DIR/readme-gate.py" --profile en-project --readme "$PROJECT/docs/README_en.md"
mv "$WORK_ROOT/README_en.md.bak" "$PROJECT/docs/README_en.md"

echo "==> Total validation"
PLATFORM_ALLOW_TEST_ASSET_FIXTURES=1 \
  bash "$SCRIPT_DIR/validate-platform-project.sh" "$PROJECT" \
  | tee "$WORK_ROOT/validation.log"
grep -q 'STATE=validation_done' "$WORK_ROOT/validation.log"

echo "==> Optional subproject image registration"
optional_path="assets/regression-demo-front/design/zh-CN/front-ui.png"
mkdir -p "$PROJECT/$(dirname "$optional_path")"
python3 - "$PROJECT/$optional_path" <<'PY'
from pathlib import Path
import sys
Path(sys.argv[1]).write_bytes(b"\x89PNG\r\n\x1a\nCI_FIXTURE:OPTIONAL_FRONT_UI")
PY
bash "$SCRIPT_DIR/register-asset.sh" "$PROJECT" "$optional_path" \
  --generated-by ci-fixture --image-type front-ui --locale zh-CN --scope front >/dev/null
PLATFORM_ALLOW_TEST_ASSET_FIXTURES=1 \
  python3 "$SCRIPT_DIR/record-visual-acceptance.py" "$PROJECT" "$optional_path" \
    --reviewer ci-fixture --result pass --notes "CI-only optional acceptance fixture" >/dev/null
printf '\n![管理端 UI 按需回归](../assets/regression-demo-front/design/zh-CN/front-ui.png)\n' \
  >> "$PROJECT/regression-demo-front/README.md"
PLATFORM_ALLOW_TEST_ASSET_FIXTURES=1 \
  bash "$SCRIPT_DIR/validate-platform-project.sh" "$PROJECT" \
  > "$WORK_ROOT/optional-validation.log"
grep -q 'STATE=validation_done' "$WORK_ROOT/optional-validation.log"
python3 - "$PROJECT/assets/asset-manifest.json" <<'PY'
import json, sys
from pathlib import Path
extra = json.loads(Path(sys.argv[1]).read_text(encoding="utf-8"))["extra"]
assert len(extra) == 1
assert extra[0]["image_type"] == "front-ui"
assert extra[0]["locale"] == "zh-CN"
assert extra[0]["scope"] == "front"
PY

if [[ "$FULL" -eq 1 ]]; then
  echo "==> Dependency install and build"
  command -v pnpm >/dev/null 2>&1 || { echo "FAIL pnpm is required for --full" >&2; exit 1; }
  (cd "$PROJECT" && pnpm install --no-frozen-lockfile && pnpm build)
fi

after_global_hash="$(hash_file "$GLOBAL_CONFIG")"
if [[ "$before_global_hash" != "$after_global_hash" ]]; then
  echo "FAIL global Codex config changed during regression" >&2
  exit 1
fi

echo "OK global MCP config unchanged"
echo "STATE=regression_done"
