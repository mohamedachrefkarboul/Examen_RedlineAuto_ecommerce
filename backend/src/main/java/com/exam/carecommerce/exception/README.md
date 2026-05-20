# Exception Handling Layer

Contains custom runtime exception implementations and global error formatting configs.

## Key Components:
- **GlobalExceptionHandler**: An `@ControllerAdvice` mapping custom and built-in exceptions to standard REST JSON error response objects (e.g., `ErrorResponseDTO`).
- **ResourceNotFoundException**: Triggered when requested database entities (like a car or user) cannot be found.
- **UnauthorizedException**: Custom error for authentication failures or invalid JWT tokens.
