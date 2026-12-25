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
mkdir -p "$SKILL_ROOT/tmp"
WORK_ROOT="$(mktemp -d "$SKILL_ROOT/tmp/derived-regression.XXXXXX")"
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
before_global_hash="$(hash_file "$GLOBAL_CONFIG")"

echo "==> Bash and Python syntax"
export PYTHONDONTWRITEBYTECODE=1
while IFS= read -r script; do bash -n "$script"; done < <(
  find "$SKILL_ROOT/scripts" "$SKILL_ROOT/assets/templates/omni-platform" -type f -name '*.sh' -print
)
python3 - "$SKILL_ROOT" <<'PY_SYNTAX'
import ast, sys
from pathlib import Path
root = Path(sys.argv[1])
for base in (root / 'scripts', root / 'tests', root / 'assets/templates/omni-platform/scripts'):
    for path in base.rglob('*.py'):
        ast.parse(path.read_bytes(), filename=str(path))
PY_SYNTAX

echo "==> Upgrade safety and integration regressions"
python3 -m unittest discover -s "$SKILL_ROOT/tests" -v

echo "==> Derive a real project"
bash "$SCRIPT_DIR/create-platform-project.sh" \
  regression-demo-platform "$WORK_ROOT" "Regression Demo Platform" "派生回归平台" \
  | grep -q 'STATE=scaffold_done'

test -d "$PROJECT/regression-demo-front"
test -d "$PROJECT/regression-demo-mobile"
test -d "$PROJECT/regression-demo-server"
test ! -d "$PROJECT/omni-platform-front"
test ! -f "$PROJECT/.claude/settings.json"
test -f "$PROJECT/assets/style-previews/manifest.json"
test -f "$PROJECT/assets/style-previews/project-overview-brief.template.md"
test -f "$PROJECT/assets/style-direction.template.md"
test ! -f "$PROJECT/docs/README_en.md"
for docs_dir in 正式需求文档 架构与设计 部署与运维 测试与验收 方案与交接 历史归档 维护脚本; do
  test -d "$PROJECT/docs/$docs_dir"
  test -f "$PROJECT/docs/$docs_dir/README.md"
done
for legacy_docs_dir in product engineering delivery testing ai-upgrade; do
  test ! -e "$PROJECT/docs/$legacy_docs_dir"
done
test -f "$PROJECT/docs/README.md"
test -f "$PROJECT/docs/INDEX.md"
test ! -d "$PROJECT/assets/platform/cognition/en"
test ! -f "$PROJECT/assets/prompts/project-cognition-image-prompt-en.md"
test ! -f "$PROJECT/assets/prompts/subproject-image-prompt-en.md"
rg -q '"name": "regression-demo-platform"' "$PROJECT/package.json"
rg -q '"project_slug": "regression-demo-platform"' "$PROJECT/assets/style-previews/manifest.json"
graphify_doctor_output="$(bash "$PROJECT/scripts/util-graphify.sh" doctor)"
[[ "$graphify_doctor_output" == *"STATE=graphify_not_built"* ]]
python3 - "$PROJECT/assets/.asset-todo.json" "$PROJECT/assets/asset-manifest.json" <<'PY'
import json, sys
from pathlib import Path
todo = json.loads(Path(sys.argv[1]).read_text(encoding="utf-8"))
manifest = json.loads(Path(sys.argv[2]).read_text(encoding="utf-8"))
assert len(todo["required"]) == 5
assert len(todo["optional"]) == 6
assert len(manifest["required"]) == 5
assert {item["locale"] for item in todo["required"]} == {"zh-CN"}
assert {item["locale"] for item in manifest["required"]} == {"zh-CN"}
required_paths = {item["path"] for item in manifest["required"]}
for item in todo["optional"]:
    assert set(item["paths"]) == {"zh-CN"}
    assert set(item["prompt_files"]) == {"zh-CN"}
    assert required_paths.isdisjoint(item["paths"].values())
PY
! rg -n 'codex mcp add|auto_index=true|auto_watch=true' "$PROJECT" \
  --glob '!node_modules/**' --glob '!dist/**'

