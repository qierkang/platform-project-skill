# Mobile Package Rules

## Scope

These rules apply to `omni-platform-mobile/`, the React + Vite mobile web interface.

## First Read

1. This file and the package `README.md`
2. `package.json`, `src/main.tsx`, and nearby files for the requested surface
3. `../.agents/skills/frontend-development/SKILL.md` for implementation
4. ../.agents/skills/ui-experience-orchestrator/SKILL.md before page design or implementation
5. ui-mobile-premium Profile Skills when visual direction or design-system work is required
6. ../.agents/skills/frontend-code-review/SKILL.md for review

## Boundaries

- Design for narrow viewports and touch interaction first; verify wider layouts do not regress.
- Keep mobile-specific navigation, density, and interaction decisions in this package.
- Preserve semantic controls, visible focus, appropriate touch targets, and stable fixed-position surfaces.
- Reuse shared contracts deliberately; do not copy management-interface implementation by default.
- Run this package's build after source changes and use browser evidence for interaction or layout work.
- Select the mobile surface and artifact through ../scripts/util-select-agent-profiles.sh; do not inherit the Ant Design enterprise Profile. HTML prototypes stay isolated from production mobile code.
- Use CSS for micro-interactions; GSAP remains opt-in and must preserve touch, scrolling, reduced motion, and cleanup.
- After real UI work, complete ../docs/testing/frontend-experience.json and run ../scripts/util-verify-frontend-experience.sh.
