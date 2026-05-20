# Model (JPA Entity) Layer

This layer maps physical database tables to Java objects using JPA/Hibernate annotations.

## Core Models:
- **User**: Holds login credentials, email, password, roles (e.g., USER, ADMIN), and FCM tokens.
- **Car**: Car metadata (make, model, year, price, image URLs, description).
- **Order**: Order details, user reference, transaction ID, date, status, total price.
- **OrderItem**: Breakdown of specific items (cars) within an order.
