# Frontend Package Rules

## Scope

These rules apply to `omni-platform-front/`, the React + Vite management interface.

## First Read

1. This file and the package `README.md`
2. `package.json`, `src/main.tsx`, and nearby files for the requested surface
3. `../.agents/skills/frontend-development/SKILL.md` for implementation
4. ../.agents/skills/ui-experience-orchestrator/SKILL.md before page design or implementation
5. ../.agents/skills/frontend-interaction-components/SKILL.md before adding a date, select, radio, toast, command menu, OTP, number flow, carousel, drag-sort, upload, table, or floating component
6. The Profile-selected Skills for design system, data UX, motion, or polish
7. ../.agents/skills/frontend-code-review/SKILL.md for review

## Boundaries

- Keep management-interface code inside this package; do not move mobile or server concerns here.
- Use TypeScript and existing React/Vite patterns before adding dependencies or abstractions.
- Preserve semantic HTML, visible keyboard focus, responsive stability, and explicit loading/error/empty states.
- Keep API access behind typed boundaries rather than embedding transport details throughout UI components.
- Run this package's build after source changes and use browser evidence for visual or interaction changes.
- Select surface, stack, motion, phase, and artifact through ../scripts/util-select-agent-profiles.sh before broad UI work. HTML prototypes stay under docs/架构与设计/原型; production code stays in this package.
- Ant Design is opt-in for the React enterprise Profile; rich GSAP motion is opt-in and must support reduced motion and cleanup.
- Production React implementation automatically selects the `ui-interaction-components` Profile. Reuse Ant Design or native controls first; add only the listed component library needed by the current task, with the project package manager and a React/Node compatibility check. Do not preinstall the library list.
- After real UI work, complete ../docs/测试与验收/frontend-experience.json and run ../scripts/util-verify-frontend-experience.sh.
