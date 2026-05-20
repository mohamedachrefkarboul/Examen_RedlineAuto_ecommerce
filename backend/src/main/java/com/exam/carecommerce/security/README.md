# Security Infrastructure Layer

Provides application security configuration, token utilities, filters, and user details implementation.

## Key Components:
- **JwtUtils**: Utilities to generate, validate, and parse JWT claims (subject, expiration, etc.).
- **JwtAuthTokenFilter**: Request filter intercepting requests to validate the Bearer token in the `Authorization` header.
- **UserDetailsServiceImpl**: Integrates authentication database lookups with Spring Security context.
