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
