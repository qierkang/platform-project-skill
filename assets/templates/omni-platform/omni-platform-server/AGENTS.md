# Server Package Rules

## Scope

These rules apply to `omni-platform-server/`, the TypeScript + Fastify service.

## First Read

1. This file and the package `README.md`
2. `package.json`, `tsconfig.json`, `src/main.ts`, and nearby server modules
3. `../.agents/skills/backend-development/SKILL.md` for implementation or review

## Boundaries

- Validate untrusted input at HTTP boundaries and keep request/response contracts explicit.
- Keep secrets and environment-specific values outside source control.
- Do not expose raw internal errors or sensitive payloads in responses or logs.
- Separate transport, domain behavior, and infrastructure concerns as the server grows.
- Run the server build after source changes and validate affected HTTP behavior when the service is runnable.
