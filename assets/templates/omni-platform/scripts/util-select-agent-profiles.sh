#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
MANIFEST="$ROOT_DIR/.agents/skills/manifest.json"
SURFACE=""
STACK=""
MOTION=""
PHASE=""
FORMAT="text"

usage() {
  echo "usage: util-select-agent-profiles.sh --surface <admin|data|brand|standard|mobile> --stack <react|other> --motion <none|micro|rich|advanced> --phase <plan|build|review> [--json]" >&2
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --surface) SURFACE="${2:-}"; shift 2 ;;
    --stack) STACK="${2:-}"; shift 2 ;;
    --motion) MOTION="${2:-}"; shift 2 ;;
    --phase) PHASE="${2:-}"; shift 2 ;;
    --json) FORMAT="json"; shift ;;
    -h|--help) usage; exit 0 ;;
    *) echo "error: unsupported argument: $1" >&2; usage; exit 2 ;;
  esac
done

[[ -n "$SURFACE" && -n "$STACK" && -n "$MOTION" && -n "$PHASE" ]] || { usage; exit 2; }

node - "$MANIFEST" "$SURFACE" "$STACK" "$MOTION" "$PHASE" "$FORMAT" <<'NODE'
const fs = require('node:fs')
const args = process.argv.slice(2)
const manifest = JSON.parse(fs.readFileSync(args[0], 'utf8'))
const surface = args[1]
const stack = args[2]
const motion = args[3]
const phase = args[4]
const format = args[5]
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

const profiles = []
if ((surface === 'admin' || surface === 'data') && stack === 'react') profiles.push('ui-enterprise-react')
else if (surface === 'admin' || surface === 'data') profiles.push('ui-data-framework-neutral')
else if (surface === 'brand') profiles.push('ui-visual-premium')
else if (surface === 'mobile') profiles.push('ui-mobile-premium')

if (motion === 'rich') profiles.push('motion-gsap')
if (motion === 'advanced') profiles.push('motion-gsap-advanced')
if (phase === 'review') profiles.push('ui-polish')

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

const skills = Array.from(new Set(selection.routing_skills.concat(profiles.flatMap((name) => manifest.profiles[name].skills))))
const result = {facts:{surface,stack,motion,phase},profiles,skills}
if (format === 'json') console.log(JSON.stringify(result, null, 2))
else {
  console.log('FACTS=surface:' + surface + ',stack:' + stack + ',motion:' + motion + ',phase:' + phase)
  if (profiles.length === 0) console.log('PROFILE=baseline-only')
  for (const profile of profiles) console.log('PROFILE=' + profile)
  for (const skill of skills) console.log('SKILL=' + skill)
}
console.log('STATE=profile_selection_done')
NODE
