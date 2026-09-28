---
name: backend-development
description: Build or refactor the project's existing server stack. Use for routes, schemas, validation, errors, environment configuration, persistence and versioned database migrations. Do not replace the existing framework or use this skill for review-only requests.
---

# Backend Development

Locate the existing server package and its actual stack first. The new-project template uses TypeScript/Fastify; upgrading an existing project must not impose that stack.

## Required Context

1. Read the server README, its actual build/dependency configuration, and nearby routes or services.
2. Read [`references/api-checklist.md`](references/api-checklist.md) for API, validation, error, or configuration work.
3. Use `karpathy-guidelines` for scope and verification discipline.
4. For schema changes, first read [`references/database-migrations.md`](references/database-migrations.md); reuse the existing migration authority and never connect to a database just to install a Skill.

## Defaults

- Validate untrusted input at the HTTP boundary.
- Keep transport, domain behavior, and infrastructure concerns separable as the server grows.
- Return stable status codes and error shapes; do not expose secrets or raw internal errors.
- Read secrets and environment-specific values from environment variables.
- Keep health endpoints cheap and distinguish process health from dependency readiness when both matter.
- Prefer explicit types and schemas over untyped objects.

## Verification

Run the server build and the narrowest available tests. Validate affected HTTP behavior when a runnable local service is available.
