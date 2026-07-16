<!--
DOCUMENT METADATA
Owner: @cicd-engineer (containerization sections co-owned by @docker-expert)
Update trigger: Pipeline changes, new environments, deployment process changes,
                infrastructure changes, new secrets/config, incident learnings
Update scope: Affected sections only
Read by: @backend-developer (env vars, deploy expectations), @docker-expert (images),
          @documentation-writer (readability pass only), anyone on call
-->

# DevOps Documentation

> **Hosting**: [e.g., Railway / Vercel / AWS]
> **CI/CD**: [e.g., GitHub Actions]
> **Containers**: [e.g., Docker — or "not containerized"]
> **Last updated**: [YYYY-MM-DD]

---

## Environments

| Environment | URL | Branch | Deploys | Database |
|-------------|-----|--------|---------|----------|
| Production | [https://app.example.com] | `main` | [auto on merge] | [prod instance] |
| Staging | [https://staging.example.com] | [`develop`] | [auto on merge] | [staging instance] |
| Local | http://localhost:[3000] | any | manual | [local / docker-compose] |

---

## CI/CD Pipeline

[Diagram or ordered list of the pipeline stages — e.g., lint → typecheck → unit tests → build → E2E → deploy. Name the workflow files in `.github/workflows/`.]

| Workflow | Trigger | What it does |
|----------|---------|--------------|
| [`ci.yml`] | [PR to main] | [lint, typecheck, tests] |
| [`deploy.yml`] | [merge to main] | [build + deploy to production] |

---

## Deployment

**How a change reaches production**: [ordered steps from merged PR to live — include approval gates if any.]

**Rollback**: [exact steps to roll back a bad deploy — this must always be current.]

---

## Configuration & Secrets

- Secrets live in [GitHub Environments / Railway variables / AWS SSM] — never in the repo
- Env var reference: see the table in `README.md` — this document covers *where* they are set per environment, not what they mean

| Environment | Where secrets are managed |
|-------------|--------------------------|
| Production | [—] |
| Staging | [—] |
| Local | `.env.local` (gitignored, template in `.env.example`) |

---

## Containers

[If not containerized, state that and delete the rest of this section.]

- **Images**: [base image, multi-stage build notes — Dockerfile location]
- **Local orchestration**: [`docker-compose.yml` — what services it starts]

---

## Monitoring & Alerts

| Concern | Tool | Where to look |
|---------|------|---------------|
| [Errors] | [Sentry] | [link] |
| [Uptime] | [Better Stack] | [link] |
| [Logs] | [hosting provider] | [link] |

---

## Runbook

[One entry per known operational task or failure mode — filled in as incidents happen.]

**[Task/incident name]**
1. [Step]
2. [Step]

---

## Changelog

| Date | Change |
|------|--------|
| [YYYY-MM-DD] | Initial DevOps documentation |
