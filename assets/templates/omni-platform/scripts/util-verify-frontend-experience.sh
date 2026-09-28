#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
MODE="full"
case "${1:-}" in
  "") ;;
  --contract) MODE="contract" ;;
  -h|--help)
    echo "usage: util-verify-frontend-experience.sh [--contract]"
    exit 0
    ;;
  *) echo "error: unsupported argument: $1" >&2; exit 2 ;;
esac

node - "$ROOT_DIR" "$MODE" <<'NODE'
const fs = require('node:fs')
const path = require('node:path')
const args = process.argv.slice(2)
const root = args[0]
const mode = args[1]
const evidenceDir = !fs.existsSync(path.join(root, 'docs/测试与验收/frontend-experience.json')) && fs.existsSync(path.join(root, 'docs/testing/frontend-experience.json'))
  ? 'docs/testing' : 'docs/测试与验收'
const evidenceFile = path.join(root, evidenceDir, 'frontend-experience.json')
const checklistFile = path.join(root, evidenceDir, 'checklist-前端体验验收.md')
const failures = []
const allowFixtures = process.env.PLATFORM_ALLOW_TEST_EXPERIENCE_FIXTURES === '1'
function fail(message) { failures.push(message); console.error('FAIL ' + message) }
if (!fs.existsSync(checklistFile)) fail('missing frontend experience checklist')
if (!fs.existsSync(evidenceFile)) fail('missing docs/测试与验收/frontend-experience.json')
let data = {}
if (fs.existsSync(evidenceFile)) {
  try { data = JSON.parse(fs.readFileSync(evidenceFile, 'utf8')) }
  catch (error) { fail('invalid frontend experience evidence: ' + error.message) }
}
if (data.schema_version !== 1) fail('frontend experience schema_version must be 1')
const requiredViewports = ['desktop','mobile']
const requiredStates = ['loading','empty','error','success','disabled','permission','stale-data']
const requiredChecks = ['task_clarity','data_semantics','keyboard','visible_focus','responsive','reduced_motion','stable_layout','motion_cleanup','large_data_strategy']
for (const key of requiredViewports) if (!Object.hasOwn(data.viewports || {}, key)) fail('missing viewport contract: ' + key)
for (const key of requiredStates) if (!Object.hasOwn(data.states || {}, key)) fail('missing state contract: ' + key)
for (const key of requiredChecks) if (!Object.hasOwn(data.checks || {}, key)) fail('missing experience check contract: ' + key)
if (mode === 'full') {
  if (data.status !== 'pass') fail('frontend experience status must be pass')
  if (typeof data.scope !== 'string' || data.scope.trim() === '') fail('frontend experience scope is required')
  if (!Array.isArray(data.profiles) || data.profiles.length === 0) fail('at least one selected Profile or baseline-only is required')
  else {
    const manifest = JSON.parse(fs.readFileSync(path.join(root, '.agents/skills/manifest.json'), 'utf8'))
    for (const profile of data.profiles) {
      if (profile !== 'baseline-only' && !Object.hasOwn(manifest.profiles || {}, profile)) fail('unknown frontend experience Profile: ' + profile)
    }
  }
  if (typeof data.reviewer !== 'string' || data.reviewer.trim() === '' || data.reviewer === 'template') fail('real reviewer is required')
  if (data.reviewer === 'ci-fixture' && !allowFixtures) fail('ci-fixture reviewer is allowed only in explicit regression mode')
  if (typeof data.reviewed_at !== 'string' || Number.isNaN(Date.parse(data.reviewed_at))) fail('valid reviewed_at is required')
  if (!Array.isArray(data.commands) || !data.commands.some((item) => item && item.kind === 'build' && item.result === 'pass' && typeof item.command === 'string' && item.command.trim())) {
    fail('at least one observed passing build command is required')
  }
  for (const key of requiredViewports) if (data.viewports[key] !== 'pass') fail('viewport must pass: ' + key)
  for (const key of requiredStates) {
    const value = data.states[key]
    const ok = value === 'pass' || (value && typeof value === 'object' && value.result === 'not-applicable' && typeof value.reason === 'string' && value.reason.trim())
    if (!ok) fail('state must pass or include a not-applicable reason: ' + key)
  }
  for (const key of requiredChecks) {
    const value = data.checks[key]
    const ok = value === 'pass' || (value && typeof value === 'object' && value.result === 'not-applicable' && typeof value.reason === 'string' && value.reason.trim())
    if (!ok) fail('experience check must pass or include a not-applicable reason: ' + key)
  }
  const browserEvidence = Array.isArray(data.evidence) ? data.evidence.filter((item) => item && item.type === 'browser') : []
  if (browserEvidence.length < 2) fail('at least two browser evidence files are required')
  for (const item of browserEvidence) {
    const rel = item.path
    const normalized = typeof rel === 'string' ? rel.replaceAll('\\', '/') : ''
    const inAllowedDirectory = normalized.startsWith('screenshots/') || /^assets\/[^/]+\/screenshots\//.test(normalized)
    if (!normalized || path.isAbsolute(normalized) || !inAllowedDirectory) {
      fail('browser evidence must use a repository-relative screenshots directory: ' + String(rel))
      continue
    }
    const resolved = path.resolve(root, normalized)
    if (resolved !== root && !resolved.startsWith(root + path.sep)) {
      fail('browser evidence escapes repository root: ' + normalized)
      continue
    }
    if (!fs.existsSync(resolved) || !fs.statSync(resolved).isFile()) fail('evidence file does not exist: ' + normalized)
  }
}
if (failures.length > 0) {
  console.log(mode === 'contract' ? 'STATE=frontend_experience_contract_failed' : 'STATE=frontend_experience_failed')
  process.exit(1)
}
if (mode === 'contract') {
  console.log('OK frontend experience contract is complete')
  console.log('STATE=frontend_experience_contract_done')
} else {
  console.log('OK frontend experience evidence is complete')
  console.log('STATE=frontend_experience_done')
}
NODE
