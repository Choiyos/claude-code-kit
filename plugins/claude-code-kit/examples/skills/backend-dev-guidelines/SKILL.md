---
name: backend-dev-guidelines
description: Backend development guidelines for Node.js, Express, TypeScript microservices. Covers layered architecture (routes, controllers, services, repositories), error handling with try-catch, API response patterns, middleware, validation with Zod or Joi, database access patterns, and testing strategies. Use when creating routes, controllers, services, or working with Express APIs.
---

# Backend Development Guidelines

## Architecture

### Layered Pattern

```
Routes → Controllers → Services → Repositories → Database
```

- **Routes**: HTTP method + path + middleware chain + controller method
- **Controllers**: Request parsing, validation, response formatting
- **Services**: Business logic, orchestration
- **Repositories**: Data access, database queries

### File Organization

```
src/
├── routes/          # Route definitions
├── controllers/     # Request/response handling
├── services/        # Business logic
├── repositories/    # Data access
├── middleware/       # Express middleware
├── types/           # TypeScript interfaces
├── utils/           # Shared utilities
└── config/          # Configuration
```

## Error Handling

### Controller Pattern

```typescript
async handler(req: Request, res: Response) {
  try {
    const result = await this.service.doSomething(req.body);
    res.json({ success: true, data: result });
  } catch (error) {
    // Log to monitoring system
    logger.error('Handler failed', { error, path: req.path });
    res.status(500).json({ success: false, error: 'Internal server error' });
  }
}
```

### Service Pattern

```typescript
async doSomething(input: Input): Promise<Result> {
  // Validate input
  // Execute business logic
  // Handle expected errors with specific error types
  // Let unexpected errors propagate
}
```

## Validation

Validate at the boundary (controllers/middleware), not deep inside services:

```typescript
const schema = z.object({
  name: z.string().min(1),
  email: z.string().email(),
});

const validated = schema.parse(req.body);
```

## Database Access

- Use parameterized queries (never string concatenation)
- Wrap in transactions when multiple operations must succeed together
- Handle connection errors gracefully
- Use connection pooling

## Testing

- Unit test services with mocked repositories
- Integration test routes with test database
- Test error paths, not just happy paths
