# Interaction Recipes

Use the recipe matching the user's intent. Every recipe starts from the existing design system: inspect it before choosing a library from [`component-library-matrix.md`](component-library-matrix.md).

## Shared acceptance rules

- One trigger, one open surface. Escape closes; focus returns to the trigger; the trigger shows its expanded state.
- Keyboard path exists for every action. Do not trap focus except inside a deliberate modal dialog.
- Loading, empty, error, success, disabled, permission, and stale-data states are represented, not left to chance.
- Async actions show pending feedback and block duplicate submission. Abort or ignore stale responses.
- Floating content stays inside the viewport, flips when space is short, and remains reachable at 320–375px width.
- Respect `prefers-reduced-motion`; never make motion a requirement for understanding or completing the task.

## 日期选择 / Date field

1. Reuse the design system's DatePicker if it exists (Ant Design DatePicker, or the project's established date control). Do not add `react-day-picker` merely to change styling.
2. For a custom calendar, use `react-day-picker` with the project's locale. Show the field label, expected format, and validation error next to the field.
3. Support: select with mouse, arrow-key grid navigation, Enter/Space to pick, Escape to close, focus return to the trigger, disabled dates, min/max, clear, today shortcut if useful, and month/year navigation.
4. Decide the timezone and date-only semantics before coding. Store date-only values as local calendar dates or a documented date string; do not silently convert through UTC. Reuse the project's date library and locale rather than mixing versions.
5. A popover wrapper should be a real dialog/popover with a label; if Floating UI positions it, still provide `aria-expanded`, `aria-controls`, and keyboard focus handling.
6. Verify: picking a date by keyboard and pointer; disabled date cannot be chosen; closing returns focus; the selected value is formatted per locale; invalid input shows a field-level error.

## 下拉框 / Select and combobox

1. Plain form selection: use the existing design system's Select or a native `<select>` with a real `<label>`. A searchable select uses the design system's built-in search support (for example Ant Design `showSearch`), not a new kit.
2. Command-style search is different: use `cmdk` only for a command palette or action launcher, not as a form field. Never present a command palette as the only way to choose a form value.
3. If building a custom combobox is truly unavoidable, use the project's existing accessible primitive (Radix/React Aria/Ant Design). Floating UI is the positioning layer, not the combobox implementation.
4. Required behavior: `aria-expanded`, `aria-controls`, listbox/option roles or the design-system equivalent, active option announcement, type-ahead if supported, shown selection, clear action, loading/empty/no-results states, disabled options, Escape close, and focus return.
5. Keep open state local; persist meaningful filter/search state in the URL when it is a page-level filter. Do not fetch on every keystroke without debounce/cancellation.

## 单选 / Radio group

1. Use native `<input type="radio">` with a fieldset/legend or the design-system Radio.Group. Do not add a dependency for this control.
2. Visible labels wrap the control; group label explains the question. Tab enters the group, arrows move within it, Space selects; group reads as one choice.
3. Keep a real error message connected with `aria-describedby`; show "required" semantics without relying on color. Disabled and read-only states must look and behave disabled.
4. For one exclusive option from a long list, Select may be more compact; do not use radios for a command menu.

## 消息提示 / Toast

1. Sonner: mount `<Toaster />` once at the application root; call `toast()` from event handlers or service results. Do not render one toaster per page or per feature.
2. Use for ephemeral results: saved, copied, retried, failed-request, undo. Use inline field errors for validation and a dialog for blocking decisions.
3. Give destructive undoable actions an **Undo** action in the toast; keep destructive confirmation in the action flow, not only in a toast. Toast must not be the only place critical information exists.
4. Deduplicate loading/result messages for one action. Keep the message short, match design-system typography/theme, and verify screen-reader announcement without noisy duplicate live regions.
5. Verify: success and error paths, long text, rapid repeated actions, stacked toasts, reduced motion, and visible dismiss/action keyboard access.

## 搜索面板 / Command menu (cmdk)

1. Use `cmdk` for Cmd/Ctrl+K command palette, quick navigation, action search, or a searchable action menu. Not for every search field.
2. Compose with one dialog surface. There must be a single focus trap; avoid nesting inside another focus-trapped modal. Close on Escape, restore focus to the element that opened it, and keep the trigger available (e.g. a visible "Search" button).
3. Provide a meaningful placeholder, grouped results, selected-item indication, empty/no-results/loading/error states, and disabled items. For async results, debounce and ignore stale responses.
4. Keyboard: arrow up/down moves highlight, Enter activates, Escape closes. Mouse hover also updates the active item. The highlighted item must be announced or visually obvious.
5. Verify: open/close by keyboard, empty query, no results, slow request, selection result, back navigation, and focus return.

## 验证码 / One-time-code input

1. Use `input-otp`; label it ("Verification code"), set the expected length, and keep one logical input. Use an OTP-friendly autocomplete token (`one-time-code`) and numeric input mode for numeric codes.
2. Support paste and one-time-code autofill across the whole code. Autofocus the first cell when reasonable; do not block paste by moving focus after every key.
3. Auto-submit only when the code is complete and unambiguous; otherwise give an explicit verify action. Show a resend cooldown, error text tied to the field, and expired-code recovery.
4. Never log, store in localStorage, or put a code in a URL. Clear the value after successful verification; protect against double submits.
5. Verify: paste full code, type character by character, backspace between cells, wrong code error, resend timer, screen-reader label, reduced-motion cell transition.

