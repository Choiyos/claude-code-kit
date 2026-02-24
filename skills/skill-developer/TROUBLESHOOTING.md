# Troubleshooting - Skill Activation Issues

Debugging guide for skill activation problems.

## Table of Contents

- [Skill Not Discovered by Claude](#skill-not-discovered-by-claude)
- [Hook Not Triggering](#hook-not-triggering)
- [False Positives](#false-positives)
- [Hook Not Executing](#hook-not-executing)
- [Performance Issues](#performance-issues)

---

## Skill Not Discovered by Claude

**Symptoms:** Ask about a topic covered by a skill, but Claude doesn't use it.

### 1. Description Missing Keywords

**Check:** Does the SKILL.md `description` field contain the keywords you used?

```yaml
---
description: Guide for authentication, JWT tokens, session management
---
```

- "How do JWT tokens work?" -> Matches "JWT tokens"
- "How do I log in?" -> Doesn't match (add "login" to description)

**Fix:** Add more keywords and phrases to the description.

### 2. SKILL.md Not in Correct Location

**Check:** Is the file at `.claude/skills/{name}/SKILL.md`?

```bash
ls .claude/skills/*/SKILL.md
```

**Fix:** Move the file to the correct path.

### 3. Frontmatter Syntax Error

**Check:** YAML frontmatter must be valid:

```yaml
---
name: my-skill
description: Must be a single line or quoted multi-line string
---
```

**Common errors:**
- Missing `---` delimiters
- Unquoted special characters in description
- Missing `name` or `description` fields

---

## Hook Not Triggering

### PreToolUse Not Blocking

**Common Causes:**

#### 1. File Path Doesn't Match

Check `fileTriggers.pathPatterns` against the actual file path.

#### 2. Session Already Used Skill

Check session state:
```bash
ls .claude/hooks/state/
```

Delete the state file to reset.

#### 3. File Marker Present

```bash
grep "@skip-validation" path/to/file
```

Remove marker if needed.

#### 4. Environment Variable Override

```bash
echo $SKIP_SKILL_GUARDRAILS
```

Unset if needed: `unset SKIP_SKILL_GUARDRAILS`

---

## False Positives

**Symptoms:** Skill triggers when it shouldn't.

### Keywords Too Generic

**Problem:**
```json
"keywords": ["user", "system", "create"]
```

**Fix:** Make keywords more specific:
```json
"keywords": ["user authentication", "user tracking", "create feature"]
```

### Intent Patterns Too Broad

**Problem:**
```json
"intentPatterns": ["(create)"]
```

**Fix:** Add context:
```json
"intentPatterns": ["(create|add).*?(database|table|feature)"]
```

### File Paths Too Generic

**Problem:**
```json
"pathPatterns": ["src/**"]
```

**Fix:** Narrow down:
```json
"pathPatterns": ["src/services/**/*.ts", "src/controllers/**/*.ts"]
```

---

## Hook Not Executing

**Symptoms:** Hook doesn't run at all.

### 1. Hook Not Registered

**For plugins:** Check `hooks/hooks.json` exists and is valid JSON.

**For project hooks:** Check `.claude/settings.json`:
```bash
python3 -c "import json; print(json.dumps(json.load(open('.claude/settings.json')).get('hooks', {}), indent=2))"
```

### 2. Script Not Executable

```bash
ls -l .claude/hooks/*.sh
# or for plugins:
ls -l scripts/*.sh
```

**Fix:** `chmod +x scripts/*.sh`

### 3. Script Error

Run the script manually:
```bash
echo '{"session_id":"test","tool_name":"Edit","tool_input":{"file_path":"test.ts"}}' | ./scripts/my-hook.sh
echo "Exit code: $?"
```

### 4. Plugin Not Active

```bash
claude plugin list
```

Check that the plugin is installed and enabled.

---

## Performance Issues

**Symptoms:** Noticeable delay before prompt/edit.

### Too Many Patterns

Reduce patterns in skill-rules.json. Combine similar patterns.

### Complex Regex

Simplify alternations:
```regex
# Slow
(create|add|modify|update|implement|build).*?(feature|endpoint|route|service|controller|component)

# Faster
(create|add).*?(feature|endpoint)
```

### Large Files

Content pattern matching reads entire files. Only use when necessary.

### Measure Performance

```bash
time echo '{"session_id":"test","tool_name":"Edit","tool_input":{"file_path":"test.ts"}}' | ./scripts/my-hook.sh
```

Target: command hooks < 100ms

---

**Related Files:**
- [SKILL.md](SKILL.md) - Main skill guide
- [HOOK_MECHANISMS.md](HOOK_MECHANISMS.md) - How hooks work
- [SKILL_RULES_REFERENCE.md](SKILL_RULES_REFERENCE.md) - Configuration reference
