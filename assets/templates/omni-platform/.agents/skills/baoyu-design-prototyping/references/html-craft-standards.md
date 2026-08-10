# HTML Craft Standards

These standards preserve the high-value HTML craft principles from Baoyu Design while respecting the project's design system and production boundaries.

## Design Quality

- Begin from real product context, not a generic admin template. Match the project's vocabulary, copy tone, palette, density, shadows, borders, states, and motion language.
- Establish the system before composing screens: color roles, type scale, spacing rhythm, grid, radii, elevation, icon treatment, density, and interaction tone.
- Make hierarchy obvious without relying on decoration. A screen should expose its primary task, current state, and next action within seconds.
- Provide 3-5 genuinely different directions when exploration is requested. Vary navigation, hierarchy, density, layout, and interaction—not only color.
- Reject common AI-design residue: decorative gradients, excessive glass effects, arbitrary pills, interchangeable card grids, fake metrics, emoji-as-icons, and motion without product meaning.
- Do not add filler sections or invented capabilities to make a layout look complete. Empty space is preferable to false content.
- Use real project copy and representative data shapes. Clearly label assumptions and planned functionality.

## Typography and Color

- Use project fonts first. For mixed Chinese and Latin, prefer `-apple-system, "SF Pro Text", "PingFang SC", "Noto Sans SC", sans-serif` unless the design contract specifies another stack.
- Give CJK body text enough line height, normally 1.7-1.8 for reading surfaces, and apply correct `lang` attributes.
- Use a compact, intentional type scale. Keep labels readable and avoid using tiny text as a way to fit an overloaded layout.
- Use semantic color roles rather than raw one-off values. Preserve contrast, focus visibility, error distinction, and non-color status cues.
- If no brand palette exists, propose alternatives for approval instead of silently defaulting to blue-purple technology styling.

## Layout and Responsive Behavior

- Prefer CSS Grid or Flexbox with `gap` for sibling layout. Avoid whitespace-dependent inline layout and margin chains.
- Keep stable dimensions for navigation, controls, tables, cards, boards, and fixed-format surfaces so content does not jump or overlap.
- Design desktop and mobile composition intentionally; do not merely shrink desktop columns.
- Test long Chinese labels, long English labels, dense data, empty data, validation messages, browser zoom, and narrow widths.
- Fixed-size artboards must scale into the viewport without clipping and keep navigation controls outside the scaled canvas.
- Mobile tap targets must be at least 44px, with safe spacing between destructive and primary actions.

## HTML and State Architecture

- Use semantic HTML landmarks, headings, labels, buttons, links, lists, tables, dialogs, and forms correctly.
- Close every non-void element, use double-quoted attributes, and keep editable copy in leaf nodes.
- Prefer CSS custom properties and classes. Reserve inline styles for computed runtime values.
- Use one owner for shared state. Do not duplicate state across unrelated scripts or components.
- Split larger prototypes along coherent boundaries: content/data, icons/assets, presentational regions, and one stateful application owner.
- Preserve user progress where refresh is part of the review loop, but do not store secrets or sensitive production data in localStorage.

## Interaction and Motion

- Every visible control must work or be clearly marked unavailable. Static decorations must not look clickable.
- Support pointer, keyboard, and touch paths. Provide visible focus, sensible tab order, escape behavior, and focus restoration for overlays.
- Model realistic loading, empty, error, success, disabled, permission, stale-data, validation, and retry states where the flow needs them.
- Motion must explain state, spatial change, hierarchy, or continuity. Support `prefers-reduced-motion` and avoid infinite decorative loops.
- Keep transitions interruptible and prevent duplicate submissions, modal stacking, scroll traps, and layout shift.

## Assets and Icons

- Reuse licensed project assets and component icons before inventing substitutes. Copy only referenced assets into the prototype folder.
- Do not use emoji as generic interface icons unless the existing brand system does.
- HTML/CSS/SVG may be used for interface components inside the prototype, but never to fake a formal raster asset. When the design needs an illustration or product image, use a labeled placeholder or the separate approved image-generation workflow.
- Preserve attribution for stock, imported, or third-party assets.

## Review Standard

A visually impressive static frame is insufficient. The artifact must remain coherent under real content, alternative states, keyboard use, narrow viewports, and repeated interactions. Favor product clarity and faithful system behavior over novelty when they conflict.
