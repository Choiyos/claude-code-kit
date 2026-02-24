#!/bin/bash
# Session end hook: clean up old cache directories
# Removes session caches older than 7 days

CACHE_DIR="$HOME/.claude/cache"
[ -d "$CACHE_DIR" ] || exit 0

# Delete session directories older than 7 days
DELETED=$(find "$CACHE_DIR" -mindepth 1 -maxdepth 1 -type d -mtime +7 2>/dev/null | wc -l | tr -d ' ')
find "$CACHE_DIR" -mindepth 1 -maxdepth 1 -type d -mtime +7 -exec rm -rf {} + 2>/dev/null

# Debug log
echo "$(date '+%H:%M:%S') [SessionEnd] cleaned $DELETED old cache dirs" >> "$CACHE_DIR/kit-debug.log"

exit 0
