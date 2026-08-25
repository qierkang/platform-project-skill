#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
SKILL_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
if [ "$#" -gt 0 ]; then
  PROJECT_PATH="$1"
else
  PROJECT_PATH="$SKILL_ROOT/assets/templates/omni-platform"
fi
PROJECT_PATH="$(cd "$PROJECT_PATH" && pwd)"
WORK_ROOT="$SKILL_ROOT/tmp/skill-routing-score"
SCORE=0

award() {
  SCORE=$((SCORE + $1))
  printf 'PASS +%s %s\n' "$1" "$2"
}

fail_check() {
  printf 'FAIL +0 %s\n' "$1"
}

rm -rf "$WORK_ROOT"
mkdir -p "$WORK_ROOT/project/scripts" "$WORK_ROOT/empty-home"
cp -R "$PROJECT_PATH/.agents" "$WORK_ROOT/project/.agents"
cp "$PROJECT_PATH/AGENTS.md" "$WORK_ROOT/project/AGENTS.md"
cp "$PROJECT_PATH/scripts/util-verify-agent-skills.sh" "$WORK_ROOT/project/scripts/util-verify-agent-skills.sh"

if node - "$WORK_ROOT/project/.agents/skills/manifest.json" <<'NODE_MANIFEST'
const fs = require('node:fs')
const manifest = JSON.parse(fs.readFileSync(process.argv[2], 'utf8'))
if (manifest.schema_version !== 3) process.exit(1)
if (manifest.generator?.name !== 'platform-project-skill') process.exit(1)
if (!/^\d+\.\d+\.\d+(?:[-+][0-9A-Za-z.-]+)?$/.test(manifest.generator?.version || '')) process.exit(1)
NODE_MANIFEST
then award 20 "manifest schema and generator provenance"
else fail_check "manifest schema and generator provenance"
fi

if node - "$WORK_ROOT/project/.agents/skills/manifest.json" <<'NODE_ROUTING'
const fs = require('node:fs')
const routing = JSON.parse(fs.readFileSync(process.argv[2], 'utf8')).skill_routing || {}
if (routing.automatic_scope !== 'project-local-only') process.exit(1)
if (routing.allow_global_fallback !== false) process.exit(1)
if (routing.allow_explicit_global !== true) process.exit(1)
NODE_ROUTING
then award 25 "project-local routing contract"
else fail_check "project-local routing contract"
fi

if node - "$WORK_ROOT/project" <<'NODE_LOCAL_SKILLS'
const fs = require('node:fs')
const path = require('node:path')
const root = process.argv[2]
const skillsRoot = path.join(root, '.agents', 'skills')
const manifest = JSON.parse(fs.readFileSync(path.join(skillsRoot, 'manifest.json'), 'utf8'))
const declared = new Set(manifest.baseline || [])
for (const profile of Object.values(manifest.profiles || {})) {
  for (const skill of profile.skills || []) declared.add(skill)
}
for (const skill of declared) {
  const skillDir = path.join(skillsRoot, skill)
  if (!fs.existsSync(path.join(skillDir, 'SKILL.md'))) process.exit(1)
  if (fs.lstatSync(skillDir).isSymbolicLink()) process.exit(1)
}
NODE_LOCAL_SKILLS
then award 15 "all automatic Skills are repository-local real files"
else fail_check "all automatic Skills are repository-local real files"
fi

set +e
VERIFY_OUTPUT="$(HOME="$WORK_ROOT/empty-home" CODEX_HOME="$WORK_ROOT/empty-home/.codex" bash "$WORK_ROOT/project/scripts/util-verify-agent-skills.sh" --baseline 2>&1)"
VERIFY_RC=$?
set -e
if [ "$VERIFY_RC" -eq 0 ]; then award 15 "baseline validates with an empty HOME"
else fail_check "baseline validates with an empty HOME"
fi
if [[ "$VERIFY_OUTPUT" == *"SKILL_SCOPE=project-local-only"* && "$VERIFY_OUTPUT" == *"GLOBAL_FALLBACK=disabled"* && "$VERIFY_OUTPUT" == *"STATE=agent_ready_done"* ]]; then
  award 10 "verifier emits portable routing evidence"
else
  fail_check "verifier emits portable routing evidence"
fi

if rg -q '不得回退到 `~/.agents/skills/`' "$WORK_ROOT/project/AGENTS.md" && rg -q '只有用户显式点名某个全局 Skill' "$WORK_ROOT/project/AGENTS.md"; then
  award 5 "project AGENTS enforces local-first behavior"
else
  fail_check "project AGENTS enforces local-first behavior"
fi

node - "$WORK_ROOT/project/.agents/skills/manifest.json" <<'NODE_BREAK_FALLBACK'
const fs = require('node:fs')
const file = process.argv[2]
const manifest = JSON.parse(fs.readFileSync(file, 'utf8'))
manifest.skill_routing.allow_global_fallback = true
fs.writeFileSync(file, JSON.stringify(manifest, null, 2) + '\n')
NODE_BREAK_FALLBACK
set +e
NEGATIVE_OUTPUT="$(bash "$WORK_ROOT/project/scripts/util-verify-agent-skills.sh" --baseline 2>&1)"
NEGATIVE_RC=$?
set -e
if [[ "$NEGATIVE_RC" -ne 0 && "$NEGATIVE_OUTPUT" == *"allow_global_fallback must be false"* ]]; then
  award 10 "global fallback is rejected by a negative gate"
else
  fail_check "global fallback is rejected by a negative gate"
fi

printf 'QUALITY_SCORE=%s/100\n' "$SCORE"
if [ "$SCORE" -ge 95 ]; then
  echo "STATE=skill_routing_score_done"
else
  echo "STATE=skill_routing_score_failed"
  exit 1
fi
