---
name: ui-experience-orchestrator
description: Route frontend work to the correct project UI, data-experience, motion, and polish skills. Use before designing or implementing a page, interaction, dashboard, mobile surface, or visual redesign so only compatible Profiles guide the work.
---

# UI Experience Orchestrator

Do not equate more animation or more Skills with better user experience.

## Required Facts

Determine surface, stack, motion, and phase before selecting a Profile:

- surface: admin, data, brand, standard, or mobile
- stack: react or other
- motion: none, micro, rich, or advanced
- phase: plan, build, or review

Run scripts/util-select-agent-profiles.sh when available. If a fact cannot be derived, use the least invasive choice and state the assumption.

## Precedence

1. Explicit user requirements and accessibility needs.
2. Existing AGENTS.md, docs/design/DESIGN.md, tokens, and component system.
3. One primary UI Profile.
4. One optional motion Profile.
5. ui-polish only after a running implementation exists.

## Experience Contract

- Prioritize task completion, hierarchy, feedback, and recovery over decoration.
- Treat loading, empty, error, success, disabled, permission, and stale-data states as behavior.
- Use image_gen when the requested deliverable is a design image.
- Run the affected build and frontend experience gate before calling the UI complete.
