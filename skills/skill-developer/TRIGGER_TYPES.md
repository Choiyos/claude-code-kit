# Trigger Types - Complete Guide

Reference for configuring skill triggers in Claude Code.

## Table of Contents

- [Native Discovery (Description)](#native-discovery-description)
- [Keyword Triggers](#keyword-triggers)
- [Intent Pattern Triggers](#intent-pattern-triggers)
- [File Path Triggers](#file-path-triggers)
- [Content Pattern Triggers](#content-pattern-triggers)
- [Best Practices Summary](#best-practices-summary)

---

## Native Discovery (Description)

### How It Works

Claude Code reads the `description` field in SKILL.md's YAML frontmatter and automatically invokes the skill when the user's prompt matches.

### Use For

Most skills. This is the simplest and recommended trigger method.

### Configuration

```yaml
---
name: my-skill
description: Guide for implementing authentication flows, JWT tokens, session management, and OAuth integration. Use when working with login, signup, password reset, or access control.
---
```

### Best Practices

- Include ALL keywords that should trigger the skill
- Be explicit about use cases
- Max 1024 characters
- No custom hook needed

---

## Keyword Triggers

### How It Works

Case-insensitive substring matching in user's prompt via skill-rules.json.

### Use For

Advanced project-specific activation when native discovery isn't sufficient.

### Configuration

```json
"promptTriggers": {
  "keywords": ["layout", "grid", "toolbar", "submission"]
}
```

### Best Practices

- Use specific, unambiguous terms
- Include common variations ("layout", "layout system", "grid layout")
- Avoid overly generic words ("system", "work", "create")
- Test with real prompts

---

## Intent Pattern Triggers

### How It Works

Regex pattern matching to detect user's intent even when they don't mention the topic explicitly.

### Configuration

```json
"promptTriggers": {
  "intentPatterns": [
    "(create|add|implement).*?(feature|endpoint)",
    "(how does|explain).*?(layout|workflow)"
  ]
}
```

### Best Practices

- Capture common action verbs: `(create|add|modify|build|implement)`
- Include domain-specific nouns: `(feature|endpoint|component|workflow)`
- Use non-greedy matching: `.*?` instead of `.*`
- Test patterns at https://regex101.com/
- Don't make patterns too broad (causes false positives)

### Common Pattern Examples

```regex
# Database Work
(add|create|implement).*?(user|login|auth|feature)

# Frontend Work
(create|add|make|build).*?(component|UI|page|modal|dialog)

# Error Handling
(fix|handle|catch|debug).*?(error|exception|bug)
```

---

## File Path Triggers

### How It Works

Glob pattern matching against the file path being edited (PreToolUse hook).

### Configuration

```json
"fileTriggers": {
  "pathPatterns": [
    "src/components/**/*.tsx",
    "src/services/**/*.ts"
  ],
  "pathExclusions": [
    "**/*.test.ts",
    "**/*.spec.ts"
  ]
}
```

### Glob Pattern Syntax

- `**` = Any number of directories (including zero)
- `*` = Any characters within a directory name

### Best Practices

- Be specific to avoid false positives
- Use exclusions for test files
- Use narrower patterns: `src/services/**` not `src/**`

---

## Content Pattern Triggers

### How It Works

Regex pattern matching against the file's actual content (PreToolUse hook).

### Configuration

```json
"fileTriggers": {
  "contentPatterns": [
    "import.*prisma",
    "\\.findMany\\(",
    "export class.*Controller"
  ]
}
```

### Best Practices

- Match imports: `import.*prisma` (broad) or `import.*[Pp]risma` (case-insensitive)
- Escape special regex chars: `\\.findMany\\(` not `.findMany(`
- Test against real file content
- Only add when truly necessary (reads entire file)

---

## Best Practices Summary

### DO:
- Start with native discovery (description field)
- Use specific, unambiguous keywords
- Test all patterns with real examples
- Use non-greedy regex: `.*?`
- Escape special characters in content patterns
- Add exclusions for test files

### DON'T:
- Use overly generic keywords ("system", "work")
- Make intent patterns too broad
- Forget to test with regex tester
- Use greedy regex: `.*` instead of `.*?`
- Add file/content triggers unless native discovery isn't enough

---

**Related Files:**
- [SKILL.md](SKILL.md) - Main skill guide
- [SKILL_RULES_REFERENCE.md](SKILL_RULES_REFERENCE.md) - Complete skill-rules.json schema
- [PATTERNS_LIBRARY.md](PATTERNS_LIBRARY.md) - Ready-to-use pattern library
