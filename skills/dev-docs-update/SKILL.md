---
name: dev-docs-update
description: Update existing dev-docs with current session progress before context compaction or session end. Updates plan, context, and tasks files in dev/active/ directory. Use before ending a session, after completing milestones, or when context is getting long.
argument-hint: "(optional) specific context or tasks to focus on"
---

# Dev-Docs Update

Update development documentation to preserve session progress.

## When to Use

- Before ending a long session
- After completing a significant milestone
- When context window is getting large
- Before switching to a different task
- The PreCompact hook does this automatically, but you can trigger it manually

## Required Updates

### 1. Update Active Task Documentation

For each task in `dev/active/`:

**context.md:**
- Current implementation state
- Key decisions made this session
- Files modified and why
- Blockers or issues discovered
- Next immediate steps
- Update "Last Updated" timestamp

**tasks.md:**
- Mark completed tasks as `[x]`
- Add any new tasks discovered
- Update in-progress tasks with current status
- Reorder priorities if needed

**plan.md:**
- Update if scope has changed
- Note any deviations from original plan

### 2. Capture Session Context

Include information about:
- Complex problems solved
- Architectural decisions made
- Tricky bugs found and fixed
- Integration points discovered
- Testing approaches used

### 3. Document Unfinished Work

- What was being worked on when session ended
- Exact state of partially completed features
- Commands that need to be run on restart
- Temporary workarounds that need permanent fixes

### 4. Create Handoff Notes

If switching context:
- Exact file and line being edited
- The goal of current changes
- Any uncommitted changes
- Test commands to verify work

## Priority

Focus on capturing information that would be hard to rediscover or reconstruct from code alone.

## Additional Context

$ARGUMENTS
