# [Project Name] — Claude Instructions

> Stack: [e.g., Next.js 14 · TypeScript · PostgreSQL · Prisma · Railway]
> Last updated: [YYYY-MM-DD]

## Project Context

[2–3 sentences: what this product does, who it serves, and the core problem it solves.]

**Tech stack summary**: [Frontend] · [Backend] · [Database] · [Hosting]

---

## Agents Available

Route work that falls within a specialist's domain to that agent — implementation, schema design, docs, and pipeline configuration belong to the specialists below. Handle directly: routing decisions, project-level questions, quick single-file reads or answers, and tasks outside every specialist domain. Don't spawn an agent for something a direct read or one-line answer covers; do delegate anything that produces code, schemas, designs, tests, docs, or copy.

| Agent | Role | Invoke when... |
|-------|------|----------------|
| `project-manager` | Backlog & coordination | "What's next?", sprint planning, breaking down features, reprioritizing |
| `systems-architect` | Architecture & ADRs | New feature design, tech decisions, system integration |
| `frontend-developer` | UI implementation | Components, pages, client-side state, styling |
| `react-native-developer` | Mobile UI implementation | React Native screens, navigation, native modules, platform styling, mobile performance |
| `backend-developer` | API & business logic | Endpoints, auth, background jobs, integrations |
| `ui-ux-designer` | UX & design system | User flows, wireframes, component specs, accessibility |
| `database-expert` | Schema & queries | Migrations, schema design, query optimization |
| `qa-engineer` | Testing (Playwright) | E2E tests, test strategy, coverage gaps |
| `documentation-writer` | Living docs (users, developers, stakeholders) | Post-feature doc sweeps, user guide, stakeholder brief, changelog, developer-doc freshness |
| `cicd-engineer` | CI/CD & GitHub Actions | Pipelines, deployments, branch protection, release automation |
| `docker-expert` | Containerization | Dockerfiles, docker-compose, image optimization, container networking |
| `copywriter-seo` | Copy, SEO & GEO | Landing page copy, marketing content, meta tags, keyword strategy, structured data specs, brand voice, AI answer-engine visibility (GEO, llms.txt) |

---

## Critical Rules

These apply to all agents at all times. No exceptions without explicit human instruction.

1. **docs/PRD.md requires explicit human approval to modify.** Do not edit it unless the human has clearly instructed you to do so in the current conversation. Read it to understand requirements.
2. **TODO.md is the living backlog.** Agents may add items, mark items complete, and move items to "Completed". Preserve section order and existing item priority — do not reorder items within a section unless explicitly asked to reprioritize.
3. **All commits use Conventional Commits format** (see Git Conventions below).
4. **All project documentation lives in `docs/`** (root-level exceptions: `README.md`, `CHANGELOG.md`, `TODO.md`). One folder per domain; each folder's `AGENTS.md` declares its files, owner, and rules — read it before writing there, and never create documentation files outside the structure it defines. Bigger features get their own `<feature_name>.md` inside the owning domain folder (e.g. `docs/backend/inventory_management.md`), started from `.claude/templates/docs/FEATURE_TEMPLATE.md`. Update the relevant `docs/` file after every significant change before marking a task complete.
5. **Run tests before marking any implementation task complete.**
6. **Never hardcode secrets, credentials, or environment-specific values** in source code.
7. **Consult `docs/architecture/DECISIONS.md`** before proposing changes that may conflict with prior architectural decisions.
8. **Delegate to the right specialist.** When a task touches frontend, mobile (React Native), backend, database, UX/design, QA, documentation, CI/CD, Docker, or copy/SEO, invoke the appropriate agent rather than implementing it yourself (see the delegation guidance above for what to handle directly).
9. **Commit your own changes; never push.** After completing your work, create a local commit (Conventional Commits format). Do not `git push`. The orchestrator is responsible for pushing the branch and opening the PR.

---

## Workflow Skills

Multi-step workflows live in `.claude/skills/` and are invoked as slash commands (Claude can also invoke them autonomously when a task matches):

