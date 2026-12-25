---
name: frontend-development
description: Build or refactor user interfaces using the project's existing frontend stack. Use for components, pages, interactions, state, accessibility, responsive layout and API integration. Do not replace an existing framework or use for server-only changes.
---

# Frontend Development

Locate the actual front/mobile packages and existing framework first; React/TypeScript is the new-template default, not a mandate for an existing project.

## Required Context

1. Read the target package README and its `package.json`.
2. Read the current entry point and nearby components before choosing a pattern.
3. Read [`references/component-checklist.md`](references/component-checklist.md) when component ownership, interaction, accessibility, or responsive behavior matters.
4. Use `karpathy-guidelines` for scope control and verification discipline.
5. For production React interaction components (date picker, select/radio, toast, command menu, OTP, animated number, carousel, drag sort, upload, table, popover), read `frontend-interaction-components` before choosing a library. Reuse the existing design system or native control first; it adds guidance, not dependencies.

## Defaults

- Keep state at the lowest owner that needs it; lift only for real coordination.
- Prefer semantic HTML and visible keyboard focus.
- Keep loading, empty, error, and disabled states explicit.
- Reuse existing tokens, components, utilities, and API clients before adding new ones.
- Add a third-party interaction library only for a capability the existing system lacks; follow the Profile-selected `frontend-interaction-components` matrix and check React/Node compatibility before installing.
- Keep network access behind a typed boundary; do not scatter raw fetch calls across presentation components.
- Use stable responsive dimensions and verify narrow and wide layouts when UI changes.

## Verification

Run the affected package build from the repository root. Use browser or screenshot verification for visual or interaction changes when available.
