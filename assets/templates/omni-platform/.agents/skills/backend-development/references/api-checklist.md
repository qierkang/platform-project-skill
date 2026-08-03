# API Checklist

Load this checklist for routes, request handling, service integration, or backend review.

- Contract: request, response, status codes, and error shapes are explicit.
- Validation: params, query, headers, and body are validated before domain use.
- Authorization: authentication is not confused with permission checks.
- Errors: expected domain failures and unexpected internal failures are separated.
- Secrets: tokens, credentials, connection strings, and sensitive payloads are not logged or returned.
- Persistence: transactions, uniqueness, retries, and idempotency are considered where relevant.
- Concurrency: duplicate requests and overlapping work cannot silently corrupt state.
- Observability: logs contain useful identifiers without sensitive data.
- Health: liveness and readiness semantics match what deployment checks expect.
- Tests: public behavior and failure paths are covered when a test harness exists.
