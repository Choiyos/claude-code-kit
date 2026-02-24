#!/bin/bash
# Stop hook: auto-review modified code files for common issues
# Uses post-tool-use-tracker's edited-files.log for accurate file list
# Only reviews files modified since the last review (timestamp filtering)
# Outputs JSON with decision=block to inject review prompt into Claude

HOOK_INPUT=$(cat)

# Prevent infinite loop: if this stop was triggered by our hook, let it pass
STOP_HOOK_ACTIVE=$(echo "$HOOK_INPUT" | tr -d '\n\r' | grep -oE '"stop_hook_active"\s*:\s*(true|false)' | grep -oE '(true|false)')
if [ "$STOP_HOOK_ACTIVE" = "true" ]; then
  exit 0
fi

# Get session_id from hook input
SESSION_ID=$(echo "$HOOK_INPUT" | tr -d '\n\r' | grep -oE '"session_id"\s*:\s*"[^"]*"' | sed 's/.*"session_id"\s*:\s*"//;s/"$//')
if [ -z "$SESSION_ID" ]; then
  exit 0
fi

# Read edited files from post-tool-use-tracker's cache
# Format: unix_timestamp:tool_name:file_path
CACHE_DIR="$HOME/.claude/cache/${SESSION_ID}"
EDITED_LOG="${CACHE_DIR}/edited-files.log"
if [ ! -f "$EDITED_LOG" ]; then
  exit 0
fi

# Timestamp filtering: only review files modified since last review
LAST_REVIEWED_FILE="${CACHE_DIR}/last-reviewed.ts"
LAST_REVIEWED=0
if [ -f "$LAST_REVIEWED_FILE" ]; then
  LAST_REVIEWED=$(cat "$LAST_REVIEWED_FILE" | tr -d ' \n\r')
fi

# Filter entries newer than last review timestamp
# edited-files.log format: unix_timestamp:tool_name:file_path
MODIFIED_FILES=$(while IFS= read -r line; do
  ENTRY_TS=$(echo "$line" | cut -d: -f1)
  if [ "$ENTRY_TS" -gt "$LAST_REVIEWED" ] 2>/dev/null; then
    echo "$line" | cut -d: -f3-
  fi
done < "$EDITED_LOG" | sort -u | tail -10)

if [ -z "$MODIFIED_FILES" ]; then
  exit 0
fi

# Record current timestamp as last reviewed (before outputting review prompt)
date +%s > "$LAST_REVIEWED_FILE"

# Count files for review
FILE_COUNT=$(echo "$MODIFIED_FILES" | wc -l | tr -d ' ')

# Build compact file list
if [ "$FILE_COUNT" -le 5 ]; then
  FILE_LIST=$(echo "$MODIFIED_FILES" | tr '\n' ', ' | sed 's/,$//')
else
  FIRST_FIVE=$(echo "$MODIFIED_FILES" | head -5 | tr '\n' ', ' | sed 's/,$//')
  REMAINING=$((FILE_COUNT - 5))
  FILE_LIST="${FIRST_FIVE} (and ${REMAINING} more)"
fi

# Debug log
echo "$(date '+%H:%M:%S') [Stop] reviewing ${FILE_COUNT} new files (since ts:${LAST_REVIEWED}): $FILE_LIST" >> "$HOME/.claude/cache/kit-debug.log"

# Output JSON to block stop and inject review prompt
printf '{"decision":"block","reason":"IMPORTANT: You MUST use the Read tool to read each file before reviewing. Do NOT skip reading.\\n\\nRead and review %d code files modified since last review: %s\\n\\nAfter reading each file, check for:\\n1) async functions without try-catch or error handling\\n2) API/DB operations without error responses\\n3) SQL injection or security vulnerabilities\\n4) Missing null checks\\n5) Unhandled promises (forEach + async)\\n6) Sensitive data exposure in logs\\n\\nIf everything looks good, say nothing extra. If issues found, briefly list them with file paths."}\n' "$FILE_COUNT" "$FILE_LIST"

exit 0
