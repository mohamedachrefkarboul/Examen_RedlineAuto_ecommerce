# 🚗 Redline Auto — Premium Car E-Commerce App

<p align="center">
  <img src="https://img.shields.io/badge/Flutter-3.x-02569B?style=for-the-badge&logo=flutter" />
  <img src="https://img.shields.io/badge/Spring_Boot-3.1.5-6DB33F?style=for-the-badge&logo=springboot" />
  <img src="https://img.shields.io/badge/MySQL-8.0-4479A1?style=for-the-badge&logo=mysql" />
  <img src="https://img.shields.io/badge/Platform-Android%20%7C%20Web-brightgreen?style=for-the-badge" />
</p>

> A full-stack premium car marketplace — buy, sell, and manage luxury vehicles with a stunning dark UI, real-time order tracking, and integrated payment flows.

---

## 📱 Screenshots & Features

| Feature | Description |
|---|---|
| 🔐 Auth | JWT-secured login & registration |
| 🚗 Car Catalog | Browse luxury cars with filters |
| ❤️ Favorites | Save cars to wishlist |
| 🛒 Cart | Add/remove cars, live badge counter |
| 💳 Payment | Credit Card, PayPal & Cash on Delivery |
| 📦 Orders | Real-time order status tracking |
| 🔔 Notifications | Local push notifications (Android) |
| 📸 Sell Car | List your own car with image upload |
| 👤 Profile | Edit profile, manage listings |
| 🌐 Web | Full web support via Chrome |

---

## 🏗️ Architecture

```
frontend/lib/
├── core/              # Constants, themes, shared utilities
├── data/
│   ├── models/        # CarModel, CartItemModel, etc. (Freezed + JSON)
│   └── repositories/  # Data layer implementations
├── domain/            # Business logic / use cases
├── presentation/
│   ├── providers/     # Riverpod state providers
│   └── screens/       # All UI screens
└── services/
    ├── api_service.dart        # Dio HTTP client (JWT auto-inject)
    └── notification_service.dart  # flutter_local_notifications (Android only)
```

**Frontend:** Flutter 3.x · Riverpod 2 · Dio · Go Router · Freezed · Flutter Secure Storage  
**Backend:** Spring Boot 3.1.5 · Spring Security (JWT) · JPA/Hibernate · MySQL 8

---

## 🚀 Getting Started

### Prerequisites
- Flutter SDK ≥ 3.19
- Java JDK 17+
- MySQL 8.0
- Android SDK (for phone) / Chrome (for web)
- Maven 3.9+

---

## 🗄️ Backend Setup

### 1. Create the Database
```sql
CREATE DATABASE car_ecommerce_mobile_db;
```

### 2. Configure `application.properties`
```
backend/src/main/resources/application.properties
```
```properties
spring.datasource.url=jdbc:mysql://localhost:3306/car_ecommerce_mobile_db
spring.datasource.username=root
spring.datasource.password=YOUR_PASSWORD
server.port=8080
```

### 3. Run the Backend
```bash
cd backend
./mvnw spring-boot:run
```
Backend runs at: `http://localhost:8080`

---

## 📱 Frontend Setup

### 1. Install Dependencies
```bash
cd frontend
flutter pub get
```

### 2. Run on Android Phone (Physical Device)
> ⚠️ Make sure your phone and PC are on the **same WiFi network**.
> Edit `lib/services/api_service.dart` and set `_baseUrl` to your PC's local IP:
```dart
'http://192.168.1.X:8080/api/v1/api'   // replace X with your IP
```
Then run:
```bash
flutter run
```

### 3. Run on Android Emulator
The app auto-detects emulator and uses `10.0.2.2`:
```bash
flutter run
```

### 4. Run on Web (Chrome)
```bash
flutter run -d chrome
```
Web uses `localhost:8080` automatically — no config needed.

---

## 🔑 Demo Credentials

| Role | Username | Password |
|---|---|---|
| Admin | `admin` | `admin123` |

### 💳 Payment Demo Data

**Credit Card:**
| Field | Value |
|---|---|
| Card Number | `4111 1111 1111 1111` |
| Card Holder | `John Doe` |
| Expiry | `12/26` |
| CVV | `123` |

**PayPal:** `demo@paypal.com`

> 💡 Tap the **"Fill Demo Data"** button on the Payment screen to auto-fill instantly.

---

## 🔔 Notifications (Android only)

| Event | Notification |
|---|---|
| Payment confirmed | `✅ Payment Confirmed! Tesla Model S — 89990 TND paid via Credit Card` |
| Order confirmed | `📋 Order Update — Your order has been confirmed` |
| Vehicle preparing | `🔧 Order Update — Your vehicle is being prepared` |
| On the way | `🚚 Order Update — Your vehicle is on the way!` |
| Delivered | `🎉 Order Update — Your vehicle has been delivered!` |
| New listing | `🚗 New Car Listed!` |

---

## 📦 Order Status Flow

```
PENDING → CONFIRMED → PREPARING → ON_THE_WAY → DELIVERED
```
Orders auto-progress through states with matching push notifications.

---

## 🛠️ Android Build Fixes Applied

| Fix | File | Reason |
|---|---|---|
| Core library desugaring | `app/build.gradle.kts` | Required by `flutter_local_notifications` |
| `kotlin.incremental=false` | `gradle.properties` | Fixes cross-drive path error (C: vs D:) |
| `systemProp.file.encoding=UTF-8` | `gradle.properties` | Fixes accent in project path |
| Build output → `C:/RedlineBuild` | `build.gradle.kts` | Fixes `aapt` crash on accented paths |
| Web platform enabled | `web/` folder | `flutter create --platforms=web` |

---

## 📡 API Endpoints

| Method | Endpoint | Description |
|---|---|---|
| POST | `/api/v1/api/auth/login` | Login |
| POST | `/api/v1/api/auth/register` | Register |
| GET | `/api/v1/api/cars` | Get all cars |
| POST | `/api/v1/api/cars/add/{userId}` | Add car listing |
| PUT | `/api/v1/api/cars/update/{carId}` | Update car |
| GET | `/api/v1/api/cart/{userId}` | Get cart |
| POST | `/api/v1/api/cart/add` | Add to cart |
| DELETE | `/api/v1/api/cart/remove/{itemId}` | Remove from cart |
| POST | `/api/v1/api/orders/checkout` | Checkout |
| POST | `/api/v1/api/upload` | Upload image |

---

## 📁 Project Structure

```
Examen_RedlineAuto_ecommerce/
├── frontend/          # Flutter app (Android + Web)
│   ├── lib/
│   ├── android/
│   ├── web/
│   └── pubspec.yaml
├── backend/           # Spring Boot REST API
│   ├── src/
│   └── pom.xml
└── README.md
```

---

## ⚙️ Tech Stack

| Layer | Technology |
|---|---|
| Mobile UI | Flutter 3 + Dart |
| State Management | Riverpod 2 |
| HTTP Client | Dio 5 |
| Navigation | Go Router 14 |
| Local Storage | Flutter Secure Storage |
| Notifications | flutter_local_notifications 17 |
| Code Generation | Freezed + JSON Serializable |
| Backend | Spring Boot 3.1.5 |
| Security | Spring Security + JWT |
| Database | MySQL 8 + JPA/Hibernate |
| Build | Gradle 8.14 + AGP 8.x |

---

<p align="center">Made with ❤️ · Redline Auto © 2025</p>
