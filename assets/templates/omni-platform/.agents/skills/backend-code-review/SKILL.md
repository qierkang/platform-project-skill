---
name: backend-code-review
description: Review API, persistence and server changes in the project's existing stack for correctness, security, contract stability, data integrity and verification gaps. Use for pending-change, diff, snippet or focused backend review requests, not implementation.
---

# Backend Code Review

Review only the requested files or current backend changes.

## Required Context

1. Read the root and server package instructions.
2. Inspect the diff and the callers, routes, schemas, and persistence owners around each change.
3. Load the backend API checklist when validation, errors, configuration, or contracts are affected.

## Review Priorities

1. Correctness, regressions, and error-path behavior.
2. Authentication, authorization, input validation, and secret exposure.
3. API and schema compatibility.
4. Transaction, idempotency, concurrency, and data-integrity risks.
5. Resource use, dependency readiness, and operational failure modes.
6. Missing behavior-level verification.

## Output

- Findings first, ordered by severity.
- Include file and tight line ranges.
- Explain the failure mode and a concrete fix direction.
- Do not report style preferences as defects.
- If no actionable findings exist, say so and list remaining verification risk.
