---
name: ui-experience-orchestrator
description: Use before UI design or redesign of pages, dashboards, mobile surfaces and design systems. Route HTML prototype, production implementation, data, interaction, motion and polish Profiles. Covers menu navigation, Sliding Active Indicator, AI Blueprint Reveal and Agent Build cursor animation. 菜单、标签、滑动选中、蓝图渐进显现、多鼠标构建。
---

# UI Experience Orchestrator

Do not equate more animation or more Skills with better user experience.

## Required Facts

Determine surface, stack, motion, phase, and artifact before selecting a Profile:

- surface: admin, data, brand, standard, or mobile
- stack: react or other
- motion: none, micro, rich, or advanced
- phase: plan, build, or review
- artifact: implementation, prototype, wireframe, or design-system

Run scripts/util-select-agent-profiles.sh with all five facts when available. Infer `artifact` from the requested deliverable: HTML mockup/clickable exploration means `prototype`, low-fidelity exploration means `wireframe`, token/component review means `design-system`, and changes to the real application mean `implementation`. If a fact cannot be derived, use the least invasive choice and state the assumption.

## Precedence

1. Explicit user requirements and accessibility needs.
2. Existing AGENTS.md, docs/架构与设计/DESIGN.md, tokens, and component system.
3. For prototype, wireframe, or design-system artifacts: `ui-prototype-html` only.
4. For implementation: one primary UI Profile (or baseline `frontend-development` for `standard`) plus the `ui-interaction-components` Profile and an optional motion Profile.
5. ui-polish only after a running production implementation exists.
6. For production React interaction components — date picker, select/radio, toast, command menu, OTP, animated number, carousel, drag sort, upload, table, popover — load `frontend-interaction-components` and its matrix/recipes. Reuse the existing design system or native control before adding a dependency; loading that Skill installs nothing.

## Experience Contract

- For single-select menus, sidebars or tabs, read [motion patterns](references/motion-patterns.md) and prefer a Sliding Active Indicator. For explicitly designated progressive reveals, use AI Blueprint Reveal, optionally with Agent Build cursors. Never infer a full-page animation from the dashboard type alone.
- Prioritize task completion, hierarchy, feedback, and recovery over decoration.
- Treat loading, empty, error, success, disabled, permission, and stale-data states as behavior.
- Use image_gen when the requested deliverable is a design image.
- Use `baoyu-design-prototyping` for HTML design artifacts; never use its HTML or screenshots as formal raster assets or production implementation evidence.
- Run the affected build and frontend experience gate before calling the UI complete.
