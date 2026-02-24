# Hook Mechanisms - Deep Dive

Technical deep dive into Claude Code's hook system.

## Table of Contents

- [17 Hook Events](#17-hook-events)
- [3 Handler Types](#3-handler-types)
- [Hook Configuration](#hook-configuration)
- [Exit Code Behavior (CRITICAL)](#exit-code-behavior-critical)
- [Plugin Hook Behavior](#plugin-hook-behavior)
- [Session State Management](#session-state-management)
- [Performance Considerations](#performance-considerations)

---

## 17 Hook Events

| Event | When | Common Use |
|-------|------|-----------|
| `UserPromptSubmit` | Before Claude sees prompt | Inject context, skill suggestions |
| `PreToolUse` | Before tool executes | Guardrails, validation |
| `PostToolUse` | After tool succeeds | File tracking, build triggers |
| `PostToolUseFailure` | After tool fails | Error logging |
| `PermissionRequest` | Before permission prompt | Auto-approve, logging |
| `Notification` | On notification | Custom alerts |
| `Stop` | After Claude finishes | Quality checks, reminders |
| `SubagentStart` | Agent spawned | Agent monitoring |
| `SubagentStop` | Agent finished | Result processing |
| `PreCompact` | Before context compression | Save progress, update docs |
| `SessionStart` | Session begins | Environment setup |
| `SessionEnd` | Session ends | Cleanup, cache management |
| `TeammateIdle` | Team agent idle | Task assignment |
| `TaskCompleted` | Task marked done | Progress tracking |
| `ConfigChange` | Settings changed | Config validation |
| `WorktreeCreate` | Git worktree created | Environment prep |
| `WorktreeRemove` | Git worktree removed | Cleanup |

---

## 3 Handler Types

### command (Shell Script)

```json
{
  "type": "command",
  "command": "${CLAUDE_PLUGIN_ROOT}/scripts/my-script.sh",
  "timeout": 10
}
```

- Runs a shell command
- Receives JSON on stdin with event data
- stdout/stderr handling depends on event
- Best for: File I/O, external tools, fast operations

### prompt (Single-Turn LLM)

```json
{
  "type": "prompt",
  "prompt": "Review the files modified in this turn for error handling issues.",
  "timeout": 30
}
```

- Single LLM call with the prompt
- Has access to current conversation context
- No tool access
- Best for: Code review, analysis, documentation checks

### agent (Multi-Turn with Tools)

```json
{
  "type": "agent",
  "prompt": "Analyze the modified files and fix any type errors.",
  "tools": ["Read", "Edit", "Bash"],
  "timeout": 120
}
```

- Multi-turn LLM with tool access
- Can read files, make edits, run commands
- Best for: Complex multi-step tasks

---

## Hook Configuration

### In Plugin (hooks/hooks.json)

```json
{
  "hooks": {
    "PostToolUse": [{
      "matcher": "Edit|MultiEdit|Write",
      "hooks": [{
        "type": "command",
        "command": "${CLAUDE_PLUGIN_ROOT}/scripts/tracker.sh",
        "timeout": 10
      }]
    }]
  }
}
```

### In Project (.claude/settings.json)

```json
{
  "hooks": {
    "PreToolUse": [{
      "matcher": "Edit|Write",
      "hooks": [{
        "type": "command",
        "command": ".claude/hooks/my-guard.sh"
      }]
    }]
  }
}
```

### matcher Field

- Regex pattern matching tool names
- `"Edit|MultiEdit|Write"` = any of these tools
- Only applies to tool-related events (PreToolUse, PostToolUse, etc.)

---

## Exit Code Behavior (CRITICAL)

### For `command` handlers:

| Exit Code | PreToolUse | PostToolUse | Stop |
|-----------|-----------|-------------|------|
| 0 | Tool proceeds | No effect | No effect |
| 2 | **BLOCKS tool**, stderr sent to Claude | No effect | No effect |
| Other | Blocks tool (fail-safe) | No effect | No effect |

### For `prompt` / `agent` handlers:

These don't use exit codes. The LLM response is processed based on the event type.

### Why Exit Code 2 Matters (PreToolUse)

1. Only way to send message to Claude from a PreToolUse command hook
2. stderr content is fed back to Claude automatically
3. Claude sees the block message and understands what to do
4. Tool execution is prevented

---

## Plugin Hook Behavior

**Key difference from project/user hooks:**

| Hook Source | Behavior |
|------------|----------|
| User (`~/.claude/settings.json`) | Replaced by project hooks |
| Project (`.claude/settings.json`) | Replaces user hooks |
| **Plugin** (`hooks/hooks.json`) | **AUTO-MERGE** with all other hooks |

Plugin hooks always run alongside existing hooks. They never replace anything.

### Execution Order

1. Plugin hooks (all active plugins)
2. User/Project hooks (whichever takes precedence)

---

## Session State Management

### Purpose

Prevent repeated nagging in the same session for guardrail skills.

### How It Works

1. First edit of matched file: Hook blocks (exit 2), updates session state
2. Second edit (same session): Hook checks state, allows through
3. Different session: Blocks again (new session ID)

### State File

`.claude/hooks/state/skills-used-{session_id}.json`

```json
{
  "skills_used": ["database-verification"],
  "files_verified": []
}
```

---

## Performance Considerations

### Target Metrics

- `command` hooks: < 100ms
- `prompt` hooks: depends on LLM (typically 2-10s)
- `agent` hooks: depends on complexity (10-120s)

### Optimization

- Use `command` for fast operations (file I/O, simple checks)
- Use `prompt` for judgment calls (code review, analysis)
- Use `agent` only when multi-step tool use is needed
- Set appropriate `timeout` values
- Minimize file reads in command hooks

---

**Related Files:**
- [SKILL.md](SKILL.md) - Main skill guide
- [TROUBLESHOOTING.md](TROUBLESHOOTING.md) - Debug hook issues
- [SKILL_RULES_REFERENCE.md](SKILL_RULES_REFERENCE.md) - Configuration reference
