#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
SKILLS_DIR="$ROOT_DIR/.agents/skills"
MODE="all"
PROFILE_NAME=""

case "${1:-}" in
  "") ;;
  --baseline) MODE="baseline" ;;
  --profiles) MODE="profiles" ;;
  --profile)
    MODE="profile"
    PROFILE_NAME="${2:-}"
    [[ -n "$PROFILE_NAME" ]] || { echo "error: --profile requires a name" >&2; exit 2; }
    ;;
  --list-profiles) MODE="list" ;;
  -h|--help)
    echo "usage: util-verify-agent-skills.sh [--baseline|--profiles|--profile <name>|--list-profiles]"
    exit 0
    ;;
  *) echo "error: unsupported argument: $1" >&2; exit 2 ;;
esac

node - "$ROOT_DIR" "$SKILLS_DIR" "$MODE" "$PROFILE_NAME" <<'NODE'
const fs = require('node:fs')
const path = require('node:path')
const args = process.argv.slice(2)
const root = args[0]
const skillsDir = args[1]
const mode = args[2]
const profileName = args[3]
const failures = []
const names = new Set()
function fail(message) { failures.push(message); console.error('FAIL ' + message) }
function uniqueStrings(value, label, allowEmpty) {
  if (!Array.isArray(value) || (!allowEmpty && value.length === 0)) {
    fail(label + ' must be ' + (allowEmpty ? 'an array' : 'a non-empty array'))
    return []
  }
  if (value.some((item) => typeof item !== 'string' || item.trim() === '')) fail(label + ' must contain non-empty strings')
  if (new Set(value).size !== value.length) fail(label + ' contains duplicates')
  return value
}
if (!fs.existsSync(skillsDir) || !fs.statSync(skillsDir).isDirectory()) fail('missing .agents/skills directory')
let manifest = {}
const manifestFile = path.join(skillsDir, 'manifest.json')
if (!fs.existsSync(manifestFile)) fail('missing .agents/skills/manifest.json')
else {
  try { manifest = JSON.parse(fs.readFileSync(manifestFile, 'utf8')) }
  catch (error) { fail('invalid manifest.json: ' + error.message) }
}
if (manifest.schema_version !== 3) fail('manifest schema_version must be 3')
const generator = manifest.generator && typeof manifest.generator === 'object' && !Array.isArray(manifest.generator)
  ? manifest.generator : {}
if (generator.name !== 'platform-project-skill') fail('manifest generator.name must be platform-project-skill')
if (typeof generator.version !== 'string' || !/^\d+\.\d+\.\d+(?:[-+][0-9A-Za-z.-]+)?$/.test(generator.version)) {
  fail('manifest generator.version must be a semantic version')
}
const skillRouting = manifest.skill_routing && typeof manifest.skill_routing === 'object' && !Array.isArray(manifest.skill_routing)
  ? manifest.skill_routing : {}
