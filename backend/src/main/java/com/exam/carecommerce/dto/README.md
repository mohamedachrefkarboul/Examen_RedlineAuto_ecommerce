# DTO (Data Transfer Object) Layer

This layer contains objects representing requests and responses. Using DTOs decouples the database models (JPA Entities) from the network payload.

## Key DTOs:
- **AuthRequest / AuthResponse**: Structured login requests and authentication payloads (including JWT).
- **PaymentIntentRequest**: DTO requesting a payment amount and currency.
- **CarDTO**: Formatted JSON representation of car details.
