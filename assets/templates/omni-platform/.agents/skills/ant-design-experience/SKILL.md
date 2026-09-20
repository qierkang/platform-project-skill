---
name: ant-design-experience
description: Implement React management-console and data-product interfaces with Ant Design. Use only when the selected Profile is ui-enterprise-react or the existing React project already uses Ant Design; do not use for mobile-first or non-React surfaces.
---

# Ant Design Experience

Ant Design is a component dependency, not an always-on project Skill.

1. Inspect the owning package, existing components, tokens, and versions.
2. Install or upgrade antd only when the selected Profile requires it; initialization must not modify dependencies.
3. Map docs/product/design/DESIGN.md tokens through the theme provider instead of accepting a generic admin appearance.
4. Prefer semantic forms, tables, drawers, feedback, and navigation with keyboard access and visible focus.
5. Implement filters, saved views, bulk actions, pagination, loading, empty, error, and permission states.
6. Use responsive composition rather than shrinking desktop tables onto touch screens.

Do not force Ant Design into mobile or another established component system. Avoid broad global CSS overrides and verify dependency impact plus the affected build.
