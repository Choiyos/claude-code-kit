# Common Patterns Library

Ready-to-use regex and glob patterns for skill triggers. Copy and customize.

---

## Intent Patterns (Regex)

### Feature/Endpoint Creation
```regex
(add|create|implement|build).*?(feature|endpoint|route|service|controller)
```

### Component Creation
```regex
(create|add|make|build).*?(component|UI|page|modal|dialog|form)
```

### Database Work
```regex
(add|create|modify|update).*?(user|table|column|field|schema|migration)
(database|prisma|sequelize|typeorm).*?(change|update|query)
```

### Error Handling
```regex
(fix|handle|catch|debug).*?(error|exception|bug)
(add|implement).*?(try|catch|error.*?handling)
```

### Explanation Requests
```regex
(how does|how do|explain|what is|describe|tell me about).*?
```

### Testing
```regex
(write|create|add).*?(test|spec|unit.*?test)
```

---

## File Path Patterns (Glob)

### Frontend (Generic)
```glob
src/components/**/*.tsx
src/components/**/*.vue
src/components/**/*.svelte
src/pages/**/*
src/features/**/*
```

### Backend (Generic)
```glob
src/services/**/*.ts
src/controllers/**/*.ts
src/routes/**/*.ts
src/api/**/*
```

### Database
```glob
**/schema.prisma
**/migrations/**/*.sql
**/models/**/*
**/entities/**/*
```

### Test Exclusions
```glob
**/*.test.ts
**/*.test.tsx
**/*.spec.ts
**/__tests__/**
```

---

## Content Patterns (Regex)

### ORM/Database
```regex
import.*prisma                # Prisma
import.*sequelize             # Sequelize
import.*typeorm               # TypeORM
import.*mongoose              # Mongoose
\.findMany\(                  # Query methods
\.create\(
\.update\(
\.delete\(
```

### Controllers/Routes
```regex
export class.*Controller
router\.(get|post|put|delete|patch)
app\.(get|post|put|delete|patch)
@(Get|Post|Put|Delete|Patch)\(    # NestJS decorators
```

### React/Components
```regex
export.*React\.FC
export default function.*
useState|useEffect
useQuery|useMutation              # TanStack Query
```

### Error Handling
```regex
try\s*\{
catch\s*\(
throw new
\.catch\(
```

---

## Usage Example

```json
{
  "my-skill": {
    "promptTriggers": {
      "intentPatterns": [
        "(create|add|build).*?(component|UI|page)"
      ]
    },
    "fileTriggers": {
      "pathPatterns": ["src/components/**/*.tsx"],
      "contentPatterns": ["useState|useEffect"]
    }
  }
}
```

---

**Related Files:**
- [SKILL.md](SKILL.md) - Main skill guide
- [TRIGGER_TYPES.md](TRIGGER_TYPES.md) - Detailed trigger documentation
