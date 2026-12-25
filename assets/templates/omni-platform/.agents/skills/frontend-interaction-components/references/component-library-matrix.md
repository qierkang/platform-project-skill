# Component Library Matrix

Use this file to choose a production React interaction component. Values were checked on 2026-12-25 (Asia/Shanghai) against the npm registry and each repository's documentation. Releases and peer/engine ranges change: re-check them before adding a dependency instead of copying a version blindly.

## Routing matrix

| Need | Library and package | Reviewed release | Use when | Do not use for |
|---|---|---|---|---|
| Toast / message feedback | [sonner](https://github.com/emilkowalski/sonner) · `sonner` | 2.0.8 | Success, error, loading, undo feedback after an action; one root `<Toaster />` and `toast()` | Field validation, blocking confirmation, or any message that must be read later only in a toast |
| Command palette / searchable action panel | [cmdk](https://github.com/dip/cmdk) (formerly `pacocoursey/cmdk`) · `cmdk` | 1.1.1 | Cmd/Ctrl+K command menu, action switcher, fuzzy/command search | A normal form select or combobox; it is not a replacement for Select |
| One-time-code input | [input-otp](https://github.com/guilhermerodz/input-otp) · `input-otp` | 1.5.0 | SMS/email OTP, verification code with paste and autofill | Password, phone number, or free-form text inputs |
| Animated numbers | [number-flow](https://github.com/barvian/number-flow) · `@number-flow/react` | 0.6.2 | KPI/metric value changes where motion clarifies the change | Every table cell, fast-updating data rows, or numbers that must never move |
| Carousel / slider | [embla-carousel](https://github.com/davidjerleke/embla-carousel) · `embla-carousel-react` | 8.6.0 | Image gallery and content slide shows with touch/swipe support | A primary navigation/table substitute, or content that only works when a slider can autoplay |
| Drag-and-drop sorting | [dnd-kit](https://github.com/clauderic/dnd-kit) · `@dnd-kit/react` plus `@dnd-kit/helpers` for sortable lists; legacy projects may already use `@dnd-kit/core` + `@dnd-kit/sortable` + `@dnd-kit/utilities` | current React quickstart: `@dnd-kit/react` 0.5.4; classic: `@dnd-kit/core` 6.3.1, `@dnd-kit/sortable` 10.0.0, `@dnd-kit/utilities` 3.2.2 | Reordering cards, lists, kanban items, or upload order | Making drag the only way to reorder, or adding drag where simple up/down buttons suffice |
| Calendar / date picking | [react-day-picker](https://github.com/gpbl/react-day-picker) · `react-day-picker` | 10.0.3 | Single date or date-range calendar when the existing design system has no suitable picker | Replacing an existing DatePicker just for appearance; dates are not the only free-text format |
| File upload | [react-dropzone](https://github.com/react-dropzone/react-dropzone) · `react-dropzone` | 20.2.3 | Drag-and-drop plus click upload with accept/size/multiple constraints | Making drag-and-drop the only upload path, or skipping server-side validation |
| Data table / grid | [TanStack Table](https://github.com/TanStack/table) · `@tanstack/react-table` | 9.3.8 | Headless custom table: sorting, filtering, pagination, selection, column sizing, server-driven data | Duplicating Ant Design Table in an existing Ant Design admin; use it when the design system table is insufficient |
| Popper / anchor positioning | [Floating UI](https://github.com/floating-ui/floating-ui) · `@floating-ui/react` (React), `@floating-ui/dom` for vanilla | 0.27.20 (`@floating-ui/dom` 1.8.1) | Custom tooltips, popovers, dropdowns, context menus that need collision-aware positioning | As a complete accessible Select/Combobox; it only supplies positioning and interaction primitives |

## Compatibility notes

- **peer ranges (reviewed):** `sonner` React `^18 || ^19`; `cmdk` React `^18 || ^19`; `input-otp` React `^16.8 || ^17 || ^18 || ^19`; `@number-flow/react` React `^18 || ^19`; `embla-carousel-react` React `^16.8 || ^17 || ^18 || ^19`; `@dnd-kit/react` React `^18 || ^19`; `react-day-picker` React `>=16.8` and Node `>=18`; `react-dropzone@20.2.3` React `>=18` and Node `>=22`; `@tanstack/react-table` React `>=18` and Node `>=20`; `@floating-ui/react` React `>=17`.
- **`react-dropzone` runtime trap:** `20.2.3` declares Node `>=22`, while this template's CI baseline is Node.js 20. Do not ignore engine warnings. Choose an older compatible major (the 14.3.8 line declares Node `>=10.13`) only after checking its API and security status, or propose a Node upgrade as a separate approved change. Verify with the project's actual package manager before installing.
- **`react-day-picker` 10.x** brings `date-fns` `^4.1.0` and `@date-fns/tz`. Check whether the project already uses `date-fns` 3.x to avoid an unnecessary duplicate/forced upgrade; use the project's date-library decision instead of adding both.
- **`dnd-kit` has two package families.** The repository's current React quickstart uses `@dnd-kit/react` (and `@dnd-kit/helpers` for sortable move logic). The older project path is `@dnd-kit/core` + `@dnd-kit/sortable` + `@dnd-kit/utilities`. Pick the one that matches official docs for the installed major; never mix them in one feature.
- **`cmdk` is built on Radix dialog primitives.** If the project has a different Radix version or an existing accessible Dialog, inspect dedupe/focus behavior. Do not introduce two focus traps; use one dialog surface.
- **TanStack Table is headless.** You own semantic table markup, accessible sort controls, column headers, empty/loading states, and responsive behavior. Version 9.x examples may differ from v8; read the installed major's documentation.
- **Floating UI is not a widget library.** It provides positioning/flip/shift plus React interaction hooks. For a Select/Combobox, prefer the design system or a complete accessible primitive (for example Radix, React Aria, or Ant Design); for a plain tooltip, prefer the design-system Tooltip first.
- **Ant Design first.** In a React admin that already uses Ant Design, DatePicker, Select, Radio, Table, Upload, Popover/Tooltip, Dropdown, message, and notification already cover many rows above. Add a library only for the missing capability, and record why.
- **No automatic installs.** Scaffolding and `--with-agent-skills` upgrades install guidance only. Run the project's package manager (`pnpm add` here) only when the approved task actually uses the library, and keep the lockfile change in the same change.

## Authored local guidance

This Skill is original local guidance. It does not copy upstream code or upstream Skills and does not run installers, hooks, global MCP registration, or user-level configuration. The ten repositories and their pinned commits are recorded in `../../../vendor-skills.lock.json` and `../../../VENDOR-NOTICES.md` (relative to this file). All ten license files report MIT at the reviewed commits; preserve upstream license notices if you copy example code.
