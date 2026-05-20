# Controller (Presentation) Layer

This layer contains REST controllers that expose API endpoints for the client application.

## Key APIs:
- **AuthController**: Handles JWT login, user registration, and token validation.
- **CarController**: Handles retrieving catalog details (listing cars, searching, filtering, and detail views).
- **PaymentController**: Manages Stripe intent creation, transaction status checking, and webhooks.
- **NotificationController**: Allows subscribing to topics or triggering push notifications via FCM.
