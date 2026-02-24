# Changelog

All notable changes to this project will be documented in this file.

## [1.0.0] - 2026-02-23

### Added
- Initial release as Claude Code Plugin
- 8 universal agents with YAML frontmatter (model, memory, tools, maxTurns)
  - plan-reviewer (sonnet)
  - web-research-specialist (sonnet)
  - documentation-architect (sonnet)
  - refactor-planner (sonnet)
  - code-architecture-reviewer (opus)
  - code-refactor-master (opus)
  - auto-error-resolver (opus)
  - frontend-error-fixer (opus)
- 4 skills: skill-developer, dev-docs, dev-docs-update, health-check
- 4 hook events: PostToolUse, Stop, PreCompact, SessionEnd
- Auto-detect project tech stack from markers (package.json, Cargo.toml, etc.)
- Unified cache at `~/.claude/cache/{session_id}/`
- 3 optional rules files for kit awareness
- Templates for creating custom agents, skills, and rules
- Examples with skill-activation-prompt for advanced use cases

### Design Decisions
- Plugin architecture (not manual install) for one-command install/remove
- No Node.js/tsx dependency - pure bash + type:"prompt" hooks
- `${CLAUDE_PLUGIN_ROOT}` for path resolution (no $HOME substitution)
- Plugin hooks auto-merge with existing hooks (no overwrite risk)
- Native skill discovery via description field (no custom UserPromptSubmit hook)
- All agents have `memory: user` for cross-session learning
