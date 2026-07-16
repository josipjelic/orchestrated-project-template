#!/usr/bin/env bash
# Install the orchestrated-project-template Claude Code setup into an EXISTING project.
# Non-destructive: adds missing files only, never overwrites anything you already have.
#
# Run from your project root:
#   curl -fsSL https://raw.githubusercontent.com/josipjelic/orchestrated-project-template/main/install.sh | bash
set -euo pipefail

REPO="https://github.com/josipjelic/orchestrated-project-template"
TMP=$(mktemp -d /tmp/opt-install-XXXXXX)
trap 'rm -rf "$TMP"' EXIT

echo "Fetching template from $REPO ..."
git clone --quiet --depth 1 "$REPO" "$TMP"

copied=()

# .claude/ — agents, skills, hooks, rules, settings, templates. Missing files only.
mkdir -p .claude
if command -v rsync >/dev/null 2>&1; then
  rsync -a --ignore-existing "$TMP/.claude/" .claude/
else
  cp -Rn "$TMP/.claude/." .claude/ 2>/dev/null || true
fi
copied+=(".claude/ (agents, skills, hooks, rules, settings.json, templates)")

# Root files — only if absent
for f in .mcp.json CLAUDE.md TODO.md START_HERE.md; do
  if [ ! -e "$f" ]; then
    cp "$TMP/$f" . && copied+=("$f")
  fi
done

# docs/ skeleton — PRD plus every folder's AGENTS.md rules file. Missing files only.
mkdir -p docs
[ -e docs/PRD.md ] || { cp "$TMP/docs/PRD.md" docs/ && copied+=("docs/PRD.md"); }
for f in "$TMP"/docs/AGENTS.md "$TMP"/docs/*/AGENTS.md; do
  rel="${f#"$TMP/"}"
  if [ ! -e "$rel" ]; then
    mkdir -p "$(dirname "$rel")" && cp "$f" "$rel" && copied+=("$rel")
  fi
done

# Task scaffolding and PR template — only if absent
mkdir -p .tasks .github
[ -e .tasks/TASK_TEMPLATE.md ] || { cp "$TMP/.tasks/TASK_TEMPLATE.md" .tasks/ && copied+=(".tasks/TASK_TEMPLATE.md"); }
[ -e .github/PULL_REQUEST_TEMPLATE.md ] || { cp "$TMP/.github/PULL_REQUEST_TEMPLATE.md" .github/ && copied+=(".github/PULL_REQUEST_TEMPLATE.md"); }

# Hooks must be executable to fire
chmod +x .claude/hooks/*.sh 2>/dev/null || true

# Ignore Claude Code runtime artifacts (idempotent)
if ! grep -qs "\.claude/agent-log\.txt" .gitignore 2>/dev/null; then
  printf '\n# Claude Code runtime artifacts\n.claude/agent-log.txt\n.claude/settings.local.json\n' >> .gitignore
  copied+=(".gitignore (appended Claude runtime ignores)")
fi

echo
echo "Installed:"
printf '  - %s\n' "${copied[@]}"
cat <<'EOF'

Existing files were left untouched. If you already had a CLAUDE.md or .mcp.json,
merge the template versions by hand (see .claude/templates/CLAUDE.md).

Next steps:
  1. Open the project in Claude Code
  2. Run /start — Claude auto-detects the existing codebase, reads the code, and
     fills CLAUDE.md, docs/ (architecture, API, database, frontend, devops),
     docs/PRD.md, and TODO.md to match reality — asking only what the code can't answer
  3. Pull future template updates any time with /sync-template
EOF
