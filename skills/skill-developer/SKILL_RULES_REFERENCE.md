# skill-rules.json - Complete Reference

Schema and configuration reference for `.claude/skills/skill-rules.json`.

## Table of Contents

- [File Location](#file-location)
- [Complete Schema](#complete-schema)
- [Field Guide](#field-guide)
- [Example: Guardrail Skill](#example-guardrail-skill)
- [Example: Domain Skill](#example-domain-skill)
- [Validation](#validation)

---

## File Location

**Global:** `~/.claude/skills/skill-rules.json`
**Project:** `[project]/.claude/skills/skill-rules.json`

If both exist and a custom UserPromptSubmit hook is configured, the hook should merge them (project rules take priority).

---

## Complete Schema

```typescript
interface SkillRules {
    version: string;
    skills: Record<string, SkillRule>;
}

interface SkillRule {
    type: 'guardrail' | 'domain';
    enforcement: 'block' | 'suggest' | 'warn';
    priority: 'critical' | 'high' | 'medium' | 'low';

    promptTriggers?: {
        keywords?: string[];
        intentPatterns?: string[];  // Regex strings
    };

    fileTriggers?: {
        pathPatterns: string[];     // Glob patterns
        pathExclusions?: string[];  // Glob patterns
        contentPatterns?: string[]; // Regex strings
        createOnly?: boolean;
    };

    blockMessage?: string;  // For guardrails, {file_path} placeholder

    skipConditions?: {
        sessionSkillUsed?: boolean;
        fileMarkers?: string[];          // e.g., ["@skip-validation"]
        envOverride?: string;            // e.g., "SKIP_DB_VERIFICATION"
    };
}
```

---

## Field Guide

### Top Level

| Field | Type | Required | Description |
|-------|------|----------|-------------|
| `version` | string | Yes | Schema version (currently "1.0") |
| `skills` | object | Yes | Map of skill name to SkillRule |

### SkillRule Fields

| Field | Type | Required | Description |
|-------|------|----------|-------------|
| `type` | string | Yes | "guardrail" (enforced) or "domain" (advisory) |
| `enforcement` | string | Yes | "block" (PreToolUse), "suggest" (UserPromptSubmit), or "warn" |
| `priority` | string | Yes | "critical", "high", "medium", or "low" |
| `promptTriggers` | object | Optional | Triggers for prompt-based hooks |
| `fileTriggers` | object | Optional | Triggers for file-based hooks |
| `blockMessage` | string | Required* | Required if enforcement="block" |
| `skipConditions` | object | Optional | Escape hatches and session tracking |

### promptTriggers Fields

| Field | Type | Description |
|-------|------|-------------|
| `keywords` | string[] | Exact substring matches (case-insensitive) |
| `intentPatterns` | string[] | Regex patterns for intent detection |

### fileTriggers Fields

| Field | Type | Description |
|-------|------|-------------|
| `pathPatterns` | string[] | Glob patterns for file paths |
| `pathExclusions` | string[] | Glob patterns to exclude |
| `contentPatterns` | string[] | Regex patterns to match file content |
| `createOnly` | boolean | Only trigger when creating new files |

### skipConditions Fields

| Field | Type | Description |
|-------|------|-------------|
| `sessionSkillUsed` | boolean | Skip if skill already used this session |
| `fileMarkers` | string[] | Skip if file contains comment marker |
| `envOverride` | string | Environment variable name to disable skill |

---

## Example: Guardrail Skill

```json
{
  "database-verification": {
    "type": "guardrail",
    "enforcement": "block",
    "priority": "critical",
    "promptTriggers": {
      "keywords": ["prisma", "database", "table", "column", "schema"],
      "intentPatterns": [
        "(add|create).*?(user|feature)",
        "(modify|update).*?(table|column|schema)"
      ]
    },
    "fileTriggers": {
      "pathPatterns": ["**/schema.prisma", "src/services/**/*.ts"],
      "pathExclusions": ["**/*.test.ts"],
      "contentPatterns": ["import.*[Pp]risma", "PrismaService"]
    },
    "blockMessage": "BLOCKED - Database Operation Detected\n\nREQUIRED: Use 'database-verification' skill first.\nFile: {file_path}",
    "skipConditions": {
      "sessionSkillUsed": true,
      "fileMarkers": ["@skip-validation"],
      "envOverride": "SKIP_DB_VERIFICATION"
    }
  }
}
```

---

## Example: Domain Skill

```json
{
  "frontend-dev-guidelines": {
    "type": "domain",
    "enforcement": "suggest",
    "priority": "high",
    "promptTriggers": {
      "keywords": ["component", "react", "frontend", "UI"],
      "intentPatterns": [
        "(create|add|build).*?(component|page|modal)"
      ]
    },
    "fileTriggers": {
      "pathPatterns": ["src/components/**/*.tsx"],
      "pathExclusions": ["**/*.test.tsx"]
    }
  }
}
```

---

## Validation

### Check JSON Syntax

```bash
cat .claude/skills/skill-rules.json | python3 -m json.tool
# or if jq is available:
cat .claude/skills/skill-rules.json | jq .
```

### Validation Checklist

- [ ] JSON syntax valid
- [ ] All skill names match SKILL.md filenames
- [ ] Guardrails have `blockMessage`
- [ ] Intent patterns are valid regex
- [ ] File path patterns use correct glob syntax
- [ ] Content patterns escape special characters
- [ ] No duplicate skill names

---

**Related Files:**
- [SKILL.md](SKILL.md) - Main skill guide
- [TRIGGER_TYPES.md](TRIGGER_TYPES.md) - Complete trigger documentation
- [TROUBLESHOOTING.md](TROUBLESHOOTING.md) - Debugging configuration issues
