# Presentation Layer

Responsible for UI views, user interactions, and visual state management.

## Subdirectories:
- **providers/**: Houses state management logic using Riverpod (or Provider) notifier files (e.g., `auth_provider.dart`, `cart_provider.dart`, `catalog_provider.dart`). Connects usecases to the UI.
- **screens/**: Views organized by feature:
  - `auth/`: Login and sign up screens.
  - `catalog/`: Search, lists, and detail views for cars.
  - `cart/`: Selected items list, total calculation.
  - `checkout/`: Stripe payment sheet triggers.
  - `profile/`: Account preferences and order history.
- **widgets/**: General reusable UI elements (e.g., custom form inputs, buttons, product cards, custom Dialogs).