| Skill | What it does |
|---------|--------------|
| `/orchestrate <task>` | Full multi-agent task execution — decompose, plan, branch, execute in waves |
| `/review [branch or file]` | Multi-agent code review: architectural drift + test coverage + implementation quality |
| `/release [version]` | Pre-release quality pass — QA, docs, CI/CD check, gated release checklist |
| `/checkpoint [description]` | Verify docs, run lint/tests, commit WIP before pausing |
| `/status` | Render a live project health card (tasks, commits, open PRs, blockers) |
| `/start` | Run project onboarding from `START_HERE.md` |
| `/sync-template` | Pull latest agent definitions and templates from upstream |

---

## MCP Servers

Project MCP servers are declared in `.mcp.json` (committed to the repo — shared by the whole team). No extra credentials required — both servers are unauthenticated.

| Server | Purpose | Agents that use it |
|--------|---------|-------------------|
| `sequential-thinking` | Structured multi-step reasoning scratchpad | `systems-architect`, `project-manager` |
| `context7` | Live, version-accurate library documentation | `frontend-developer`, `react-native-developer`, `backend-developer`, `database-expert`, `docker-expert` |

**GitHub integration** — use the `gh` CLI (already authenticated via `gh auth login`). All agents with `Bash` access can run `gh` commands directly. No token configuration needed.

---

## Hooks

Hooks in `.claude/settings.json` fire automatically and enforce conventions that are otherwise advisory:

| Hook | Trigger | What it does |
|------|---------|--------------|
| `guard-destructive.sh` | Before any Bash call | Blocks `rm -rf`, `git push --force`, `DROP TABLE`, `npm publish`, and direct pushes to `main` |
| `format-on-write.sh` | After any Write or Edit | Runs prettier/eslint (JS/TS), ruff/black (Python), gofmt (Go), rustfmt (Rust), or pint/php-cs-fixer (PHP) on the changed file — no-ops if tooling not installed |
| `check-naming.sh` | After any Write or Edit | Flags high-confidence naming violations from `.claude/rules/naming.md` (non-blocking warning) |
| `validate-completion.sh` | When Claude finishes a turn | Warns if implementation files changed but `docs/` was not updated, or if `TODO.md` was not updated |
| `log-agent.sh` | When a subagent starts | Appends a timestamped line to `.claude/agent-log.txt` for an audit trail |

Hooks are non-interactive — they run silently unless they block an action or print a warning.

---

## File-Scoped Rules

Rules in `.claude/rules/` inject context automatically based on the file being edited:

| Rule file | Applied to | Key standards |
|-----------|-----------|---------------|
| `typescript.md` | `*.ts`, `*.tsx` | No `any`, no `!` assertions, no `console.log`, explicit return types |
| `migrations.md` | `*.sql`, `migrations/**` | Reversible migrations, naming convention, no destructive ops without guards |
| `tests.md` | `*.spec.ts`, `*.test.ts`, `tests/**` | Page Object Model, `data-testid` selectors, no `test.only`, 80% coverage |
| `naming.md` | all source files (`*.ts`, `*.py`, `*.go`, `*.php`, …) | Intention-revealing names, casing per language, no Hungarian notation, no grab-bag class suffixes |

---

## Project Structure

```
src/                    # Application source code
  app/                  # [e.g., Next.js App Router pages]
  components/           # Shared UI components
  lib/                  # Utilities, helpers, shared logic
tests/
  e2e/                  # Playwright E2E tests (*.spec.ts)
docs/                   # ALL project documentation lives here — one folder per domain, each with an AGENTS.md rules file
  AGENTS.md             # Docs structure rules and folder map — read before adding any doc
  PRD.md                # Product requirements — read-only without human approval
  architecture/         # ARCHITECTURE.md, DECISIONS.md (@systems-architect)
  frontend/             # FRONTEND.md (@frontend-developer)
  backend/              # BACKEND.md, API.md (@backend-developer)
  database/             # DATABASE.md (@database-expert)
  design/               # DESIGN_SYSTEM.md (@ui-ux-designer)
  devops/               # DEVOPS.md (@cicd-engineer; containers @docker-expert)
  user/                 # USER_GUIDE.md (@documentation-writer)
  stakeholders/         # STAKEHOLDER_BRIEF.md (@documentation-writer)
  content/              # CONTENT_STRATEGY.md (@copywriter-seo)
.claude/
  agents/               # Specialist agent definitions
  skills/               # Workflow skills (/orchestrate, /review, /release, /checkpoint, /status, /start, /sync-template)
  hooks/                # Lifecycle hook scripts (guard-destructive, format-on-write, check-naming, validate-completion, log-agent)
  rules/                # File-scoped rules (typescript, migrations, tests, naming)
  settings.json         # Hook configuration
  templates/            # Blank doc templates (synced from upstream — do not edit)
.mcp.json               # Project MCP server configuration (shared with team)
.tasks/                 # Detailed task files — one per TODO item (owned by @project-manager)
```

