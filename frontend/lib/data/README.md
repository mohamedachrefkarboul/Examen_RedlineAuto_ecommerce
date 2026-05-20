# Data Layer

Implements the repository interfaces defined in the `domain` layer. This layer deals directly with network and persistence resources.

## Subdirectories:
- **models/**: Extends entities from the domain layer and implements serialization functions (such as `fromJson` and `toJson`). Usually uses code generators like Freezed.
- **datasources/**: Classes making actual REST calls to the Spring Boot backend (`RemoteDataSource`) or reading/writing to secure local storage (`LocalDataSource`).
- **repositories/**: Concrete repository implementations. These handle logic to fetch data from remote sources first, cache locally if needed, and handle network offline fallback logic.
