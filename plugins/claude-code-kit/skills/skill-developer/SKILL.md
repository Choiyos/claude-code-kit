---
name: skill-developer
description: Create and manage Claude Code skills following Anthropic best practices. Use when creating new skills, understanding trigger patterns, working with hooks (17 event types, 3 handler types), debugging skill activation, or implementing progressive disclosure. Covers skill structure, YAML frontmatter, trigger types, enforcement levels, hook mechanisms, and the 500-line rule.
---

# Skill Developer Guide

## Purpose

Comprehensive guide for creating and managing skills in Claude Code, following Anthropic's official best practices including the 500-line rule and progressive disclosure pattern.

## When to Use This Skill

Automatically activates when you mention:
- Creating or adding skills
- Understanding how skill activation works
- Working with hooks or hook events
- Claude Code best practices
- Progressive disclosure
- YAML frontmatter
- 500-line rule

---

## System Overview

### How Skills Are Discovered

Claude Code **natively discovers** skills by reading the `description` field in each SKILL.md's YAML frontmatter. When a user's prompt matches the description, Claude automatically invokes the skill. No custom hook is needed for basic skill discovery.

### Hook Architecture (17 Events, 3 Handler Types)

**17 Hook Events:**
- `UserPromptSubmit`, `PreToolUse`, `PostToolUse`, `PostToolUseFailure`
- `PermissionRequest`, `Notification`, `Stop`
- `SubagentStart`, `SubagentStop`
- `PreCompact`, `SessionStart`, `SessionEnd`
- `TeammateIdle`, `TaskCompleted`, `ConfigChange`
- `WorktreeCreate`, `WorktreeRemove`

**3 Handler Types:**

| Type | Description | Use When |
|------|------------|----------|
| `command` | Runs shell script | File I/O, external tools |
| `prompt` | Single-turn LLM call | Code review, analysis |
| `agent` | Multi-turn with tools | Complex multi-step tasks |

### Plugin Hook Configuration

Hooks are defined in `hooks/hooks.json` within the plugin:

```json
{
  "hooks": {
    "PostToolUse": [{
      "matcher": "Edit|MultiEdit|Write",
      "hooks": [{
        "type": "command",
        "command": "${CLAUDE_PLUGIN_ROOT}/scripts/my-hook.sh",
        "timeout": 10
      }]
    }]
  }
}
```

Plugin hooks **auto-merge** with existing hooks (never overwrite).

---

## Skill Types

### 1. Guardrail Skills

**Purpose:** Enforce critical best practices that prevent errors

