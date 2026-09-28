---
name: project-verification
description: Verify changes or release readiness for this platform repository. Use when asked to test, validate, run checks, diagnose verification failures, or prove that an implementation works across packages, Docker configuration, HTTP health, or browser behavior.
---

# Project Verification

Verification must match the changed surface and produce real evidence.

## Read Order

1. Read root and affected package build/test configuration (`package.json` in the default Node template); never assume scripts exist or impose the template stack on an existing project.
2. Read [`references/verification-matrix.md`](references/verification-matrix.md).
3. Inspect current changes to choose the narrowest checks that cover them.

## Workflow

1. Run focused tests when the repository exposes an applicable test command.
2. Run the affected package build.
3. Expand to the root build for shared or cross-package changes.
4. Validate both default and `standalone-infra` Docker Compose configurations when deployment files change.
5. Use HTTP, browser, or screenshot evidence when the request changes runtime or visual behavior.
6. Report commands, results, and anything skipped or blocked.
7. If a task scope snapshot exists, run its `check` before declaring completion. A passing build cannot waive scope violations.
8. For database changes, follow the backend Skill's `references/database-migrations.md`: prove clean initialization, existing-data upgrade and repeated execution using the project's existing migration tool. Never report schema synchronization from generated files alone.

## Guardrails

- A passing typecheck is not runtime proof.
- A healthy login or process is not proof that the requested workflow works.
- Do not hide failed checks behind unrelated passing checks.
- Do not claim coverage percentages unless a real coverage tool produced them.
