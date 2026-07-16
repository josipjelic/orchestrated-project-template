<!--
FEATURE DOCUMENT TEMPLATE
Copy to docs/<domain>/<feature_name>.md (snake_case, e.g. docs/backend/inventory_management.md).
Owner: the domain folder's owner (see that folder's AGENTS.md).
After creating: list the new file in the folder's AGENTS.md file table.
Delete sections that don't apply to this feature — an empty section is noise.
-->

# [Feature Name]

> **Status**: [In development / Live / Deprecated]
> **PRD refs**: [FR-XXX, FR-YYY]
> **Last updated**: [YYYY-MM-DD]

## Overview

[2–3 sentences: what this feature does, who uses it, and why it exists.]

## How It Works

[Describe the main flow. Prefer a Mermaid diagram when a picture beats prose:]

```mermaid
sequenceDiagram
    participant U as User
    participant FE as Frontend
    participant API as API
    participant EXT as [Third-party]
    U->>FE: [action]
    FE->>API: [request]
    API->>EXT: [call]
    EXT-->>API: [response]
    API-->>FE: [result]
```

## API Endpoints

[Endpoints this feature exposes. Full request/response contracts live in `API.md` — summarize and link, don't fork the contract.]

| Endpoint | Purpose | Contract |
|----------|---------|----------|
| [`POST /inventory/items`] | [Create an item] | [see API.md → Inventory] |

## Third-Party Integrations

| Service | Used for | Failure behaviour |
|---------|----------|-------------------|
| [—] | [—] | [—] |

## Data

[Tables/entities this feature touches. Schema is authoritative in `docs/database/DATABASE.md` — link, don't duplicate.]

## Invariants & Gotchas

- [Non-obvious rule the code enforces, and what breaks if violated]

## Changelog

| Date | Change |
|------|--------|
| [YYYY-MM-DD] | Initial feature documentation |
