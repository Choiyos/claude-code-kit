---
description: Error handling principles and reminders for code quality
---

# Error Handling Principles

When writing or modifying code, always consider:

## Checklist

1. **Async functions**: Do they have try-catch or proper error propagation?
2. **API/DB operations**: Do they handle failure cases and return appropriate error responses?
3. **Error logging**: Are errors being logged to the project's error monitoring system?
4. **User-facing errors**: Do they provide meaningful error messages?
5. **Resource cleanup**: Are resources (connections, streams, files) cleaned up on error?

## Patterns

- Catch errors at the appropriate level (don't swallow silently, don't over-catch)
- Use the project's established error handling patterns (check existing code)
- Return proper HTTP status codes for API errors
- Include enough context in error messages for debugging
- Don't expose internal details in user-facing error messages
