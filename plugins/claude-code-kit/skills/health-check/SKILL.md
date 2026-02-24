---
name: health-check
description: Check Claude Code Kit installation status and verify all components are working correctly. Run this after installing the plugin or when something seems wrong. Checks plugin status, agents, skills, hooks, and optional rules.
---

# Claude Code Kit Health Check

Verify that all Claude Code Kit components are properly installed and working.

## Check Procedure

### 1. Plugin Status

Verify `claude-code-kit` plugin is installed and active:
- Run: `claude plugin list` (if available)
- Or check if plugin files exist in the expected location

### 2. Agent Files (8 required)

Check that all agent .md files exist:
- [ ] `agents/plan-reviewer.md`
- [ ] `agents/web-research-specialist.md`
- [ ] `agents/documentation-architect.md`
- [ ] `agents/refactor-planner.md`
- [ ] `agents/code-architecture-reviewer.md`
- [ ] `agents/code-refactor-master.md`
- [ ] `agents/auto-error-resolver.md`
- [ ] `agents/frontend-error-fixer.md`

Verify each has valid YAML frontmatter with `name`, `description`, `model`, `memory`, `tools`, and `maxTurns`.

### 3. Skill Files (4 required)

Check skill directories and SKILL.md files:
- [ ] `skills/skill-developer/SKILL.md` + 6 reference files
- [ ] `skills/dev-docs/SKILL.md`
- [ ] `skills/dev-docs-update/SKILL.md`
- [ ] `skills/health-check/SKILL.md`

### 4. Hook Configuration

Check `hooks/hooks.json` is valid JSON with 4 hook events:
- [ ] `PostToolUse` (command: post-tool-use-tracker.sh)
- [ ] `Stop` (prompt: error handling review)
- [ ] `PreCompact` (prompt: dev-docs auto-save)
- [ ] `SessionEnd` (command: cleanup-cache.sh)

### 5. Scripts

Check scripts exist and are executable:
- [ ] `scripts/post-tool-use-tracker.sh` (executable)
- [ ] `scripts/cleanup-cache.sh` (executable)
- [ ] `scripts/lib/detect-project.sh` (executable)

### 6. Rules (Optional)

Check if kit rules are installed in `~/.claude/rules/`:
- [ ] `kit-overview.md`
- [ ] `error-handling.md`
- [ ] `dev-docs-guide.md`

Rules are optional - the kit works without them.

## Result Format

Report results as:
- Items that pass: note as working
- Items that fail: describe the issue and how to fix it
- Overall summary: N/M items passing

## Troubleshooting

If items fail:
1. **Plugin not found**: Re-install with `claude plugin install --source local /path/to/claude-code-kit`
2. **Scripts not executable**: Run `chmod +x scripts/*.sh scripts/lib/*.sh`
3. **hooks.json invalid**: Check JSON syntax
4. **Missing files**: Check plugin installation path
