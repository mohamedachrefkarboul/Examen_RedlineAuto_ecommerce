# Domain Layer

The core of Clean Architecture. This layer is completely independent of external packages, UI, databases, and APIs. It contains strictly the business rules and entities.

## Subdirectories:
- **entities/**: Simple, immutable Dart classes representing the fundamental business models (e.g., `CarEntity`, `UserEntity`, `OrderEntity`).
- **repositories/**: Abstract repository contracts defining what data operations can be done. Concrete implementations of these are located in the `data` layer.
- **usecases/**: High-level operations representing concrete user activities and application logic (e.g., `LoginUseCase`, `GetAvailableCarsUseCase`, `ProcessCheckoutUseCase`).
