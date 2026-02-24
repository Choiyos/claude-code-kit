---
description: Guide for using dev-docs workflow to maintain context across sessions
---

# Dev-Docs Usage Guide

## When to Create Dev-Docs

Use `/dev-docs [task-name]` when starting:
- Multi-step feature implementations
- Complex refactoring tasks
- Database migrations
- Architecture changes
- Any task that might span multiple sessions

## File Structure

```
dev/active/[task-name]/
├── [task]-plan.md      # What to build and how
├── [task]-context.md   # Why decisions were made, SESSION PROGRESS
└── [task]-tasks.md     # Checklist of what's done/remaining
```

## Workflow

1. Create: `/dev-docs implement-auth-system`
2. Work incrementally (1-2 tasks at a time)
3. Update: `/dev-docs-update` before ending session
4. Resume: Read dev-docs at start of next session
5. Archive: Move completed tasks from `dev/active/` to `dev/archive/`

## Auto-Save

The PreCompact hook automatically updates context.md and tasks.md before context compression. You don't need to manually save unless ending a session early.

## With Native Tasks

Dev-docs and Claude's native Task system (TaskCreate/TaskList) complement each other:
- **Dev-docs**: Persistent across sessions, detailed context
- **Native Tasks**: Real-time progress tracking within a session
