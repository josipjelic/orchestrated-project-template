<!--
DOCUMENT METADATA
Owner: @frontend-developer
Update trigger: New page/component patterns, state management changes, routing changes,
                styling convention changes, notable performance work
Update scope: Affected sections only
Read by: @react-native-developer (shared patterns), @qa-engineer (selectors, flows),
          @documentation-writer (readability pass only), new developers onboarding
-->

# Frontend Documentation

> **Framework**: [e.g., Next.js 14 App Router · React 18]
> **Styling**: [e.g., Tailwind CSS · CSS Modules]
> **State**: [e.g., React Query + Zustand]
> **Last updated**: [YYYY-MM-DD]

---

## Overview

[2–3 sentences: how the frontend is organised, what the rendering strategy is (SSR/SSG/SPA), and where a new developer should start reading.]

---

## Directory Layout

```
src/
  app/            # [Routes/pages — describe the routing convention]
  components/     # [Shared components — describe grouping rules]
  lib/            # [Client utilities, API client, hooks]
```

[Rules: where does a new component go? When does something graduate from a page-local component to `components/`?]

---

## Routing & Pages

| Route | Page | Auth required | Notes |
|-------|------|---------------|-------|
| `[/]` | [Landing] | No | [—] |
| `[/dashboard]` | [Dashboard] | Yes | [—] |

---

## State Management

- **Server state**: [e.g., React Query — all API data; query keys follow `[resource, id]` convention]
- **Client state**: [e.g., Zustand store per feature; no global god-store]
- **Forms**: [e.g., react-hook-form + zod schemas shared with the backend]

[When to use which — one paragraph.]

---

## API Integration

[How the frontend calls the backend: the API client location, error handling convention, auth token handling. Link to `API.md` for endpoint contracts — do not duplicate them here.]

---

## Component Conventions

- [Naming: PascalCase files, one component per file]
- [Props typing convention]
- [Every interactive element gets a `data-testid` — see `.claude/rules/tests.md`]
- Design tokens and visual specs live in `DESIGN_SYSTEM.md` — never hardcode colors/spacing

---

## Performance Notes

[Bundle-size budgets, lazy-loading strategy, image handling, memoization rules. Fill in as real issues are found — do not speculate.]

---

## Changelog

| Date | Change |
|------|--------|
| [YYYY-MM-DD] | Initial frontend documentation |
