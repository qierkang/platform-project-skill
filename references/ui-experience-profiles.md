# UI Experience Profiles

Use this rule when maintaining the bundled UI Profile architecture or when a generated project starts frontend design, implementation, motion, or polish work.

## Purpose

Profiles provide deterministic routing. They do not install dependencies, hooks, MCP servers, proxies, or global configuration. All bundled external capabilities are reviewed project-local adaptations with provenance pinned in .agents/vendor-skills.lock.json.

## Required Facts

Before UI work, determine four facts:

| Fact | Allowed values |
|---|---|
| surface | admin, data, brand, standard, mobile |
| stack | react, other |
| motion | none, micro, rich, advanced |
| phase | plan, build, review |

Run the generated project selector with all four facts. Do not choose multiple primary UI Profiles.

## Routing

| Condition | Profile |
|---|---|
| admin or data plus React | ui-enterprise-react |
| admin or data plus another framework | ui-data-framework-neutral |
| brand or showcase | ui-visual-premium |
| mobile or H5 | ui-mobile-premium |
| standard | baseline frontend-development only |
| rich motion | add motion-gsap |
| advanced motion | add motion-gsap-advanced |
| review phase | add ui-polish |

None and micro motion use CSS or native behavior first. UI polish is never an initial design source.

## Quality Boundary

A Profile selection is guidance, not acceptance evidence. UI delivery requires an observed build plus the generated project frontend experience record and verifier. Initialization validates only that this contract exists; it does not claim an unfinished page passed UX acceptance.

## Vendor Boundary

- Ant Design is an opt-in React dependency, not a Skill package.
- Taste and UI UX Pro Max are stage-specific design adaptations.
- GSAP is split into rich and advanced motion Profiles.
- Impeccable is review-only and includes no provider hooks.
- Handoff writes only to docs/handoffs.
- Headroom is intentionally excluded.
