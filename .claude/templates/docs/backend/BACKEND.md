<!--
DOCUMENT METADATA
Owner: @backend-developer
Update trigger: New services/modules, business logic changes, background jobs,
                third-party integrations, auth flow changes
Update scope: Affected sections only
Read by: @frontend-developer (behaviour behind the endpoints), @database-expert (data access
          patterns), @qa-engineer (test seams), @documentation-writer (readability pass only)
-->

# Backend Documentation

> **Runtime**: [e.g., Node 20 · Next.js API routes / Express / FastAPI]
> **ORM**: [e.g., Prisma]
> **Auth**: [e.g., NextAuth with JWT sessions]
> **Last updated**: [YYYY-MM-DD]

---

## Overview

[2–3 sentences: how the backend is organised, the request lifecycle, and where a new developer should start reading. Endpoint contracts live in `API.md`; schema lives in `DATABASE.md` — this document covers structure and business logic.]

---

## Module Layout

```
src/
  app/api/        # [Route handlers — thin, delegate to lib/]
  lib/
    services/     # [Business logic — one module per domain]
    db/           # [Data access / ORM client]
    auth/         # [Session & permission helpers]
```

[Rules: route handlers stay thin; business logic lives in services; services never import route handlers.]

---

## Authentication & Authorization

- **Authentication**: [how sessions/tokens are issued and verified]
- **Authorization**: [role model, where permission checks happen — e.g., "every service function checks, never the route handler alone"]

---

## Business Logic Domains

| Domain | Module | Responsibility |
|--------|--------|----------------|
| [Users] | [`lib/services/users`] | [Registration, profile, roles] |
| [Billing] | [`lib/services/billing`] | [Plans, invoicing, webhooks] |

[One short paragraph per non-obvious domain: key invariants and gotchas.]

---

## Background Jobs & Scheduled Tasks

| Job | Trigger | What it does | Failure behaviour |
|-----|---------|--------------|-------------------|
| [send-digest] | [cron daily 06:00] | [—] | [retries 3x, then alerts] |

---

## Third-Party Integrations

| Service | Used for | Auth | Failure behaviour |
|---------|----------|------|-------------------|
| [Stripe] | [Payments] | [API key via env] | [webhook retries; idempotency keys] |

---

## Error Handling & Logging

[The error propagation convention, the logger used, what gets logged at which level, and what must never be logged (PII, secrets).]

---

## Changelog

| Date | Change |
|------|--------|
| [YYYY-MM-DD] | Initial backend documentation |
