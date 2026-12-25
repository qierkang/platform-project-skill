---
name: frontend-interaction-components
description: Use when implementing or upgrading production React pages that need date pickers, searchable command menus, dropdowns, radio groups, toasts, OTP inputs, animated numbers, carousels, drag-and-drop sorting, file uploads, data tables, or anchored tooltips; route each need to an opt-in component library while reusing the existing design system.
---

# Frontend Interaction Components

Use this Skill after `ui-experience-orchestrator` selects the production UI Profile and before adding an interaction component or a dependency. This Skill is guidance only: it never installs packages, edits package manifests, or runs registry commands by itself.

## First inspect

1. The owning package's `package.json`: existing UI library, React major, Node engine, package manager, and lockfile.
2. `docs/架构与设计/DESIGN.md`, design tokens, and the real component tree.
3. [`component-library-matrix.md`](references/component-library-matrix.md) for routing and package names.
4. [`interaction-recipes.md`](references/interaction-recipes.md) for the exact pattern.
5. [`verification-checklist.md`](references/verification-checklist.md) before calling the change complete.

## Selection rules

1. **Existing design system first.** In an Ant Design project use its DatePicker, Select, Radio, Table, Upload, Popover/Tooltip, message/notification for needs it already covers. Do not add a second component kit for the same role.
2. **Native controls next when sufficient:** `<select>`, `<input type="radio">`, `<input type="date">`, `<dialog>`. They stay accessible and add no dependency.
3. **A listed library only for a missing capability or verified experience gap** — for example a command palette, animated number, drag-sort, or headless table. Do not install all ten libraries at once.
4. **One capability, one library.** Install only the package the current task uses, with the project's package manager; keep the lockfile change in the same change. State why the existing system or native control was insufficient.
5. **Check React peer range and Node engine before choosing.** The latest release is not automatically compatible. Example: `react-dropzone@20.2.3` declares `node >= 22` while the template CI baseline is Node.js 20 — verify compatibility or choose a compatible major instead of ignoring engine warnings; a Node upgrade is a separate, approved change.
6. **Do not mix majors or duplicate libraries.** Do not copy examples from an older major's documentation into a newer major project without checking the installed major's documentation. For `dnd-kit`, note that the repository ships both classic packages and newer React-named packages.
7. **Loading this Skill is not permission to install.** Initialization and `--with-agent-skills` upgrades add guidance only; the next approved UI task decides what dependency to add.
8. **Dropdown, select, and radio do not require a new library.** Use the existing design system or native HTML semantics; use Floating UI only as a positioning primitive when a custom popover or combobox is genuinely needed. `cmdk` is a command menu, not a form select.

## Non-negotiable interaction contract

- **Keyboard:** Tab reaches the trigger; Enter/Space opens; Escape closes; arrow keys move through listbox/menu/calendar where the pattern requires; focus stays visible and returns to the trigger on close.
- **States:** loading, empty, error, success, disabled, permission, and stale-data are designed states, not incidental.
- **Async:** show pending feedback, block duplicate submission, support cancel/retry where relevant, and ignore or abort stale responses.
- **Accessibility:** semantic elements and roles, accessible names, and an `aria-live` message only where one is appropriate. Do not rebuild a custom widget when a native or design-system control works.
- **Motion:** respect `prefers-reduced-motion`; use motion to explain change, never to delay input. Rich/advanced GSAP motion still requires the motion Profile; do not add GSAP for simple CSS transitions.
- **Responsive:** test desktop and a narrow mobile viewport; floating layers flip and shift inside the viewport; touch targets stay usable.
- **Safety:** never log or persist OTPs, tokens, file contents, or secrets; validate uploaded type and size on the server too; confirm destructive actions.
- **Data:** preserve stable row identity, put durable filter state in the URL where useful, and show loading/empty/error states for async data.

## Verification

- Produce changed component code, any opt-in dependency change, and real keyboard/browser evidence.
- Run the affected package build and available tests.
- After the page really runs, update `docs/测试与验收/frontend-experience.json` and run `bash scripts/util-verify-frontend-experience.sh`.
- The gate requires `keyboard`, `visible_focus`, `responsive`, `reduced_motion`, `motion_cleanup`, `stable_layout`, and `large_data_strategy`, plus the required states and both viewports.
- A successful build or a static screenshot alone does not prove interaction behavior. Do not report a component complete without exercised behavior.

## Reference map

| Need | Read |
|---|---|
| Choose a library, check package names and compatibility | [`component-library-matrix.md`](references/component-library-matrix.md) |
| Date field, searchable select, dropdown, radio group, toast, command menu, OTP, animated number, carousel, drag sort, upload, data table, floating layer | [`interaction-recipes.md`](references/interaction-recipes.md) |
| Completion checks and evidence | [`verification-checklist.md`](references/verification-checklist.md) |