## 数字滚动 / Animated number

1. Use `@number-flow/react` for a value change where motion explains what changed: KPI highlights, balances, live counters. Keep normal table/list values static and formatted.
2. Format with the project's locale and required precision/currency before display; avoid mixing unformatted raw digits. Reserve width to avoid layout shift.
3. Respect reduced-motion by showing the final value without animation. Do not animate continuously or on every render; only animate meaningful changes. Stop or omit when the tab is hidden.
4. Keep an accessible readable value; the final value must be copyable/readable by screen readers. Do not use animation to obscure precision.
5. Verify: initial value, update value, long numbers, negative/percent/currency, reduced-motion path, tab switch, and layout stability.

## 轮播图 / Carousel

1. Use `embla-carousel-react` for image/content galleries. Prefer a plain grid for a few images when no carousel behavior is needed.
2. Provide previous/next buttons with accessible names, slide position ("2 / 5"), keyboard operation, swipe on touch, and visible focus. Offscreen slides must not become keyboard traps.
3. Autoplay is optional: if used, pause on hover, focus, touch, and reduced motion; never autoplay critical content. Place an opt-in optional autoplay plugin only when required.
4. Provide image alt text and a textual title/summary for each meaningful slide. Do not put essential navigation only inside a carousel.
5. Verify: arrows, keyboard, swipe, resize, reduced motion, focus order, and no horizontal page scrollbar.

## 拖拽排序 / Drag-and-drop sort

1. Use `dnd-kit` for sortable lists/cards. Check the package family: current React quickstart uses `@dnd-kit/react` (plus `@dnd-kit/helpers` for sortable move); an existing project on `@dnd-kit/core` + `@dnd-kit/sortable` + `@dnd-kit/utilities` stays on that family. Do not mix families.
2. Provide a keyboard sensor and announce the result; dragging must not be the only way to reorder. Add Move up/down actions or a menu when ordering is important.
3. Use a drag handle and activation constraint where clicking must still work. Keep pointer/touch scrolling usable. Set a clear active, over, and dropping state.
4. Persist the new order optimistically and roll back on error; show saving/error state. Use stable item IDs, and avoid rebuilding data from array index.
5. Verify: mouse drag, keyboard reorder, touch, escape cancels, rapid moves, failed save rollback, screen-reader announcement, reduced motion.

## 上传文件 / File upload

1. Use `react-dropzone` for a drop area plus a normal click/Enter file input. The input must remain accessible; drag-and-drop cannot be the only path. Show upload constraints (types, max size, count) before selection.
2. Validate type, size, and count on the client for fast feedback **and** on the server as the authority. Do not trust a file's extension alone. Show per-file name, progress, success, error, retry, and remove.
3. Use object URLs only for previews and revoke them when removed; avoid loading huge files into memory when not needed. Limit concurrent uploads and cancel in-flight requests where supported.
4. Check Node engine compatibility before installing (see the matrix); do not silently accept an engine warning. Keep a compatible version or propose a Node change separately.
5. Verify: select via keyboard button, drag/drop, multiple files, reject wrong type/size, cancel/retry, remove, error message, mobile path, and server-side rejection.

## 表格 / Data table

1. If the project uses Ant Design Table (or an existing table component), stay with it: sorting, filtering, pagination, selection, loading/empty/error already exist there.
2. Use `@tanstack/react-table` for a genuinely headless/custom data grid. Do not use it to recreate a basic design-system table. Read the installed major's docs (v9 examples differ from v8).
3. Define stable column IDs and `getRowId`; keep sorting/filtering/pagination state consistent with server query parameters when data is remote. Distinguish client-side from server-side operations.
4. Render semantic table elements with accessible header names and `aria-sort`/sort controls. Include empty/no-result/loading/error states, selection semantics, bulk-action confirmation, and disabled states.
5. For large data, use explicit pagination or virtualization strategy; do not fetch/render everything by default. Keep row actions reachable by keyboard.
6. Verify: sort with keyboard, filter, paginate, select/bulk action, empty, error, server response, narrow viewport, and row identity after update.

## 浮层 / Tooltip, popover, dropdown

1. Prefer the design-system Tooltip/Popover/Dropdown when available. Use `@floating-ui/react` for a custom floating layer that needs anchor positioning, flip, shift, size, and dismiss behavior.
2. Compose accessible interaction: hover and focus for tooltip trigger, Escape and outside click to dismiss, correct role (`tooltip` vs `dialog`/menu), `aria-describedby` or labelled trigger, and focus handling for interactive content.
3. A tooltip is supplementary only; never hide essential text or an action there. Popovers that contain form controls need focus management and a visible close path.
4. Scope placement relative to viewport and portal layers; verify at mobile widths and inside overflow-hidden containers. Do not put a second positioning library on top of an existing design-system popover.
5. Floating UI is not a full select. For a select/combobox use the design system or an accessible primitive; Floating UI only positions it.