echo "==> Existing-project Chinese docs upgrade and legacy compatibility"
UPGRADE_FRESH="$WORK_ROOT/existing-upgrade-fresh"
UPGRADE_LEGACY="$WORK_ROOT/existing-upgrade-legacy"
mkdir -p "$UPGRADE_FRESH" "$UPGRADE_LEGACY/docs/ai-upgrade"
printf '# Existing demo\n' > "$UPGRADE_FRESH/README.md"
printf '{"name":"existing-demo"}\n' > "$UPGRADE_FRESH/package.json"
bash "$SCRIPT_DIR/upgrade-existing-project.sh" "$UPGRADE_FRESH" --with-platform-docs --apply >/dev/null
for docs_dir in 正式需求文档 架构与设计 部署与运维 测试与验收 方案与交接 历史归档 维护脚本; do
  test -f "$UPGRADE_FRESH/docs/$docs_dir/README.md"
done
test -f "$UPGRADE_FRESH/docs/方案与交接/AI治理记录/report-老项目AI能力升级.md"
for legacy_docs_dir in product engineering delivery testing ai-upgrade; do
  test ! -e "$UPGRADE_FRESH/docs/$legacy_docs_dir"
done
printf '# Existing legacy demo\n' > "$UPGRADE_LEGACY/README.md"
printf 'legacy-report-sentinel\n' > "$UPGRADE_LEGACY/docs/ai-upgrade/report-老项目AI能力升级.md"
bash "$SCRIPT_DIR/upgrade-existing-project.sh" "$UPGRADE_LEGACY" --apply >/dev/null
grep -q 'legacy-report-sentinel' "$UPGRADE_LEGACY/docs/ai-upgrade/report-老项目AI能力升级.md"
test ! -e "$UPGRADE_LEGACY/docs/方案与交接/AI治理记录/report-老项目AI能力升级.md"
grep -q 'docs/ai-upgrade/report-老项目AI能力升级.md' "$UPGRADE_LEGACY/START-HERE.md"

! rg -n -i 'headroom|mktemp[[:space:]]+-t[[:space:]]+handoff'   "$PROJECT/.agents/skills" "$PROJECT/.agents/vendor-skills.lock.json"

echo "==> Taste visual-direction adaptation"
test -f "$PROJECT/.agents/skills/taste-visual-direction/references/visual-direction-workflow.md"
rg -q 'references/visual-direction-workflow.md' \
  "$PROJECT/.agents/skills/taste-visual-direction/SKILL.md"
rg -q 'Design Read' \
  "$PROJECT/.agents/skills/taste-visual-direction/references/visual-direction-workflow.md"
rg -q 'Redesign - Preserve' \
  "$PROJECT/.agents/skills/taste-visual-direction/references/visual-direction-workflow.md"
rg -q '不得虚构|Do not invent' \
  "$PROJECT/.agents/skills/taste-visual-direction/references/visual-direction-workflow.md"
rg -q 'taste-visual-direction' "$PROJECT/AGENTS.md"
node - "$PROJECT/.agents/vendor-skills.lock.json" <<'NODE_TASTE_VENDOR'
const fs = require('node:fs')
const lock = JSON.parse(fs.readFileSync(process.argv[2], 'utf8'))
const taste = lock.sources.find((source) => source.id === 'taste-skill')
if (!taste) throw new Error('taste-skill vendor source is missing')
if (taste.commit !== 'e988add20dab0fa97d7a76781c48961c8184288e') {
  throw new Error('taste-skill vendor source is not pinned to the reviewed v2 snapshot')
}
for (const sourcePath of ['skills/taste-skill/SKILL.md', 'skills/taste-skill-v1/SKILL.md']) {
  if (!taste.upstream_paths.includes(sourcePath)) throw new Error('missing Taste source path: ' + sourcePath)
}
const tasteReference = 'taste-visual-direction/references/visual-direction-workflow.md'
if (!taste.local_reference_checksums?.[tasteReference]) {
  throw new Error('Taste workflow reference checksum is missing')
}
NODE_TASTE_VENDOR

echo "==> Agent Skill validation modes and deterministic Profiles"
bash "$PROJECT/scripts/util-verify-agent-skills.sh" | grep -q 'STATE=agent_ready_done'
bash "$PROJECT/scripts/util-verify-agent-skills.sh" --baseline | grep -q 'STATE=agent_ready_done'
bash "$PROJECT/scripts/util-verify-agent-skills.sh" --profiles | grep -q 'STATE=agent_ready_done'
while IFS= read -r profile; do
  bash "$PROJECT/scripts/util-verify-agent-skills.sh" --profile "$profile"     | grep -q 'STATE=agent_ready_done'
done < <(node -e 'const m=require(process.argv[1]); console.log(Object.keys(m.profiles).join("\n"))'   "$PROJECT/.agents/skills/manifest.json")

