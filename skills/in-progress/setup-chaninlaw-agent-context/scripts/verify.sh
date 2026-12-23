#!/usr/bin/env bash
# Check that each installed agent loads all three files on its own.
# Usage: verify.sh <projects-folder> [claude-config-dir...]
# Without config dirs, Claude runs with the current one.
# Runs one short, tool-free prompt per agent in a temporary repository.
set -euo pipefail

[ $# -ge 1 ] && [ -d "$1" ] || { echo "usage: verify.sh <projects-folder> [claude-config-dir...]" >&2; exit 2; }
projects=$(cd "$1" && pwd); shift
repo=$(mktemp -d "$projects/.agent-context-check.XXXXXX")
out=$(mktemp -d)
trap 'rm -rf "$repo" "$out"' EXIT
git init -q "$repo"
cd "$repo"

prompt='Do not use any tools. Copy verbatim every level-1 markdown heading (a line starting with a single "# ") found in the instruction and rule files already in your context, one per line. Do not translate them. If a file is only referenced by path, do not guess its heading.'

run() { perl -e 'alarm 90; exec @ARGV or die "$!\n"' "$@" < /dev/null; }

agents=""
if command -v claude > /dev/null; then
  ask_claude() { run claude -p "$prompt" --tools "" --no-session-persistence; }
  if [ $# -eq 0 ]; then
    agents="$agents claude"
    ask_claude > "$out/claude" 2>&1 &
  fi
  for dir in "$@"; do
    name="claude:$(basename "$dir")"; agents="$agents $name"
    # The default dir must run without the variable: setting it changes where sign-in is read.
    if [ "$dir" -ef "$HOME/.claude" ]; then
      (unset CLAUDE_CONFIG_DIR; ask_claude) > "$out/$name" 2>&1 &
    else
      (export CLAUDE_CONFIG_DIR="$dir"; ask_claude) > "$out/$name" 2>&1 &
    fi
  done
fi
if command -v agy > /dev/null; then
  agents="$agents agy"
  run agy --no-server --mode plan -p "$prompt" > "$out/agy" 2>&1 &
fi
[ -n "$agents" ] || { echo "no supported agent found (claude, agy)" >&2; exit 2; }
wait

failed=0
for agent in $agents; do
  missed=0
  for file in "$HOME/AGENTS.md" "$projects/AGENTS.md" "$HOME/THINKING.md"; do
    title=$(sed -n 's/^# //p' "$file" | head -n 1)
    if [ -n "$title" ] && grep -qF -- "$title" "$out/$agent"; then
      printf '%-20s %-8s %s\n' "$agent" ok "$file"
    else
      printf '%-20s %-8s %s\n' "$agent" MISSING "$file"; missed=1; failed=1
    fi
  done
  if [ "$missed" = 1 ]; then echo "--- $agent said:"; cat "$out/$agent"; fi
done
exit "$failed"
