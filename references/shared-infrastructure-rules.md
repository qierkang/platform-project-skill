# Shared Infrastructure Rules

## Default Decision

Platform projects MUST reuse shared infrastructure first:

- PostgreSQL: prefer an existing shared PostgreSQL container or managed PostgreSQL service.
- Redis: prefer an existing shared Redis container or managed Redis service.
- New projects create their own database / schema / role / Redis namespace, not their own database container, when shared infrastructure is reachable.

Standalone PostgreSQL / Redis containers are fallback only.

## Local Defaults

Use the current workspace defaults unless the user gives a different environment:

| Service | Host | Port | Notes |
|---|---:|---:|---|
| PostgreSQL | `127.0.0.1` | `5432` | Shared Docker PostgreSQL |
| Redis | `127.0.0.1` | `6379` | Shared Docker Redis |

## Server Defaults

On Docker hosts, prefer a server-level shared PostgreSQL / Redis container and connect application containers through one of these stable options:

- Same Docker network service name when the shared infra is intentionally attached to that network.
- `host.docker.internal:host-gateway` when the shared service is exposed on the host port.
- A managed database hostname when production uses external infrastructure.

## Compose Rule

`docker-compose.yml` must not start PostgreSQL / Redis by default when shared infrastructure is expected.

Allowed fallback pattern:

- Put standalone PostgreSQL / Redis services behind a `standalone-infra` profile.
- Document the fallback command explicitly.
- Keep default `.env.example` pointed at shared infrastructure.

Example fallback command:

```bash
cp .env.standalone.example .env
docker compose --profile standalone-infra up -d --build
```

## Documentation Rule

README and deployment docs must state the infrastructure choice clearly:

- "Default: reuse shared PostgreSQL / Redis."
- "Fallback: enable `standalone-infra` only when shared infrastructure is unavailable."
- Do not present project-owned database containers as the default path.

## Stop Conditions

- If shared infrastructure credentials are unknown, write placeholders in `.env.example` and ask for runtime credentials; do not invent secrets.
- If a project already has a database container, do not delete it until data is backed up, restored into the shared database, and verified.
- If production traffic depends on the old container, cut over the app first, verify API reads from shared DB, then remove old container and data directory.