echo "==> Project-local Skill portability and global-fallback gates"
skill_version="$(awk '$1 == "version:" {gsub(/"/, "", $2); print $2; exit}' "$SKILL_ROOT/SKILL.md")"
node - "$PROJECT/.agents/skills/manifest.json" "$skill_version" <<'NODE_SKILL_ROUTING'
const fs = require('node:fs')
const manifest = JSON.parse(fs.readFileSync(process.argv[2], 'utf8'))
if (manifest.schema_version !== 3) throw new Error('Skill manifest schema must be 3')
if (manifest.generator?.name !== 'platform-project-skill') throw new Error('Skill generator provenance is missing')
if (manifest.generator?.version !== process.argv[3]) throw new Error('Skill generator version does not match the source Skill')
if (manifest.skill_routing?.automatic_scope !== 'project-local-only') throw new Error('automatic Skill scope is not project-local-only')
if (manifest.skill_routing?.allow_global_fallback !== false) throw new Error('global Skill fallback is not disabled')
if (manifest.skill_routing?.allow_explicit_global !== true) throw new Error('explicit global Skill selection is not allowed')
NODE_SKILL_ROUTING
mkdir -p "$WORK_ROOT/empty-home"
portable_skill_output="$(HOME="$WORK_ROOT/empty-home" CODEX_HOME="$WORK_ROOT/empty-home/.codex" \
  bash "$PROJECT/scripts/util-verify-agent-skills.sh" --baseline)"
[[ "$portable_skill_output" == *"SKILL_SCOPE=project-local-only"* ]]
[[ "$portable_skill_output" == *"GLOBAL_FALLBACK=disabled"* ]]
[[ "$portable_skill_output" == *"STATE=agent_ready_done"* ]]
cp "$PROJECT/.agents/skills/manifest.json" "$WORK_ROOT/skill-manifest.valid.json"
node - "$PROJECT/.agents/skills/manifest.json" <<'NODE_ENABLE_GLOBAL_FALLBACK'
const fs = require('node:fs')
const file = process.argv[2]
const manifest = JSON.parse(fs.readFileSync(file, 'utf8'))
manifest.skill_routing.allow_global_fallback = true
fs.writeFileSync(file, JSON.stringify(manifest, null, 2) + '\n')
NODE_ENABLE_GLOBAL_FALLBACK
expect_failure 'manifest skill_routing.allow_global_fallback must be false' \
  bash "$PROJECT/scripts/util-verify-agent-skills.sh" --baseline
mv "$WORK_ROOT/skill-manifest.valid.json" "$PROJECT/.agents/skills/manifest.json"
skill_routing_score_output="$(bash "$SCRIPT_DIR/score-skill-routing.sh" "$PROJECT")"
[[ "$skill_routing_score_output" == *"QUALITY_SCORE=100/100"* ]]
[[ "$skill_routing_score_output" == *"STATE=skill_routing_score_done"* ]]

data_profile_output="$(bash "$PROJECT/scripts/util-select-agent-profiles.sh"   --surface data --stack react --motion advanced --phase review)"
[[ "$data_profile_output" == *"PROFILE=ui-enterprise-react"* ]]
[[ "$data_profile_output" == *"PROFILE=motion-gsap-advanced"* ]]
[[ "$data_profile_output" == *"PROFILE=ui-polish"* ]]
[[ "$data_profile_output" != *"PROFILE=ui-visual-premium"* ]]
[[ "$data_profile_output" != *"SKILL=taste-visual-direction"* ]]
brand_profile_output="$(bash "$PROJECT/scripts/util-select-agent-profiles.sh" \
  --surface brand --stack react --motion micro --phase plan)"
[[ "$brand_profile_output" == *"PROFILE=ui-visual-premium"* ]]
[[ "$brand_profile_output" == *"SKILL=taste-visual-direction"* ]]
micro_profile_output="$(bash "$PROJECT/scripts/util-select-agent-profiles.sh"   --surface standard --stack react --motion micro --phase build)"
[[ "$micro_profile_output" == *"PROFILE=ui-interaction-components"* ]]
[[ "$micro_profile_output" == *"SKILL=frontend-interaction-components"* ]]
[[ "$micro_profile_output" != *"motion-gsap"* ]]
framework_neutral_output="$(bash "$PROJECT/scripts/util-select-agent-profiles.sh"   --surface data --stack other --motion none --phase plan)"
[[ "$framework_neutral_output" == *"PROFILE=ui-data-framework-neutral"* ]]
prototype_profile_output="$(bash "$PROJECT/scripts/util-select-agent-profiles.sh" \
  --surface data --stack react --motion advanced --phase review --artifact prototype)"
