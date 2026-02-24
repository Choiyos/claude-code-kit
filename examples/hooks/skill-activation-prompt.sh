#!/bin/bash
# Wrapper for skill-activation-prompt.ts
# Requires: npm install tsx (in the same directory as this script)
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
cd "$SCRIPT_DIR" && cat | npx tsx skill-activation-prompt.ts
