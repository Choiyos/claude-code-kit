#!/bin/bash
# EXAMPLE: TypeScript compilation check hook (Stop event)
# Runs tsc --noEmit after Claude finishes to catch type errors early.
#
# Usage: Register as Stop hook in .claude/settings.json
# Requires: TypeScript project with tsconfig.json

set -euo pipefail

# Read hook data
INPUT=$(cat)
SESSION_ID=$(echo "$INPUT" | grep -o '"session_id":"[^"]*"' | head -1 | cut -d'"' -f4)

# Check if any TypeScript files were modified
CACHE_DIR="$HOME/.claude/cache/${SESSION_ID:-default}"
if [ ! -f "$CACHE_DIR/edited-files.log" ]; then
  exit 0
fi

# Check for .ts/.tsx files in edit log
if ! grep -q '\.\(ts\|tsx\)$' "$CACHE_DIR/edited-files.log" 2>/dev/null; then
  exit 0
fi

# Get build commands from cache
if [ -f "$CACHE_DIR/commands.txt" ]; then
  while IFS=: read -r project_root cmd; do
    if [ -n "$cmd" ] && [ -d "$project_root" ]; then
      echo "Running: cd $project_root && $cmd"
      cd "$project_root" && eval "$cmd" 2>"$CACHE_DIR/last-errors.txt" || {
        echo "Build errors found. See $CACHE_DIR/last-errors.txt"
      }
    fi
  done < "$CACHE_DIR/commands.txt"
fi

exit 0