**Characteristics:**
- Enforcement: `"block"` via PreToolUse hook
- Priority: `"critical"` or `"high"`
- Block file edits until condition met
- Session-aware (don't repeat nag)

**When to Use:**
- Mistakes that cause runtime errors
- Data integrity concerns
- Critical compatibility issues

### 2. Domain Skills

**Purpose:** Provide comprehensive guidance for specific areas

**Characteristics:**
- Enforcement: `"suggest"` (advisory)
- Priority: `"high"` or `"medium"`
- Topic or domain-specific
- Comprehensive documentation

**When to Use:**
- Complex systems requiring deep knowledge
- Best practices documentation
- Architectural patterns

---

## Quick Start: Creating a New Skill

### Step 1: Create Skill File

**Location:** `.claude/skills/{skill-name}/SKILL.md`

**Template:**
```markdown
---
name: my-new-skill
description: Brief description including keywords that trigger this skill. Mention topics, file types, and use cases. Be explicit about trigger terms.
---

# My New Skill

## Purpose
What this skill helps with

## When to Use
Specific scenarios and conditions

## Key Information
The actual guidance, documentation, patterns, examples
```

**Best Practices:**
- Name: Lowercase, hyphens, gerund form preferred
- Description: Include ALL trigger keywords/phrases (max 1024 chars)
- Content: Under 500 lines - use reference files for details
- Examples: Real code examples
- Structure: Clear headings, lists, code blocks

### Step 2: Test

After creating the skill, test by asking Claude about the topic. Claude should automatically discover and invoke the skill based on the description.

### Step 3: Add Custom Hook Triggers (Optional)

For advanced trigger patterns (file-based, content-based), create a `skill-rules.json` in your project's `.claude/skills/` directory. See [SKILL_RULES_REFERENCE.md](SKILL_RULES_REFERENCE.md).

### Step 4: Follow Anthropic Best Practices

- Keep SKILL.md under 500 lines
- Use progressive disclosure with reference files
- Add table of contents to reference files > 100 lines
- Write detailed description with trigger keywords
- Test with 3+ real scenarios before documenting
- Iterate based on actual usage

---

## Enforcement Levels

### BLOCK (Critical Guardrails)

- Physically prevents Edit/Write tool execution via PreToolUse hook
- Exit code 2 from hook, stderr message sent to Claude
- **Use For**: Critical mistakes, data integrity, security issues

### SUGGEST (Recommended)

- Claude natively discovers via SKILL.md description
- Claude is aware of relevant skills
- Not enforced, just advisory
- **Use For**: Domain guidance, best practices, how-to guides

### WARN (Optional)

- Low priority suggestions
- Advisory only, minimal enforcement
- **Rarely used** - most skills are either BLOCK or SUGGEST

---

## Skip Conditions

### 1. Session Tracking
- First edit triggers block, updates session state
- Second edit (same session) allows through
- State File: `.claude/hooks/state/skills-used-{session_id}.json`

### 2. File Markers
- Add `// @skip-validation` comment to permanently skip a file
- Use sparingly

### 3. Environment Variables
- `SKIP_SKILL_GUARDRAILS=true` disables ALL guardrails
- Skill-specific: `SKIP_DB_VERIFICATION=true`

---

## Testing Checklist

- [ ] Skill file created in `.claude/skills/{name}/SKILL.md`
- [ ] Proper frontmatter with name and description
- [ ] Description contains trigger keywords
- [ ] Claude discovers skill when asked about the topic
- [ ] Block message is clear and actionable (if guardrail)
- [ ] Skip conditions configured appropriately
- [ ] No false positives in testing
- [ ] No false negatives in testing
- [ ] **SKILL.md under 500 lines**
- [ ] Reference files created if needed
- [ ] Table of contents added to files > 100 lines

---

## Reference Files

### [TRIGGER_TYPES.md](TRIGGER_TYPES.md)
Complete guide to all trigger types: keywords, intent patterns, file paths, content patterns.

### [SKILL_RULES_REFERENCE.md](SKILL_RULES_REFERENCE.md)
Complete skill-rules.json schema with field-by-field explanations and examples.

### [HOOK_MECHANISMS.md](HOOK_MECHANISMS.md)
Deep dive into hook internals: 17 events, 3 handler types, exit codes, session state.

### [TROUBLESHOOTING.md](TROUBLESHOOTING.md)
Comprehensive debugging guide for skill activation issues.

### [PATTERNS_LIBRARY.md](PATTERNS_LIBRARY.md)
Ready-to-use pattern collection: intent patterns, file paths, content patterns.

### [ADVANCED.md](ADVANCED.md)
Future enhancements: dynamic rules, skill dependencies, analytics, versioning.

---

## Quick Reference Summary

### Create New Skill (4 Steps)

1. Create `.claude/skills/{name}/SKILL.md` with rich description
2. Test: ask Claude about the topic
3. (Optional) Add to `skill-rules.json` for advanced triggers
4. Keep SKILL.md under 500 lines

### Handler Types

- **command**: Shell script execution
- **prompt**: Single-turn LLM analysis
- **agent**: Multi-turn with tool access

### Anthropic Best Practices

- **500-line rule**: Keep SKILL.md under 500 lines
- **Progressive disclosure**: Use reference files for details
- **Table of contents**: Add to reference files > 100 lines
- **Rich descriptions**: Include all trigger keywords (max 1024 chars)
- **Gerund naming**: Prefer verb + -ing (e.g., "processing-pdfs")
