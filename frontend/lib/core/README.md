# Core Module

This module contains shared configurations, utilities, constants, and global services that span across multiple features and layers.

## Subdirectories:
- **constants/**: Global configuration like endpoints (`api_endpoints.dart`), theme colors (`app_colors.dart`), dimensions, and asset strings.
- **network/**: API client wrapper using `Dio`, interceptors (e.g., adding JWT header), and error handling models.
- **routing/**: Route configurations and definitions (e.g., `app_router.dart` for GoRouter).
- **services/**: Global service clients like secure storage client, Firebase Cloud Messaging (FCM) helpers, and Stripe SDK initializers.
- **theme/**: Definition of app styling, Light and Dark themes (`app_theme.dart`).
- **utils/**: Helpers like text formatters, datetime helpers, and validators.
