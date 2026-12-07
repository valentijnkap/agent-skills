#!/usr/bin/env bash
# Read-only inventory of AI context sources in a repository.
#
# Usage: context-inventory.sh [repo-root] [--user]
#   repo-root  Directory to inspect (default: current directory).
#   --user     Also list user-level instruction files and MCP configs in $HOME.
#              Only pass this after the user has given permission.
#
# Prints a tab-separated table:
#   scope  kind  load  bytes  est_tokens  path
# est_tokens is an ESTIMATE (bytes / 4), never a measurement.
# MCP rows list server names only; values, env blocks and headers are never printed.
# The script never writes, installs or changes anything.

set -euo pipefail

ROOT="."
USER_SCOPE=0
for arg in "$@"; do
  case "$arg" in
    --user) USER_SCOPE=1 ;;
    -h|--help) sed -n '2,13p' "$0"; exit 0 ;;
    *) ROOT="$arg" ;;
  esac
done
cd "$ROOT"

PRUNE=(-name .git -o -name node_modules -o -name vendor -o -name dist -o -name build \
  -o -name .next -o -name .nuxt -o -name .output -o -name coverage -o -name .venv -o -name target)

repo_find() {
  find . \( "${PRUNE[@]}" \) -prune -o "$@" -print 2>/dev/null | sed 's|^\./||' | sort
}

size_of() { wc -c <"$1" | tr -d ' '; }

row() {
  # scope kind load path [bytes]
  local bytes="${5:-$(size_of "$4")}"
  printf '%s\t%s\t%s\t%s\t%s\t%s\n' "$1" "$2" "$3" "$bytes" "$((bytes / 4))" "$4"
}

frontmatter_value() {
  # Print the value of a YAML frontmatter key (single line or folded block).
  awk -v key="$2" '
    NR == 1 && $0 != "---" { exit }
    NR > 1 && $0 == "---" { exit }
    NR > 1 {
      if (grab && $0 ~ /^[[:space:]]+/) { sub(/^[[:space:]]+/, ""); printf " %s", $0; next }
      grab = 0
      if (index($0, key ":") == 1) {
        v = substr($0, length(key) + 2); sub(/^[[:space:]]+/, "", v)
        if (v ~ /^[>|]-?$/) { grab = 1 } else { printf "%s", v }
      }
    }' "$1"
}

cursor_rule_load() {
  local always globs desc
  always=$(frontmatter_value "$1" alwaysApply)
  globs=$(frontmatter_value "$1" globs)
  desc=$(frontmatter_value "$1" description)
  if [ "$always" = "true" ]; then echo "always"
  elif [ -n "$globs" ]; then echo "on-glob-match"
  elif [ -n "$desc" ]; then echo "agent-requested"
  else echo "manual"; fi
}

mcp_servers() {
  # Print server names only.
  case "$1" in
    *.toml) sed -n 's/^\[mcp_servers\.\([^].]*\)\].*/\1/p' "$1" | sort -u | paste -sd, - ;;
    *) if command -v jq >/dev/null; then
         jq -r '(.mcpServers // .servers // .mcp // {}) | keys | join(",")' "$1" 2>/dev/null || echo "unparsed"
       else echo "jq-missing"; fi ;;
  esac
}

printf 'scope\tkind\tload\tbytes\test_tokens\tpath\n'

# Instruction files that agents load automatically when present.
repo_find -type f \( -name AGENTS.md -o -name AGENTS.override.md -o -name CLAUDE.md \
  -o -name CLAUDE.local.md -o -name GEMINI.md -o -name .cursorrules -o -name .windsurfrules \) |
  while read -r f; do row repo instructions always "$f"; done

for f in .github/copilot-instructions.md; do
  [ -f "$f" ] && row repo instructions always "$f"
done
repo_find -type f -path '*.github/instructions/*.instructions.md' |
  while read -r f; do row repo instructions on-glob-match "$f"; done

# Cursor rules.
repo_find -type f -path '*.cursor/rules/*' \( -name '*.mdc' -o -name '*.md' \) |
  while read -r f; do row repo cursor-rule "$(cursor_rule_load "$f")" "$f"; done

# Skills: only name + description are preloaded; the body loads on use.
repo_find -type f -name SKILL.md | while read -r f; do
  desc=$(frontmatter_value "$f" description)
  row repo skill-description preloaded "$f" "${#desc}"
  row repo skill-body on-use "$f"
done

# Commands and subagent definitions.
repo_find -type f \( -path '*.claude/commands/*' -o -path '*.claude/agents/*' \
  -o -path '*.cursor/commands/*' -o -path '*.codex/prompts/*' \) -name '*.md' |
  while read -r f; do row repo command-or-agent on-use "$f"; done

# MCP configuration: server names only.
for f in .mcp.json .cursor/mcp.json .vscode/mcp.json .codex/config.toml .gemini/settings.json; do
  [ -f "$f" ] && printf 'repo\tmcp-config\tservers=%s\t-\t-\t%s\n' "$(mcp_servers "$f")" "$f"
done

if [ "$USER_SCOPE" -eq 1 ]; then
  for f in "$HOME/.claude/CLAUDE.md" "$HOME/.codex/AGENTS.md" "$HOME/.gemini/GEMINI.md"; do
    [ -f "$f" ] && row user instructions always "$f"
  done
  if [ -d "$HOME/.cursor/rules" ]; then
    find "$HOME/.cursor/rules" -type f \( -name '*.mdc' -o -name '*.md' \) | sort |
      while read -r f; do row user cursor-rule "$(cursor_rule_load "$f")" "$f"; done
  fi
  for d in "$HOME/.claude/skills" "$HOME/.cursor/skills" "$HOME/.agents/skills" "$HOME/.codex/skills"; do
    [ -d "$d" ] || continue
    find "$d" -name SKILL.md | sort | while read -r f; do
      desc=$(frontmatter_value "$f" description)
      row user skill-description preloaded "$f" "${#desc}"
    done
  done
  for f in "$HOME/.claude.json" "$HOME/.cursor/mcp.json" "$HOME/.codex/config.toml"; do
    [ -f "$f" ] && printf 'user\tmcp-config\tservers=%s\t-\t-\t%s\n' "$(mcp_servers "$f")" "$f"
  done
fi