[[ "$prototype_profile_output" == *"PROFILE=ui-prototype-html"* ]]
[[ "$prototype_profile_output" == *"SKILL=baoyu-design-prototyping"* ]]
[[ "$prototype_profile_output" != *"SKILL=frontend-development"* ]]
[[ "$prototype_profile_output" != *"PROFILE=motion-gsap"* ]]
[[ "$prototype_profile_output" != *"PROFILE=motion-gsap-advanced"* ]]
[[ "$prototype_profile_output" != *"PROFILE=ui-polish"* ]]
[[ "$prototype_profile_output" != *"PROFILE=ui-interaction-components"* ]]
[[ "$prototype_profile_output" != *"SKILL=frontend-interaction-components"* ]]
design_system_profile_output="$(bash "$PROJECT/scripts/util-select-agent-profiles.sh" \
  --surface brand --stack other --motion none --phase plan --artifact design-system)"
[[ "$design_system_profile_output" == *"PROFILE=ui-prototype-html"* ]]
[[ "$design_system_profile_output" != *"PROFILE=ui-visual-premium"* ]]
expect_failure 'STATE=profile_selection_failed' bash "$PROJECT/scripts/util-select-agent-profiles.sh"   --surface unknown --stack react --motion micro --phase build
expect_failure 'STATE=profile_selection_failed' bash "$PROJECT/scripts/util-select-agent-profiles.sh" \
  --surface data --stack react --motion micro --phase plan --artifact unknown