if (skillRouting.automatic_scope !== 'project-local-only') {
  fail('manifest skill_routing.automatic_scope must be project-local-only')
}
if (skillRouting.allow_global_fallback !== false) {
  fail('manifest skill_routing.allow_global_fallback must be false')
}
if (skillRouting.allow_explicit_global !== true) {
  fail('manifest skill_routing.allow_explicit_global must be true')
}
const baseline = uniqueStrings(manifest.baseline, 'manifest baseline', false)
const optionalSkills = uniqueStrings(manifest.optional_skills || [], 'manifest optional_skills', true)
const profiles = manifest.profiles && typeof manifest.profiles === 'object' && !Array.isArray(manifest.profiles) ? manifest.profiles : {}
if (Object.keys(profiles).length === 0) fail('manifest profiles must be a non-empty object')
const selection = manifest.selection && typeof manifest.selection === 'object' ? manifest.selection : {}
for (const key of ['required_facts','routing_skills','surfaces','stacks','motion_levels','phases','artifacts','primary_ui_profiles','composable_profiles']) {
  uniqueStrings(selection[key], 'manifest selection.' + key, false)
}
const declared = new Set(baseline)
for (const skill of optionalSkills) {
  if (declared.has(skill)) fail('manifest optional_skills overlaps baseline: ' + skill)
}
for (const skill of selection.routing_skills || []) {
  if (!baseline.includes(skill)) fail('routing skill must be in baseline: ' + skill)
}
for (const [name, profile] of Object.entries(profiles)) {
  if (!/^[a-z0-9][a-z0-9-]*$/.test(name)) fail('invalid profile name: ' + name)
  if (!profile || typeof profile !== 'object') { fail('profile must be an object: ' + name); continue }
  if (!['primary-ui','composable'].includes(profile.kind)) fail('invalid profile kind: ' + name)
  if (typeof profile.description !== 'string' || profile.description.length < 30) fail('profile description is too short: ' + name)
  for (const skill of uniqueStrings(profile.skills, 'profile ' + name + ' skills', false)) declared.add(skill)
  for (const conflict of uniqueStrings(profile.conflicts_with, 'profile ' + name + ' conflicts_with', true)) {
    if (!Object.hasOwn(profiles, conflict)) fail('profile ' + name + ' has unknown conflict: ' + conflict)
  }
}
for (const name of selection.primary_ui_profiles || []) {
  if (!profiles[name] || profiles[name].kind !== 'primary-ui') fail('invalid primary UI profile reference: ' + name)
}
for (const name of selection.composable_profiles || []) {
  if (!profiles[name] || profiles[name].kind !== 'composable') fail('invalid composable profile reference: ' + name)
}
const noticesFile = path.resolve(skillsDir, manifest.vendor_notices || '../VENDOR-NOTICES.md')
if (!fs.existsSync(noticesFile)) fail('missing vendor notices: ' + path.relative(root, noticesFile))
const lockFile = path.resolve(skillsDir, manifest.vendor_lock || '../vendor-skills.lock.json')
if (!fs.existsSync(lockFile)) fail('missing vendor skill lock: ' + path.relative(root, lockFile))
else {
  try {
    const lock = JSON.parse(fs.readFileSync(lockFile, 'utf8'))
    const policy = lock.policy || {}
    if (policy.automatic_install !== false || policy.automatic_update !== false || policy.global_mcp !== false || policy.provider_hooks !== false) {
      fail('vendor lock policy must disable install, update, global MCP, and provider hooks')
    }
    if (!Array.isArray(lock.sources) || lock.sources.length === 0) fail('vendor lock sources must be non-empty')
    for (const source of lock.sources || []) {
      if (!/^https:\/\/github\.com\//.test(source.repository || '')) fail('invalid vendor repository: ' + (source.id || 'unknown'))
      if (!/^[0-9a-f]{40}$/.test(source.commit || '')) fail('vendor commit must be a 40-character SHA: ' + (source.id || 'unknown'))
      if (!source.license) fail('vendor license missing: ' + (source.id || 'unknown'))
      const checksums = source.local_checksums || {}
      for (const localSkill of source.local_skills || []) {
        if (!declared.has(localSkill)) fail('vendor local skill is not declared by baseline or profile: ' + localSkill)
        const expected = checksums[localSkill]
        if (!/^sha256:[0-9a-f]{64}$/.test(expected || '')) {
          fail('vendor local checksum is missing or invalid: ' + localSkill)
          continue
        }
        const localFile = path.join(skillsDir, localSkill, 'SKILL.md')
        if (fs.existsSync(localFile)) {
          const actual = 'sha256:' + require('node:crypto').createHash('sha256').update(fs.readFileSync(localFile)).digest('hex')
          if (actual !== expected) fail('vendor local checksum mismatch: ' + localSkill)
        }
      }
      const referenceChecksums = source.local_reference_checksums || {}
      if (!referenceChecksums || typeof referenceChecksums !== 'object' || Array.isArray(referenceChecksums)) {
        fail('vendor local_reference_checksums must be an object: ' + (source.id || 'unknown'))
      } else {
        for (const [relativeReference, expected] of Object.entries(referenceChecksums)) {
          const resolvedReference = path.resolve(skillsDir, relativeReference)
          const relativeToSkills = path.relative(skillsDir, resolvedReference)
          if (path.isAbsolute(relativeReference) || relativeToSkills.startsWith('..' + path.sep) || relativeToSkills === '..') {
            fail('vendor local reference escapes .agents/skills: ' + relativeReference)
            continue
          }
          const belongsToDeclaredSkill = (source.local_skills || []).some((localSkill) => {
            const relativeToLocalSkill = path.relative(path.join(skillsDir, localSkill), resolvedReference)
            return relativeToLocalSkill !== '' &&
              !path.isAbsolute(relativeToLocalSkill) &&
              relativeToLocalSkill !== '..' &&
              !relativeToLocalSkill.startsWith('..' + path.sep)
          })
          if (!belongsToDeclaredSkill) {
            fail('vendor local reference is outside its declared skills: ' + relativeReference)
            continue
          }
          if (!/^sha256:[0-9a-f]{64}$/.test(expected || '')) {
            fail('vendor local reference checksum is invalid: ' + relativeReference)
            continue
          }
          if (!fs.existsSync(resolvedReference) || !fs.statSync(resolvedReference).isFile()) {
            fail('vendor local reference is missing: ' + relativeReference)
            continue
          }
          const actual = 'sha256:' + require('node:crypto').createHash('sha256').update(fs.readFileSync(resolvedReference)).digest('hex')
          if (actual !== expected) fail('vendor local reference checksum mismatch: ' + relativeReference)
        }
      }
    }
  } catch (error) { fail('invalid vendor skill lock: ' + error.message) }
}
const discovered = fs.existsSync(skillsDir)
  ? fs.readdirSync(skillsDir, {withFileTypes:true}).filter((entry) => entry.isDirectory()).map((entry) => entry.name)
  : []
for (const skill of declared) if (!discovered.includes(skill)) fail('declared skill directory is missing: ' + skill)
const allowed = new Set([...declared, ...optionalSkills])
if (mode === 'all' || mode === 'profiles' || mode === 'list') {
  for (const skill of discovered) if (!allowed.has(skill)) fail('discovered skill is not declared by baseline, a profile, or optional_skills: ' + skill)
}
if (mode === 'list') {
  for (const name of Object.keys(profiles).sort()) console.log(name + '\t' + profiles[name].kind + '\t' + profiles[name].description)
  if (failures.length > 0) process.exit(1)
  process.exit(0)
}
let selected = discovered.filter((skill) => !optionalSkills.includes(skill))
if (mode === 'baseline') selected = baseline
if (mode === 'profiles') selected = Array.from(declared)
if (mode === 'profile') {
  if (!Object.hasOwn(profiles, profileName)) { fail('unknown profile: ' + profileName); selected = [] }
  else selected = Array.from(new Set(baseline.concat(profiles[profileName].skills)))
}
for (const entryName of selected) {
  const skillDir = path.join(skillsDir, entryName)
  const skillFile = path.join(skillDir, 'SKILL.md')
  if (!fs.existsSync(skillFile)) { fail(entryName + ' has no SKILL.md'); continue }
  const source = fs.readFileSync(skillFile, 'utf8')
  const frontmatter = source.match(/^---\s*\n([\s\S]*?)\n---(?:\s*\n|$)/)
  if (!frontmatter) { fail(entryName + '/SKILL.md has no YAML frontmatter'); continue }
  const name = frontmatter[1].match(/^name:\s*["']?([^\n"']+)["']?\s*$/m)?.[1]?.trim()
  const description = frontmatter[1].match(/^description:\s*(.+)$/m)?.[1]?.trim()
  if (!name) fail(entryName + '/SKILL.md is missing name')
  else if (name !== entryName) fail(entryName + '/SKILL.md name must match its directory')
  else if (names.has(name)) fail('duplicate skill name: ' + name)
  else names.add(name)
  if (!description || description.length < 40) fail(entryName + '/SKILL.md needs a specific trigger description')
  else if (!/\bUse\b|使用|触发/i.test(description)) fail(entryName + '/SKILL.md description must say when to use the skill')
  if (/\/Users\//.test(source)) fail(entryName + '/SKILL.md contains a machine-specific absolute path')
  if (/mktemp\s+-t\s+handoff/i.test(source)) fail(entryName + '/SKILL.md writes handoffs outside the project')
  if (/codex\s+mcp\s+add/i.test(source)) fail(entryName + '/SKILL.md attempts global MCP registration')
  if (/headroom/i.test(source)) fail(entryName + '/SKILL.md contains removed Headroom integration')
  const openaiFile = path.join(skillDir, 'agents', 'openai.yaml')
  if (!fs.existsSync(openaiFile)) fail(entryName + ' is missing agents/openai.yaml')
  else {
    const openai = fs.readFileSync(openaiFile, 'utf8')
    for (const key of ['interface:','display_name:','short_description:','default_prompt:']) {
      if (!openai.includes(key)) fail(entryName + '/agents/openai.yaml is missing ' + key)
    }
  }
}
for (const adapter of ['.claude/skills','.codex/skills']) {
  const adapterDir = path.join(root, adapter)
  if (!fs.existsSync(adapterDir)) continue
  for (const entry of fs.readdirSync(adapterDir)) {
    const candidate = path.join(adapterDir, entry)
    if (fs.lstatSync(candidate).isSymbolicLink() && !fs.existsSync(candidate)) fail('broken skill adapter link: ' + adapter + '/' + entry)
  }
}
if (failures.length > 0) { console.log('STATE=agent_ready_failed'); process.exit(1) }
if (mode === 'profile') console.log('PROFILE=' + profileName)
const scope = mode === 'baseline' ? baseline.length + ' baseline' : mode === 'profile' ? selected.length + ' skills for ' + profileName : selected.length + ' declared'
console.log('SKILL_SCOPE=' + skillRouting.automatic_scope)
console.log('GLOBAL_FALLBACK=disabled')
console.log('EXPLICIT_GLOBAL=allowed')
console.log('OK ' + scope + ' Codex project skills are valid')
console.log('STATE=agent_ready_done')
NODE
