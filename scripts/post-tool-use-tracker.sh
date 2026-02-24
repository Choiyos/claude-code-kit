#!/bin/bash
# Post-tool-use hook: tracks edited files and detects build commands
# Runs after Edit, MultiEdit, or Write tools complete successfully
# Cache location: ~/.claude/cache/{session_id}/
#
# Intentionally no set -e: this hook must never block Claude's workflow.
# Any failure should be silently ignored.

# Read hook data from stdin, normalize to single line for grep
INPUT=$(cat | tr -d '\n\r')

# Parse JSON without jq dependency
# Handles both compact {"key":"val"} and pretty {"key": "val"} formats
SESSION_ID=$(echo "$INPUT" | grep -oE '"session_id"\s*:\s*"[^"]*"' | head -1 | sed 's/.*:.*"\([^"]*\)"/\1/')
FILE_PATH=$(echo "$INPUT" | grep -oE '"file_path"\s*:\s*"[^"]*"' | head -1 | sed 's/.*:.*"\([^"]*\)"/\1/')
TOOL_NAME=$(echo "$INPUT" | grep -oE '"tool_name"\s*:\s*"[^"]*"' | head -1 | sed 's/.*:.*"\([^"]*\)"/\1/')

# Skip if missing required data
[ -z "$SESSION_ID" ] || [ -z "$FILE_PATH" ] && exit 0

# Skip markdown files (documentation edits don't need build tracking)
case "$FILE_PATH" in
  *.md|*.markdown|*.mdx) exit 0 ;;
esac

# Cache directory
CACHE_DIR="$HOME/.claude/cache/${SESSION_ID}"
mkdir -p "$CACHE_DIR"

# Load project detection library
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
source "$SCRIPT_DIR/lib/detect-project.sh"

# Log edited file
echo "$(date +%s):${TOOL_NAME:-edit}:$FILE_PATH" >> "$CACHE_DIR/edited-files.log"

# Detect project and cache build commands
PROJECT_INFO=$(detect_project "$FILE_PATH")
if [ -n "$PROJECT_INFO" ]; then
  PROJECT_ROOT="${PROJECT_INFO%%:*}"
  BUILD_CMD="${PROJECT_INFO#*:}"

  # Track affected project roots
  if ! grep -qxF "$PROJECT_ROOT" "$CACHE_DIR/affected-projects.txt" 2>/dev/null; then
    echo "$PROJECT_ROOT" >> "$CACHE_DIR/affected-projects.txt"
  fi

  # Store build command if detected
  if [ -n "$BUILD_CMD" ]; then
    ENTRY="$PROJECT_ROOT:$BUILD_CMD"
    if ! grep -qxF "$ENTRY" "$CACHE_DIR/commands.txt" 2>/dev/null; then
      echo "$ENTRY" >> "$CACHE_DIR/commands.txt"
    fi
  fi
fi

# Debug log
DEBUG_LOG="$HOME/.claude/cache/kit-debug.log"
echo "$(date '+%H:%M:%S') [PostToolUse] ${TOOL_NAME:-edit}: $FILE_PATH" >> "$DEBUG_LOG"

# Trim log to 1000 lines max
if [ -f "$CACHE_DIR/edited-files.log" ]; then
  LINES=$(wc -l < "$CACHE_DIR/edited-files.log" | tr -d ' ')
  if [ "$LINES" -gt 1000 ]; then
    tail -500 "$CACHE_DIR/edited-files.log" > "$CACHE_DIR/edited-files.log.tmp"
    mv "$CACHE_DIR/edited-files.log.tmp" "$CACHE_DIR/edited-files.log"
  fi
fi

exit 0
