#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
MANIFEST="$ROOT_DIR/.agents/skills/manifest.json"
SURFACE=""
STACK=""
MOTION=""
PHASE=""
ARTIFACT="implementation"
FORMAT="text"
SCENARIO=""

usage() {
  echo "usage: util-select-agent-profiles.sh --surface <admin|data|brand|standard|mobile> --stack <react|other> --motion <none|micro|rich|advanced> --phase <plan|build|review> [--artifact <implementation|prototype|wireframe|design-system>] [--scenario <brand-landing|interface-polish|presentation|reference-rebuild>] [--json]" >&2
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --surface) SURFACE="${2:-}"; shift 2 ;;
    --stack) STACK="${2:-}"; shift 2 ;;
    --motion) MOTION="${2:-}"; shift 2 ;;
    --phase) PHASE="${2:-}"; shift 2 ;;
    --artifact) ARTIFACT="${2:-}"; shift 2 ;;
    --scenario) SCENARIO="${2:-}"; shift 2 ;;
    --json) FORMAT="json"; shift ;;
    -h|--help) usage; exit 0 ;;
    *) echo "error: unsupported argument: $1" >&2; usage; exit 2 ;;
  esac
done

[[ -n "$SURFACE" && -n "$STACK" && -n "$MOTION" && -n "$PHASE" ]] || { usage; exit 2; }

node - "$MANIFEST" "$SURFACE" "$STACK" "$MOTION" "$PHASE" "$ARTIFACT" "$FORMAT" "$SCENARIO" <<'NODE'
const fs = require('node:fs')
const args = process.argv.slice(2)
const manifest = JSON.parse(fs.readFileSync(args[0], 'utf8'))
const surface = args[1]
const stack = args[2]
const motion = args[3]
const phase = args[4]
const artifact = args[5]
const format = args[6]
const selection = manifest.selection
function assertChoice(value, allowed, label) {
  if (!allowed.includes(value)) {
    console.error('FAIL invalid ' + label + ': ' + value)
    console.log('STATE=profile_selection_failed')
    process.exit(2)
  }
}
assertChoice(surface, selection.surfaces, 'surface')
assertChoice(stack, selection.stacks, 'stack')
assertChoice(motion, selection.motion_levels, 'motion')
assertChoice(phase, selection.phases, 'phase')
assertChoice(artifact, selection.artifacts, 'artifact')

const profiles = []
if (artifact !== 'implementation') profiles.push('ui-prototype-html')
else {
  if ((surface === 'admin' || surface === 'data') && stack === 'react') profiles.push('ui-enterprise-react')
  else if (surface === 'admin' || surface === 'data') profiles.push('ui-data-framework-neutral')
  else if (surface === 'brand') profiles.push('ui-visual-premium')
  else if (surface === 'mobile') profiles.push('ui-mobile-premium')

  // Production UI work always loads interaction-component guidance; it adds no dependency by itself.
  profiles.push('ui-interaction-components')

  if (motion === 'rich') profiles.push('motion-gsap')
  if (motion === 'advanced') profiles.push('motion-gsap-advanced')
  if (phase === 'review') profiles.push('ui-polish')
}

const scenario = args[7]
if (scenario) {
  assertChoice(scenario, selection.page_scenarios, 'scenario')
  if (artifact !== 'implementation') {
    console.error('Page scenarios apply to implementation deliverables, not isolated prototypes.')
    process.exit(2)
  }
  profiles.push(scenario)
}

for (let i = 0; i < profiles.length; i += 1) {
  const conflicts = new Set(manifest.profiles[profiles[i]].conflicts_with || [])
  for (let j = i + 1; j < profiles.length; j += 1) {
    if (conflicts.has(profiles[j])) {
      console.error('FAIL conflicting profiles: ' + profiles[i] + ' and ' + profiles[j])
      console.log('STATE=profile_selection_failed')
      process.exit(1)
    }
  }
}

const routingSkills = artifact === 'implementation'
  ? selection.routing_skills
  : selection.routing_skills.filter((name) => name !== 'frontend-development')
const skills = Array.from(new Set(routingSkills.concat(profiles.flatMap((name) => manifest.profiles[name].skills))))
const result = {facts:{surface,stack,motion,phase,artifact},profiles,skills}
if (format === 'json') console.log(JSON.stringify(result, null, 2))
else {
  console.log('FACTS=surface:' + surface + ',stack:' + stack + ',motion:' + motion + ',phase:' + phase + ',artifact:' + artifact)
  if (profiles.length === 0) console.log('PROFILE=baseline-only')
  for (const profile of profiles) console.log('PROFILE=' + profile)
  for (const skill of skills) console.log('SKILL=' + skill)
}
console.log('STATE=profile_selection_done')
NODE
