#!/usr/bin/env bash
# Link personal agent instructions into Claude Code and Antigravity.
# Usage: link.sh [--dry-run] <projects-folder> [claude-config-dir...]
# Config dirs default to $CLAUDE_CONFIG_DIR, else ~/.claude.
# Existing files that differ are reported as conflicts and never replaced.
set -euo pipefail

dry=0
if [ "${1:-}" = "--dry-run" ]; then dry=1; shift; fi
[ $# -ge 1 ] && [ -d "$1" ] || { echo "usage: link.sh [--dry-run] <projects-folder> [claude-config-dir...]" >&2; exit 2; }
projects=$(cd "$1" && pwd); shift
[ $# -gt 0 ] || set -- "${CLAUDE_CONFIG_DIR:-$HOME/.claude}"
[ "$projects" != "$HOME" ] || { echo "the projects folder must not be the home folder" >&2; exit 2; }
failed=0

report() { printf '%-9s %s\n' "$1" "$2"; }

need() {
  if [ -f "$1" ]; then report ok "$1"; else report missing "$1"; failed=1; fi
}

link() { # <target> <link path>
  if [ -L "$2" ] && [ "$2" -ef "$(dirname "$2")/$1" -o "$2" -ef "$1" ]; then
    report ok "$2"
  elif [ -e "$2" ] || [ -L "$2" ]; then
    report conflict "$2 (expected a link to $1)"; failed=1
  elif [ "$dry" = 1 ]; then
    report would-add "$2 -> $1"
  else
    ln -s "$1" "$2"; report added "$2 -> $1"
  fi
}

write() { # <path>, content on stdin
  local body; body=$(cat)
  if [ -f "$1" ] && [ ! -L "$1" ] && [ "$(cat "$1")" = "$body" ]; then
    report ok "$1"
  elif [ -e "$1" ] || [ -L "$1" ]; then
    report conflict "$1 (content differs)"; failed=1
  elif [ "$dry" = 1 ]; then
    report would-add "$1"
  else
    mkdir -p "$(dirname "$1")"; printf '%s\n' "$body" > "$1"; report added "$1"
  fi
}

import() { # <claude config dir>; appends one line, keeps the rest
  local file="$1/CLAUDE.md" line='@~/THINKING.md'
  if [ ! -d "$1" ]; then
    report skipped "Claude Code (no $1)"
  elif [ -f "$file" ] && grep -qxF -- "$line" "$file"; then
    report ok "$file"
  elif [ "$dry" = 1 ]; then
    report would-add "$file: $line"
  else
    if [ -s "$file" ] && [ -n "$(tail -c 1 "$file")" ]; then echo >> "$file"; fi
    printf '%s\n' "$line" >> "$file"; report added "$file: $line"
  fi
}

rule() { # <rule name> <source file>
  write "$plugin/rules/$1.md" <<EOF
---
trigger: always_on
---

@[$1]($2)
EOF
}

need "$HOME/AGENTS.md"
need "$projects/AGENTS.md"
need "$HOME/THINKING.md"
if [ "$failed" = 1 ] && [ "$dry" = 0 ]; then
  echo "write the missing files first; nothing was linked" >&2; exit 1
fi

link AGENTS.md "$HOME/CLAUDE.md"
link AGENTS.md "$projects/CLAUDE.md"
for dir in "$@"; do import "$dir"; done

if [ -d "$HOME/.gemini" ]; then
  link "$HOME/AGENTS.md" "$HOME/.gemini/AGENTS.md"
  plugin="$HOME/.gemini/config/plugins/agent-context"
  write "$plugin/plugin.json" <<'EOF'
{
  "name": "agent-context",
  "displayName": "Agent Context",
  "description": "Loads personal agent instructions that sit outside the repository root.",
  "version": "0.1.0"
}
EOF
  rule projects "$projects/AGENTS.md"
  rule thinking "$HOME/THINKING.md"
else
  report skipped "Antigravity (no ~/.gemini)"
fi

exit "$failed"
