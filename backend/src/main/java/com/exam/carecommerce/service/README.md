# Service Layer

Defines the business logic interfaces and concrete implementations. This layer coordinates between controllers (presentation) and repositories (infrastructure).

## Key Services:
- **AuthService**: Handles registration, credentials validation, password hashing, and token dispatching.
- **CarService**: Deals with business rules for listing and managing cars.
- **PaymentService**: Talks to Stripe API client, processes transactions, and completes payment flows.
- **NotificationService**: Integrates FCM messaging payload building and push notifications dispatch.
