#!/bin/bash
# PreCompact hook: auto-update dev-docs before context compaction
# Outputs JSON with decision=block to inject update prompt into Claude

HOOK_INPUT=$(cat)

# Get working directory
CWD=$(echo "$HOOK_INPUT" | tr -d '\n\r' | grep -oE '"cwd"\s*:\s*"[^"]*"' | sed 's/.*"cwd"\s*:\s*"//;s/"$//')
if [ -z "$CWD" ]; then
  CWD="$(pwd)"
fi

# Check if dev/active/ exists
DEV_ACTIVE="${CWD}/dev/active"
if [ ! -d "$DEV_ACTIVE" ]; then
  exit 0
fi

# Find task directories
TASK_DIRS=$(find "$DEV_ACTIVE" -mindepth 1 -maxdepth 1 -type d 2>/dev/null)
if [ -z "$TASK_DIRS" ]; then
  exit 0
fi

# Build task list
TASK_LIST=""
for dir in $TASK_DIRS; do
  TASK_NAME=$(basename "$dir")
  if [ -n "$TASK_LIST" ]; then
    TASK_LIST="${TASK_LIST}, ${TASK_NAME}"
  else
    TASK_LIST="$TASK_NAME"
  fi
done

# Debug log
echo "$(date '+%H:%M:%S') [PreCompact] updating dev-docs: $TASK_LIST" >> "$HOME/.claude/cache/kit-debug.log"

# Output JSON to block compaction and inject update prompt
printf '{"decision":"block","reason":"Before context compaction, update dev-docs in dev/active/. Active tasks: %s\\n\\nFor each task directory:\\n1) Update context.md SESSION PROGRESS with what was accomplished\\n2) Update tasks.md checklist - mark completed items, add new discoveries\\n3) Update plan.md if scope changed\\n\\nFocus on preserving information that would be hard to reconstruct after compaction."}\n' "$TASK_LIST"

exit 0
