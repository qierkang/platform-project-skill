# Decisions

## DEC-0001: Single Skill for New and Existing Projects

Use one skill instead of splitting new project initialization and existing project upgrades.

Reason:

- The same README, assets, graphify, AGENTS, and CLAUDE rules apply to both paths.
- Split skills would drift and increase maintenance cost.

## DEC-0002: Keep omni-platform as Bundled Template

Store the current mother template under `assets/templates/omni-platform/`.

Reason:

- New project creation should copy a known-good baseline instead of reconstructing from memory.
- Template sync can be handled explicitly with `scripts/sync-omni-template.sh`.

## DEC-0003: Non-Invasive Existing Project Upgrade

Default old project upgrades must not change source structure, business naming, build tools, or technology stack.

Reason:

- Existing projects often carry historical constraints.
- The skill's goal is AI handoff enablement, not business refactoring.

## DEC-0004: Separate Public Fork Productization From Conservative Existing Upgrade

Use a dedicated `open-source-fork` route when a public repository is copied into a
new project name and then rebranded, productized, or prepared as a public-facing
project.

Reason:

- Conservative existing upgrades preserve README content and prefer append-only changes.
- Public fork/productization work treats README, social preview, bilingual assets, and
  attribution as part of the product surface.
- A separate route prevents agents from passing baseline checks while missing the
  open-source README mother-template contract.

## DEC-0005: Prefer Shared Infrastructure Before Standalone Containers

Generated platform projects must reuse shared PostgreSQL / Redis first. The bundled
template keeps standalone PostgreSQL / Redis only behind the `standalone-infra`
Compose profile.

Reason:

- The user's local and server environments already maintain shared database/cache
  containers.
- Creating one database container per project scatters data, increases operational
  cleanup cost, and makes migration harder.
- A fallback profile still keeps projects runnable on clean machines where shared
  infrastructure does not exist.

## DEC-0006: Codex Uses Project-Local `.agents/skills` As The Skill Source Of Truth

New platform projects include a small technology-aligned Skill baseline under
`.agents/skills/`. `AGENTS.md` keeps always-on repository rules and routes tasks to
Skills; it does not duplicate full Skill workflows.

Reason:

- Codex can discover project workflows without depending on user-level Skills.
- Precise descriptions allow on-demand loading instead of injecting every checklist.
- `agents/openai.yaml` provides Codex-facing presentation metadata without changing
  the portable `SKILL.md` contract.
- The baseline contains only verified platform-stack knowledge. Business-domain
  Skills are added later, after real workflows stabilize.
- Existing projects remain opt-in so the non-invasive upgrade contract is preserved.

## DEC-0007: Codebase Memory Is Explicit And Project-Local

Initialization may create a safe wrapper and ignore rules, but it must not download a
binary, register a global MCP server, enable automatic indexing/watchers, or scan the
whole workspace. Indexing requires explicit approval and a project-internal subproject.

Reason:

- Global background indexing couples unrelated projects and can exhaust host resources.
- A project-local cache, bounded workers, and path checks make scope and cleanup auditable.

## DEC-0008: Total Validation Owns `validation_done`

`check-project-baseline.sh` owns only `baseline_done/failed`.
`validate-platform-project.sh` is the only script that may emit
`validation_done/failed` after Agent, asset, structure, README, and Compose checks.

Reason:

- A structural check cannot prove assets, project Skills, or deployment configuration.
- A single terminal state prevents agents from reporting completion after a partial gate.

## DEC-0009: Graphify Is Explicit, Never An Edit Hook

The template does not install an Edit/Write hook for graphify. Agents may refresh the
graph only when architecture analysis, code-map refresh, or a lifecycle checkpoint needs it.

Reason:

- Full rebuilds after ordinary edits are expensive and hard to observe.
- Silent hook failures create false confidence and make CI behavior differ from local work.

## DEC-0010: Visual Acceptance Evidence Is Hash-Bound

Machine asset validation is necessary but not sufficient. Every required image and every
generated optional image must have a human acceptance record bound to the current file
sha256, reviewer, review time, and seven explicit checks.

Reason:

- File existence and manifest integrity cannot detect invented modules, incorrect arrows,
  unreadable labels, translation drift, or sensitive information.
- Hash binding automatically invalidates an approval when the image changes.
- CI fixture reviewers remain isolated behind an explicit test-only environment flag.

## DEC-0011: README Gates Are Locale-Aware

Chinese project READMEs use the `zh-project` profile. The English project entry uses an
independent `en-project` profile with equivalent required information categories.

Reason:

- Reusing Chinese heading tokens for English documents creates false failures.
- Skipping English validation allows condensed or stale translations to pass release gates.

## DEC-0012: External UI Capabilities Are Pinned Local Adaptations

Generated projects bundle reviewed project-local adaptations for Ant Design, GSAP Skills, Taste Skill, UI UX Pro Max, Impeccable, and Handoff. The vendor lock records upstream commit, license, selected scope, and local changes.

Reason:

- Copying upstream installers and hooks would violate the no-global-side-effect boundary.
- Fixed provenance makes drift and license review auditable.
- Stage-specific local Skill names prevent several broad UI Skills from competing for the same task.
- Ant Design is a React dependency and remains opt-in rather than masquerading as an always-on Skill.

## DEC-0013: UI Routing Is Deterministic And Evidence-Gated

UI work must classify surface, stack, motion, and phase. At most one primary UI Profile may be selected; motion and post-build polish are composable. Initialization validates the contract only. A real page reaches frontend_experience_done only with observed build, desktop/mobile evidence, state coverage, accessibility, responsiveness, and motion checks.

Reason:

- “Choose dynamically” is unreliable unless allowed values and conflict rules are machine-checked.
- More animation is not equivalent to better UX.
- Data-heavy products need explicit semantics, state, scale, and recovery rules beyond visual styling.
- A scaffold cannot truthfully claim that an unfinished page passed UX acceptance.
