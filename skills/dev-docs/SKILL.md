---
name: dev-docs
description: Create dev-docs for a complex task. Generates 3 structured files (plan, context, tasks) in dev/active/[task-name]/ directory for persistent task tracking that survives context resets. Use when starting a new feature, refactoring, migration, or any multi-step implementation.
argument-hint: "[task name] - describe what you need planned"
---

# Dev-Docs: Structured Task Documentation

Create a comprehensive development plan with persistent task tracking for: **$ARGUMENTS**

## What Gets Created

Three files in `dev/active/[task-name]/`:

| File | Purpose | Key Question |
|------|---------|-------------|
| `[task]-plan.md` | Strategic execution plan | "What are we building and how?" |
| `[task]-context.md` | Decisions, references, progress | "Why did we decide this? What changed?" |
| `[task]-tasks.md` | Actionable checklist | "What's done and what's left?" |

## Process

1. **Analyze the request** and determine scope
2. **Examine relevant files** in the codebase to understand current state
3. **Auto-detect tech stack** from project markers (package.json, etc.)
4. **Create the plan** with structured sections:
   - Executive Summary
   - Current State Analysis
   - Proposed Future State
   - Implementation Phases
   - Detailed Tasks (with acceptance criteria)
   - Risk Assessment
   - Success Metrics

5. **Generate three files** in `dev/active/[task-name]/`:

### plan.md Structure
- Executive Summary
- Current State Analysis
- Proposed Future State
- Implementation Phases (broken into sections)
- Detailed Tasks (numbered, prioritized, with effort estimates S/M/L/XL)
- Risk Assessment and Mitigation
- Success Metrics
- Dependencies

### context.md Structure
- Key Decisions (with rationale)
- Related Files and Components
- External Dependencies
- SESSION PROGRESS (auto-updated by PreCompact hook)
- Architecture Notes

### tasks.md Structure
- Checklist format with `- [ ]` / `- [x]`
- Grouped by phase
- Dependencies noted
- Each task has clear acceptance criteria

## Quality Standards

- Plans must be self-contained with all necessary context
- Use clear, actionable language
- Include specific technical details
- Consider both technical and business perspectives
- Include "Last Updated: YYYY-MM-DD" in each file

## Integration with Claude Code

- **PreCompact hook** automatically updates context.md and tasks.md before context compression
- Use `/dev-docs-update` to manually update progress
- Use native `TaskCreate` for real-time progress tracking alongside dev-docs
- Dev-docs persist across sessions; native tasks are session-scoped

## Tips

- Run this AFTER planning/discussion to capture the agreed approach
- Update dev-docs before ending long sessions
- One dev-docs set per major feature/task
- Archive completed tasks: move from `dev/active/` to `dev/archive/`
