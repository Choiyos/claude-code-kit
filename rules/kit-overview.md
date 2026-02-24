---
description: Overview of Claude Code Kit components available in this environment
---

# Claude Code Kit

This environment has the Claude Code Kit plugin installed with the following components:

## Agents (8)

| Agent | Model | Best For |
|-------|-------|----------|
| `plan-reviewer` | sonnet | Reviewing development plans before implementation |
| `web-research-specialist` | sonnet | Internet research, debugging, finding solutions |
| `documentation-architect` | sonnet | Creating/updating project documentation |
| `refactor-planner` | sonnet | Analyzing code and creating refactoring plans |
| `code-architecture-reviewer` | opus | Code review for best practices and consistency |
| `code-refactor-master` | opus | Executing refactoring with dependency tracking |
| `auto-error-resolver` | opus | Fixing build/compilation errors automatically |
| `frontend-error-fixer` | opus | Diagnosing and fixing frontend errors |

All agents have persistent memory (`memory: user`) - they learn from previous interactions.

## Skills / Commands

| Skill | Usage |
|-------|-------|
| `/dev-docs [task]` | Create structured task documentation (plan + context + tasks) |
| `/dev-docs-update` | Update dev-docs with current progress |
| `/health-check` | Verify kit installation status |
| `skill-developer` | Guide for creating new skills (auto-activates) |

## Active Hooks

- **PostToolUse**: Tracks file modifications and detects build commands
- **Stop**: Reviews modified files for error handling issues
- **PreCompact**: Auto-saves dev-docs progress before context compression
- **SessionEnd**: Cleans up old session cache files

## Dev-Docs Workflow

For complex tasks:
1. `/dev-docs my-feature` to create plan/context/tasks
2. Work on the task incrementally
3. `/dev-docs-update` to save progress (also happens automatically on PreCompact)
4. Resume from dev-docs after context reset