echo "==> Frontend experience contract"
bash "$PROJECT/scripts/util-verify-frontend-experience.sh" --contract   | grep -q 'STATE=frontend_experience_contract_done'
expect_failure 'STATE=frontend_experience_failed'   bash "$PROJECT/scripts/util-verify-frontend-experience.sh"
mkdir -p "$PROJECT/screenshots"
printf '%s\n' 'CI desktop browser evidence' > "$PROJECT/screenshots/ci-frontend-desktop.txt"
printf '%s\n' 'CI mobile browser evidence' > "$PROJECT/screenshots/ci-frontend-mobile.txt"
python3 - "$PROJECT/docs/测试与验收/frontend-experience.json" <<'PY_EXPERIENCE'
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
cp "$PROJECT/.agents/vendor-skills.lock.json" "$WORK_ROOT/vendor-skills.reference-path.json.bak"
python3 - "$PROJECT/.agents/vendor-skills.lock.json" <<'PY_VENDOR_REFERENCE_PATH'
import json, sys
from pathlib import Path
path = Path(sys.argv[1])
data = json.loads(path.read_text(encoding="utf-8"))
taste = next(source for source in data["sources"] if source["id"] == "taste-skill")
taste["local_reference_checksums"]["taste-visual-direction/../frontend-development/SKILL.md"] = "sha256:" + "0" * 64
path.write_text(json.dumps(data, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
PY_VENDOR_REFERENCE_PATH
expect_failure 'vendor local reference is outside its declared skills' \
  bash "$PROJECT/scripts/util-verify-agent-skills.sh" --profiles
mv "$WORK_ROOT/vendor-skills.reference-path.json.bak" "$PROJECT/.agents/vendor-skills.lock.json"
cp "$PROJECT/.agents/skills/gsap-motion/SKILL.md" "$WORK_ROOT/gsap-motion.SKILL.md.bak"
printf '%s\n' '# tampered vendor adaptation' >> "$PROJECT/.agents/skills/gsap-motion/SKILL.md"
expect_failure 'vendor local checksum mismatch: gsap-motion'   bash "$PROJECT/scripts/util-verify-agent-skills.sh" --profiles
mv "$WORK_ROOT/gsap-motion.SKILL.md.bak" "$PROJECT/.agents/skills/gsap-motion/SKILL.md"
cp "$PROJECT/.agents/skills/taste-visual-direction/SKILL.md" "$WORK_ROOT/taste-visual-direction.SKILL.md.bak"
printf '%s\n' '# tampered Taste adaptation' >> "$PROJECT/.agents/skills/taste-visual-direction/SKILL.md"
expect_failure 'vendor local checksum mismatch: taste-visual-direction' \
  bash "$PROJECT/scripts/util-verify-agent-skills.sh" --profiles
mv "$WORK_ROOT/taste-visual-direction.SKILL.md.bak" "$PROJECT/.agents/skills/taste-visual-direction/SKILL.md"
cp "$PROJECT/.agents/skills/taste-visual-direction/references/visual-direction-workflow.md" \
  "$WORK_ROOT/taste-visual-direction.reference.md.bak"
printf '%s\n' '# tampered Taste reference' \
  >> "$PROJECT/.agents/skills/taste-visual-direction/references/visual-direction-workflow.md"
expect_failure 'vendor local reference checksum mismatch: taste-visual-direction/references/visual-direction-workflow.md' \
  bash "$PROJECT/scripts/util-verify-agent-skills.sh" --profiles
mv "$WORK_ROOT/taste-visual-direction.reference.md.bak" \
  "$PROJECT/.agents/skills/taste-visual-direction/references/visual-direction-workflow.md"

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

echo "==> Style preview and direction gates"
cp "$PROJECT/assets/style-previews/project-overview-brief.template.md" \
  "$PROJECT/assets/style-previews/project-overview-brief.md"
printf '\nRegression facts: one title, one audience, one value, identical density for all five previews.\n' \
  >> "$PROJECT/assets/style-previews/project-overview-brief.md"
brief_sha="$(python3 - "$PROJECT/assets/style-previews/project-overview-brief.md" <<'PY_STYLE_SHA'
from hashlib import sha256
from pathlib import Path
import sys
print(sha256(Path(sys.argv[1]).read_bytes()).hexdigest())
PY_STYLE_SHA
)"
styles=(swiss-editorial warm-flat hand-drawn screen-print soft-3d)
renderings=(editorial-grid flat-vector hand-drawn screen-print soft-3d)
compositions=(asymmetric-grid modular-landscape radial-sketch poster-anchor isometric-hub)
palettes=(ivory-black-red cream-terracotta-sage paper-morandi retro-ink soft-pastel)
for index in 1 2 3 4 5; do
  array_index=$((index - 1))
  prompt_rel="assets/style-previews/prompts/0${index}-${styles[$array_index]}.md"
  image_rel="assets/style-previews/0${index}-${styles[$array_index]}.png"
  mkdir -p "$PROJECT/$(dirname "$prompt_rel")"
  printf '%s\n' \
    "# Preview ${index}" \
    "content_brief_sha256: ${brief_sha}" \
    "aspect_ratio: 16:9" \
    "quality: normal" \
    "image_size: 1K" \
    "Use the shared brief unchanged; vary only style, palette, rendering, and composition." \
    > "$PROJECT/$prompt_rel"
  python3 - "$PROJECT/$image_rel" "$index" <<'PY_STYLE_PNG'
import struct, sys, zlib
from pathlib import Path

path = Path(sys.argv[1])
index = int(sys.argv[2])
width, height = 160, 90
rgb = bytes(((index * 37) % 255, (index * 71) % 255, (index * 109) % 255))
raw = b"".join(b"\x00" + rgb * width for _ in range(height))
def chunk(kind, data):
    return struct.pack(">I", len(data)) + kind + data + struct.pack(">I", zlib.crc32(kind + data) & 0xffffffff)
png = b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", struct.pack(">IIBBBBB", width, height, 8, 2, 0, 0, 0)) + chunk(b"IDAT", zlib.compress(raw)) + chunk(b"IEND", b"")
path.write_bytes(png)
PY_STYLE_PNG
  printf -v started_at '2026-08-10T00:00:%02dZ' "$(((index - 1) * 10))"
  printf -v completed_at '2026-08-10T00:00:%02dZ' "$((index * 10))"
  PLATFORM_ALLOW_TEST_ASSET_FIXTURES=1 \
    python3 "$SCRIPT_DIR/record-style-preview.py" "$PROJECT" \
      --index "$index" --image "$image_rel" --prompt "$prompt_rel" \
      --style-family "${styles[$array_index]}" --rendering "${renderings[$array_index]}" \
      --composition "${compositions[$array_index]}" --palette "${palettes[$array_index]}" \
      --started-at "$started_at" --completed-at "$completed_at" --duration-seconds 10 \
      --generation-mode sequential \
      --generated-by ci-fixture >/dev/null
done
cp "$PROJECT/assets/style-previews/manifest.json" "$WORK_ROOT/style-preview-manifest.valid.json"
python3 - "$PROJECT/assets/style-previews/manifest.json" <<'PY_STYLE_DIVERSITY_FAIL'
import json, sys
from pathlib import Path
path = Path(sys.argv[1])
data = json.loads(path.read_text(encoding="utf-8"))
data["entries"][1]["style_family"] = data["entries"][0]["style_family"]
path.write_text(json.dumps(data, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
PY_STYLE_DIVERSITY_FAIL
expect_failure 'five previews must use five distinct style families' \
  env PLATFORM_ALLOW_TEST_ASSET_FIXTURES=1 \
  python3 "$SCRIPT_DIR/verify-style-previews.py" "$PROJECT"
cp "$WORK_ROOT/style-preview-manifest.valid.json" "$PROJECT/assets/style-previews/manifest.json"
python3 - "$PROJECT/assets/style-previews/manifest.json" <<'PY_STYLE_NEON_FAIL'
import json, sys
from pathlib import Path
path = Path(sys.argv[1])
data = json.loads(path.read_text(encoding="utf-8"))
data["entries"][0]["dark_neon"] = True
data["entries"][1]["dark_neon"] = True
path.write_text(json.dumps(data, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
PY_STYLE_NEON_FAIL
expect_failure 'at most one preview may use dark navy/cyan neon styling' \
  env PLATFORM_ALLOW_TEST_ASSET_FIXTURES=1 \
  python3 "$SCRIPT_DIR/verify-style-previews.py" "$PROJECT"
cp "$WORK_ROOT/style-preview-manifest.valid.json" "$PROJECT/assets/style-previews/manifest.json"
python3 - "$PROJECT/assets/style-previews/manifest.json" <<'PY_STYLE_DUPLICATE_IMAGE_FAIL'
import json, sys
from pathlib import Path
path = Path(sys.argv[1])
data = json.loads(path.read_text(encoding="utf-8"))
for key in ("image_path", "image_sha256"):
    data["entries"][1][key] = data["entries"][0][key]
path.write_text(json.dumps(data, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
PY_STYLE_DUPLICATE_IMAGE_FAIL
expect_failure 'five previews must be five distinct rendered images' \
  env PLATFORM_ALLOW_TEST_ASSET_FIXTURES=1 \
  python3 "$SCRIPT_DIR/verify-style-previews.py" "$PROJECT"
cp "$WORK_ROOT/style-preview-manifest.valid.json" "$PROJECT/assets/style-previews/manifest.json"
python3 - "$PROJECT/assets/style-previews/manifest.json" <<'PY_STYLE_TIMING_FAIL'
import json, sys
from pathlib import Path
path = Path(sys.argv[1])
data = json.loads(path.read_text(encoding="utf-8"))
data["entries"][0]["duration_seconds"] = 99
path.write_text(json.dumps(data, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
PY_STYLE_TIMING_FAIL
expect_failure 'duration_seconds does not match its timestamps' \
  env PLATFORM_ALLOW_TEST_ASSET_FIXTURES=1 \
  python3 "$SCRIPT_DIR/verify-style-previews.py" "$PROJECT"
mv "$WORK_ROOT/style-preview-manifest.valid.json" "$PROJECT/assets/style-previews/manifest.json"
cp "$PROJECT/README.md" "$WORK_ROOT/README.previews.bak"
printf '\n![invalid formal preview](./assets/style-previews/01-swiss-editorial.png)\n' >> "$PROJECT/README.md"
expect_failure 'style previews must not be referenced by production README files' \
  env PLATFORM_ALLOW_TEST_ASSET_FIXTURES=1 \
  python3 "$SCRIPT_DIR/verify-style-previews.py" "$PROJECT"
mv "$WORK_ROOT/README.previews.bak" "$PROJECT/README.md"
PLATFORM_ALLOW_TEST_ASSET_FIXTURES=1 \
  python3 "$SCRIPT_DIR/verify-style-previews.py" "$PROJECT" \
  | grep -q 'STATE=style_preview_done'
expect_failure 'STATE=style_direction_failed' \
  python3 "$SCRIPT_DIR/verify-style-direction.py" "$PROJECT"

python3 - "$PROJECT/assets/style-direction.md" <<'PY_STYLE_SELECTED'
from pathlib import Path
import sys
Path(sys.argv[1]).write_text("""---
selected_preview: "3"
preview_mode: selected
confirmed_by: user
confirmed_at: "2026-08-10T00:00:00Z"
palette: "warm cream, charcoal, muted coral, sage"
rendering: "hand-drawn paper infographic"
mood: balanced
typography: "readable hand lettering"
text_level: title-and-labels
locales: "zh-CN"
reference_images: none
required_scope: "five cognition types in zh-CN"
optional_scope: none
allow_scene_layout_variation: true
prohibited_styles: "dark neon default, sci-fi HUD, invented facts"
skip_authorization_quote: ""
---

# Regression Visual Direction

## Project Facts
Use only the shared regression brief.

## Composition
Keep the selected family while allowing scene-fit layouts.

## Scene Routing
Cover for hero; Infographic for architecture and flows; XHS and Comic are optional.

## Preview Prompt Paths
- assets/style-previews/prompts/01-swiss-editorial.md
- assets/style-previews/prompts/02-warm-flat.md
- assets/style-previews/prompts/03-hand-drawn.md
- assets/style-previews/prompts/04-screen-print.md
- assets/style-previews/prompts/05-soft-3d.md

## Final Image Rules
Use Simplified Chinese and do not invent data.
""", encoding="utf-8")
PY_STYLE_SELECTED
python3 "$SCRIPT_DIR/verify-style-direction.py" "$PROJECT" \
  | grep -q 'STATE=style_direction_done'
cp "$PROJECT/assets/style-direction.md" "$WORK_ROOT/style-direction.valid.md"
python3 - "$PROJECT/assets/style-direction.md" <<'PY_STYLE_DIRECTION_TIME_FAIL'
from pathlib import Path
import sys
path = Path(sys.argv[1])
path.write_text(path.read_text(encoding="utf-8").replace(
    'confirmed_at: "2026-08-10T00:00:00Z"',
    'confirmed_at: "not-a-timestamp"',
), encoding="utf-8")
PY_STYLE_DIRECTION_TIME_FAIL
expect_failure 'confirmed_at must be an ISO-8601 timestamp with timezone' \
  python3 "$SCRIPT_DIR/verify-style-direction.py" "$PROJECT"
mv "$WORK_ROOT/style-direction.valid.md" "$PROJECT/assets/style-direction.md"
cp "$PROJECT/assets/style-direction.md" "$WORK_ROOT/style-direction.zh-CN.md"
python3 - "$PROJECT/assets/style-direction.md" <<'PY_STYLE_DIRECTION_LOCALE_FAIL'
from pathlib import Path
import sys
path = Path(sys.argv[1])
path.write_text(path.read_text(encoding="utf-8").replace(
    'locales: "zh-CN"',
    'locales: "zh-CN,en"',
), encoding="utf-8")
PY_STYLE_DIRECTION_LOCALE_FAIL
expect_failure 'locales must be zh-CN' \
  python3 "$SCRIPT_DIR/verify-style-direction.py" "$PROJECT"
mv "$WORK_ROOT/style-direction.zh-CN.md" "$PROJECT/assets/style-direction.md"
expect_failure 'cannot be registered as formal assets' \
  bash "$SCRIPT_DIR/register-asset.sh" "$PROJECT" \
    assets/style-previews/01-swiss-editorial.png
expect_failure 'image escapes the project' \
  bash "$SCRIPT_DIR/register-asset.sh" "$PROJECT" \
    ../outside.png assets/prompts/ci-formal-image-prompt.md
expect_failure 'excluded from formal visual acceptance' \
  python3 "$SCRIPT_DIR/record-visual-acceptance.py" "$PROJECT" \
    assets/style-previews/01-swiss-editorial.png --reviewer ci-fixture --result pass

cp "$PROJECT/assets/style-direction.md" "$WORK_ROOT/style-direction.selected.md"
python3 - "$PROJECT/assets/style-direction.md" <<'PY_STYLE_SKIP_INVALID'
from pathlib import Path
import sys
Path(sys.argv[1]).write_text("""---
selected_preview: direct
preview_mode: skipped
confirmed_by: user
confirmed_at: "2026-08-10T00:00:00Z"
palette: warm
rendering: flat-vector
mood: balanced
typography: clean
text_level: title-only
locales: "zh-CN"
reference_images: none
required_scope: required
optional_scope: none
allow_scene_layout_variation: true
prohibited_styles: dark-neon-default
skip_authorization_quote: ""
---
## Project Facts
facts
## Composition
composition
## Scene Routing
routing
## Preview Prompt Paths
skipped
## Final Image Rules
rules
""", encoding="utf-8")
PY_STYLE_SKIP_INVALID
expect_failure 'STATE=style_preview_failed' \
  python3 "$SCRIPT_DIR/verify-style-previews.py" "$PROJECT"
python3 - "$PROJECT/assets/style-direction.md" <<'PY_STYLE_SKIP_VALID'
from pathlib import Path
import sys
path = Path(sys.argv[1])
text = path.read_text(encoding="utf-8")
path.write_text(text.replace('skip_authorization_quote: ""', 'skip_authorization_quote: "Skip previews and generate directly in warm flat-vector style"'), encoding="utf-8")
PY_STYLE_SKIP_VALID
python3 "$SCRIPT_DIR/verify-style-previews.py" "$PROJECT" \
  | grep -q 'STATE=style_preview_done'
python3 "$SCRIPT_DIR/verify-style-direction.py" "$PROJECT" \
  | grep -q 'STATE=style_direction_done'
mv "$WORK_ROOT/style-direction.selected.md" "$PROJECT/assets/style-direction.md"

echo "==> Codebase Memory boundary rejection"
expect_failure '拒绝索引项目边界外路径' \
  bash "$PROJECT/scripts/util-codebase-memory.sh" index "$WORK_ROOT/.."
expect_failure '拒绝默认索引整个项目根' \
  bash "$PROJECT/scripts/util-codebase-memory.sh" index "$PROJECT"

echo "==> Explicit CI-only image fixtures"
printf '%s\n' \
  '# CI formal image prompt' \
  'Inherit every visual rule from assets/style-direction.md.' \
  > "$PROJECT/assets/prompts/ci-formal-image-prompt.md"
while IFS= read -r image_path; do
  mkdir -p "$PROJECT/$(dirname "$image_path")"
  python3 - "$PROJECT/$image_path" "$image_path" <<'PY'
from pathlib import Path
import sys
Path(sys.argv[1]).write_bytes(b"\x89PNG\r\n\x1a\nCI_FIXTURE:" + sys.argv[2].encode())
PY
  PLATFORM_ALLOW_TEST_ASSET_FIXTURES=1 bash "$SCRIPT_DIR/register-asset.sh" \
    "$PROJECT" "$image_path" assets/prompts/ci-formal-image-prompt.md \
    --generated-by ci-fixture >/dev/null
done < <(python3 - "$PROJECT/assets/.asset-todo.json" <<'PY'
import json, sys
from pathlib import Path
data = json.loads(Path(sys.argv[1]).read_text(encoding="utf-8"))
for item in data["required"]:
    print(item["path"])
PY
)
expect_failure 'required 生成来源无效' \
  env PLATFORM_ALLOW_TEST_STYLE_PREVIEW_FIXTURES=1 \
  bash "$SCRIPT_DIR/verify-assets.sh" "$PROJECT"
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
expect_failure 'A2. schema v2 required 必须匹配已确认的5类简体中文认知图' \
  env PLATFORM_ALLOW_TEST_ASSET_FIXTURES=1 bash "$SCRIPT_DIR/verify-assets.sh" "$PROJECT"
mv "$WORK_ROOT/asset-manifest.json.bak" "$PROJECT/assets/asset-manifest.json"
cp "$PROJECT/assets/asset-manifest.json" "$WORK_ROOT/asset-manifest.zh-CN.json"
python3 - "$PROJECT/assets/asset-manifest.json" <<'PY_ENGLISH_ASSET_FAIL'
import json, sys
from pathlib import Path
path = Path(sys.argv[1])
data = json.loads(path.read_text(encoding="utf-8"))
data["extra"] = [{"locale": "en", "path": "assets/english-preview.png"}]
path.write_text(json.dumps(data, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
PY_ENGLISH_ASSET_FAIL
expect_failure 'A4. schema v2 默认不得登记英文图片' \
  env PLATFORM_ALLOW_TEST_ASSET_FIXTURES=1 bash "$SCRIPT_DIR/verify-assets.sh" "$PROJECT"
mv "$WORK_ROOT/asset-manifest.zh-CN.json" "$PROJECT/assets/asset-manifest.json"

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
PLATFORM_ALLOW_TEST_ASSET_FIXTURES=1 bash "$SCRIPT_DIR/register-asset.sh" "$PROJECT" "$optional_path" \
  assets/prompts/ci-formal-image-prompt.md \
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
echo "REGRESSION_EVIDENCE=$WORK_ROOT"
echo "STATE=regression_done"