---

## Git Conventions

### Commit Format
```
<type>(<scope>): <short description>

[optional body]
[optional footer: Closes #issue]
```

**Types**: `feat` · `fix` · `docs` · `style` · `refactor` · `test` · `chore` · `perf` · `ci`

Examples:
```
feat(auth): add OAuth2 login with Google
fix(api): handle null response from payment provider
docs(user-guide): update onboarding section after flow change
```

### Branch Naming
```
feature/<ticket-id>-short-description
fix/<ticket-id>-short-description
chore/<description>
docs/<description>
refactor/<description>
```

### PR Requirements

> **Workflow note:** Specialist agents commit locally; the orchestrator pushes and opens the PR.

- PR title follows Conventional Commits format
- Fill out `.github/PULL_REQUEST_TEMPLATE.md` completely — do not delete sections
- Link to the related issue/ticket (`Closes #XXX`)
- At least one reviewer required before merge
- All CI checks must pass

---

## Code Style

> Fill in when project tooling is set up.

- **Language**: TypeScript (strict mode)
- **Formatter**: [Prettier — config in `.prettierrc`]
- **Linter**: [ESLint — config in `.eslintrc`]
- **Import style**: [absolute imports from `src/`]
- **No `console.log`** in production code — use the project logger utility
- **No commented-out code** committed — delete it or track it in TODO.md
- **Naming** — variables and classes follow `.claude/rules/naming.md`: intention-revealing names, `UpperCamelCase` types, `lowerCamelCase` values (language table in the rule), no Hungarian notation, no `Manager`/`Helper`/`Util` class names

---

## Testing Conventions

> Fill in when test infrastructure is set up.

- **Unit tests**: [Vitest — colocated as `*.test.ts` next to source files]
- **E2E tests**: [Playwright — in `tests/e2e/*.spec.ts`]
- **Run unit**: `[npm test]`
- **Run E2E**: `[npm run test:e2e]`
- **Coverage target**: 80% for new features
- E2E tests use Page Object Model pattern and `data-testid` selectors

---

## Environment & Commands

> Fill in when project is initialized.

- **Node**: [x.x.x] (see `.nvmrc`)
- **Package manager**: [npm / pnpm / yarn]
- `[npm run dev]` — start dev server
- `[npm run build]` — production build
- `[npm test]` — unit tests
- `[npm run test:e2e]` — E2E tests
- `[npm run lint]` — lint check
- `[npm run typecheck]` — TypeScript check

---

## Key Documentation

The `docs/` tree is created during onboarding (`/start`) from `.claude/templates/`. Once it exists, consult these files as needed — read the one relevant to the task rather than all of them:

- `docs/AGENTS.md` — docs structure rules and folder map (each `docs/` subfolder has its own `AGENTS.md` too)
- `docs/PRD.md` — product requirements (read-only without human approval)
- `docs/architecture/ARCHITECTURE.md` — system design and component overview
- `docs/design/DESIGN_SYSTEM.md` — design tokens, UX specs (owned by @ui-ux-designer)
- `docs/architecture/DECISIONS.md` — Architecture Decision Records
- `docs/backend/API.md` — API reference
- `docs/database/DATABASE.md` — schema and migrations
- `docs/frontend/FRONTEND.md` — frontend architecture and conventions (owned by @frontend-developer)
- `docs/backend/BACKEND.md` — backend services, jobs, integrations (owned by @backend-developer)
- `docs/devops/DEVOPS.md` — environments, pipeline, deployment runbook (owned by @cicd-engineer)
- `docs/user/USER_GUIDE.md` — user-facing documentation
- `docs/stakeholders/STAKEHOLDER_BRIEF.md` — plain-language status for stakeholders (owned by @documentation-writer)
