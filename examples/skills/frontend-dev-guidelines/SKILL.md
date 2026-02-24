---
name: frontend-dev-guidelines
description: Frontend development guidelines for React and TypeScript applications. Covers component patterns (functional components, hooks), file organization with features directory, styling approaches, data fetching with TanStack Query or SWR, routing, performance optimization (lazy loading, memoization), and TypeScript best practices. Use when creating components, pages, or working with frontend code.
---

# Frontend Development Guidelines

## Component Patterns

### Functional Components

```tsx
interface ButtonProps {
  label: string;
  onClick: () => void;
  variant?: 'primary' | 'secondary';
}

export function Button({ label, onClick, variant = 'primary' }: ButtonProps) {
  return (
    <button className={`btn btn-${variant}`} onClick={onClick}>
      {label}
    </button>
  );
}
```

### File Organization

```
src/
├── components/      # Shared/reusable components
├── features/        # Feature-specific code
│   └── auth/
│       ├── components/
│       ├── hooks/
│       ├── types.ts
│       └── index.ts
├── hooks/           # Shared hooks
├── pages/           # Route pages
├── types/           # Global types
└── utils/           # Utilities
```

## Data Fetching

Use the project's established data fetching library (TanStack Query, SWR, etc.):

```tsx
function UserList() {
  const { data, isLoading, error } = useQuery({
    queryKey: ['users'],
    queryFn: () => apiClient.get('/users'),
  });

  if (isLoading) return <LoadingSpinner />;
  if (error) return <ErrorMessage error={error} />;

  return <UserTable data={data} />;
}
```

## Performance

- Lazy load routes and heavy components
- Memoize expensive computations with `useMemo`
- Use `useCallback` for callback props passed to child components
- Avoid unnecessary re-renders (check with React DevTools Profiler)

## TypeScript

- Define props interfaces for all components
- Use strict mode
- Avoid `any` - use `unknown` if type is truly unknown
- Export types from feature modules

## Error Handling

- Use error boundaries for component tree protection
- Handle loading and error states in every data-fetching component
- Show meaningful error messages to users
