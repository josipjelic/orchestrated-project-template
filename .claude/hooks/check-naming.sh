#!/usr/bin/env bash
# PostToolUse hook — checks the file that was just written or edited for
# high-confidence naming violations from .claude/rules/naming.md.
#
# Deliberately conservative: only patterns that are almost never intentional
# are reported, so the signal stays trustworthy. Judgement calls (vague names,
# missing units, one-word-per-concept) belong to code review, not to grep.
#
# Detected:
#   - I-prefixed interfaces and Impl-suffixed classes (TS/JS/Java/PHP)
#   - class names that are not UpperCamelCase (TS/JS/Python/PHP)
#   - grab-bag class suffixes: Manager / Helper / Util(s) / Data / Info
#   - Hungarian notation on variable declarations (strName, arrItems, bIsReady)
#   - snake_case variables in camelCase languages, camelCase defs in Python
#   - booleans named negatively (isNot*, isNo*, disable* flags)
#
# Non-blocking: always exits 0. Output on stdout is shown to Claude so it can
# self-correct before the turn ends.

set -uo pipefail

INPUT=$(cat)
FILE_PATH=$(echo "$INPUT" | jq -r '.tool_input.file_path // .tool_input.path // ""')

[[ -z "$FILE_PATH" ]] && exit 0
[[ ! -f "$FILE_PATH" ]] && exit 0

EXT="${FILE_PATH##*.}"

# Only source files — docs, config, and data files have their own conventions.
case "$EXT" in
  ts|tsx|js|jsx|mjs|cjs|py|php|java|kt) ;;
  *) exit 0 ;;
esac

# Vendored and generated code is not ours to rename.
case "$FILE_PATH" in
  */node_modules/*|*/vendor/*|*/dist/*|*/build/*|*/.next/*|*.d.ts|*generated*) exit 0 ;;
esac

FINDINGS=()

# report <pattern> <message>  — appends "line: message" for each match.
report() {
  local pattern="$1"
  local message="$2"
  local matches
  matches=$(grep -nE "$pattern" "$FILE_PATH" 2>/dev/null | grep -vE '^\s*[0-9]+:\s*(//|#|\*)' || true)
  [[ -z "$matches" ]] && return 0
  while IFS= read -r match; do
    [[ -z "$match" ]] && continue
    FINDINGS+=("  ${FILE_PATH}:${match%%:*} — ${message}")
  done <<< "$matches"
}

# ── Cross-language: class naming ──────────────────────────────────────────────
report '(^|[^A-Za-z])(class|interface)[[:space:]]+[a-z_]' \
  "class/interface name is not UpperCamelCase (see .claude/rules/naming.md)"

report '(^|[^A-Za-z])class[[:space:]]+[A-Za-z0-9_]*(Manager|Helper|Utils?|Data|Info)([[:space:]]|\(|:|<|\{|$)' \
  "grab-bag class suffix (Manager/Helper/Util/Data/Info) — name the responsibility instead"

# ── TypeScript / JavaScript / Java / PHP ──────────────────────────────────────
if [[ "$EXT" =~ ^(ts|tsx|js|jsx|mjs|cjs|java|php)$ ]]; then
  report '(^|[^A-Za-z])interface[[:space:]]+I[A-Z]' \
    "I-prefixed interface — drop the I and name the concept"

  report '(^|[^A-Za-z])class[[:space:]]+[A-Za-z0-9_]+Impl([[:space:]]|\(|:|<|\{|$)' \
    "Impl suffix — name the implementation for what makes it specific"

  report '(^|[^A-Za-z])(const|let|var)[[:space:]]+(str|arr|obj|num|int|bool|b|sz|lp)[A-Z]' \
    "Hungarian notation — the type system already states the type"

  report '(^|[^A-Za-z])(const|let|var)[[:space:]]+[a-z][a-zA-Z0-9]*_[a-z]' \
    "snake_case variable — use lowerCamelCase in this language"

  report '(^|[^A-Za-z])(const|let|var)[[:space:]]+(isNot|isNo|hasNo|cannot|shouldNot|disable)[A-Z]' \
    "negatively-named boolean — name the positive state and negate at the call site"
fi

# ── Python ────────────────────────────────────────────────────────────────────
if [[ "$EXT" == "py" ]]; then
  report '^[[:space:]]*def[[:space:]]+[a-z0-9_]*[A-Z]' \
    "camelCase function name — use snake_case in Python"
fi

# ── Output ────────────────────────────────────────────────────────────────────
if [[ ${#FINDINGS[@]} -gt 0 ]]; then
  echo "⚠️  Naming check — .claude/rules/naming.md:"
  printf '%s\n' "${FINDINGS[@]}"
  echo "  Rename before marking this task complete, or explain why the name is correct."
fi

exit 0
