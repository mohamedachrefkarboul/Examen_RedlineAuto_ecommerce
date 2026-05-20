# Repository Layer

Interfaces extending `JpaRepository` or custom repository abstractions that manage low-level SQL database persistence and retrieval.

## Core Repositories:
- **UserRepository**: Operations to find user records (e.g., `findByUsername`, `findByEmail`).
- **CarRepository**: Query operations for searching and filtering cars.
- **OrderRepository**: Query operations for tracking user orders and statuses.
