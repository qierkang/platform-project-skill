# Frontend Package Rules

## Scope

These rules apply to `omni-platform-front/`, the React + Vite management interface.

## First Read

1. This file and the package `README.md`
2. `package.json`, `src/main.tsx`, and nearby files for the requested surface
3. `../.agents/skills/frontend-development/SKILL.md` for implementation
4. ../.agents/skills/ui-experience-orchestrator/SKILL.md before page design or implementation
5. The Profile-selected Skills for design system, data UX, motion, or polish
6. ../.agents/skills/frontend-code-review/SKILL.md for review

## Boundaries

- Keep management-interface code inside this package; do not move mobile or server concerns here.
- Use TypeScript and existing React/Vite patterns before adding dependencies or abstractions.
- Preserve semantic HTML, visible keyboard focus, responsive stability, and explicit loading/error/empty states.
- Keep API access behind typed boundaries rather than embedding transport details throughout UI components.
- Run this package's build after source changes and use browser evidence for visual or interaction changes.
- Select surface, stack, motion, phase, and artifact through ../scripts/util-select-agent-profiles.sh before broad UI work. HTML prototypes stay under docs/product/design/prototypes; production code stays in this package.
- Ant Design is opt-in for the React enterprise Profile; rich GSAP motion is opt-in and must support reduced motion and cleanup.
- After real UI work, complete ../docs/testing/frontend-experience.json and run ../scripts/util-verify-frontend-experience.sh.
