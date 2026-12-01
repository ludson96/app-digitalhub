# 🛍️ DigitalHub — Mobile & Web App

[![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B.svg?style=for-the-badge&logo=flutter&logoColor=white)](https://flutter.dev/)
[![Dart](https://img.shields.io/badge/Dart-3.10.7-0175C2.svg?style=for-the-badge&logo=dart&logoColor=white)](https://dart.dev/)
[![Riverpod](https://img.shields.io/badge/Riverpod-2.6.1-00A8E8.svg?style=for-the-badge&logo=riverpod&logoColor=white)](https://riverpod.dev/)
[![Dio](https://img.shields.io/badge/Dio-5.7.0-FF6F00.svg?style=for-the-badge)](https://pub.dev/packages/dio)
[![GoRouter](https://img.shields.io/badge/GoRouter-14.6.2-4CAF50.svg?style=for-the-badge)](https://pub.dev/packages/go_router)

> 🇧🇷 [**Português**](README.md) | 🇺🇸 **English Version**

Cross-platform application (Mobile and Web) built with **Flutter** for **DigitalHub**, an e-commerce platform focused on selling digital products, PIX payments, and instant file delivery.

## 📌 Quick Navigation

- [📝 About the Project](#-about-the-project)
- [🖼️ Preview](#️-preview)
- [🌐 Application Deploy / Live Demo](#-application-deploy--live-demo)
- [⚡ API Endpoints](#-api-endpoints)
- [✨ Features](#-features)
- [🛠️ Technologies & Tools Used](#️-technologies--tools-used)
- [🏛️ Solution Architecture](#️-solution-architecture)
- [📁 Repository Structure](#-repository-structure)
- [💡 Technical Decisions](#-technical-decisions)
- [🚀 How to Run the Project](#-how-to-run-the-project)

## 📝 About the Project

**DigitalHub App** is the client interface (Android, iOS, and Web) for the DigitalHub platform. It allows users to browse a catalog of digital products, filter by categories, add items to their cart, complete checkout with real-time **PIX QR Code** generation, and download purchased files directly to their device.

The project is structured following **Clean Architecture** principles combined with a **Feature-First** organization, ensuring low coupling, high testability, and maintainability.

## 🖼️ Preview

### Mobile Version

<img src="images/preview-mobile.gif" alt="Mobile App Demo" width="300"/>

### Web Version

> Web version repository: [teste-tecnico-juntosefaz](https://github.com/ludson96/teste-tecnico-juntosefaz)

<img src="images/preview-web.gif" alt="Web App Demo" />

## 🌐 Application Deploy / Live Demo

Access the application in production:
👉 **[DigitalHub](https://github.com/ludson96/app-digitalhub)** *(Set your deployment URL here if hosted)*

## ⚡ API Endpoints

The app consumes a RESTful API (configured by default at `http://localhost:3333/api` for Web/Desktop and `http://10.0.2.2:3333/api` for Android Emulator) through the endpoints mapped in `lib/core/network/api_endpoints.dart`:

| Module | Method | Endpoint | Description |
| :--- | :--- | :--- | :--- |
| **Auth** | `POST` | `/auth/register` | Register a new user |
| **Auth** | `POST` | `/auth/login` | Authenticate and issue JWT token |
| **Auth** | `GET` | `/auth/me` | Retrieve authenticated user profile |
| **Categories** | `GET` | `/categories` | List product categories |
| **Products** | `GET` | `/products` | List digital products catalog |
| **Products** | `GET` | `/products/{slug}` | Get product details by slug |
| **Cart** | `GET` | `/cart` | Retrieve current cart items |
| **Cart** | `POST` | `/cart/items` | Add a product to the cart |
| **Cart** | `DELETE` | `/cart/items/{id}` | Remove an item from the cart |
| **Orders** | `POST` | `/orders/checkout` | Create an order from the cart |
| **Orders** | `GET` | `/orders` | List user order history |
| **Orders** | `GET` | `/orders/{id}` | Get specific order details |
| **Payments** | `POST` | `/payments` | Initiate payment (generates PIX data/QR Code) |
| **Payments** | `GET` | `/payments/order/{orderId}/status` | Check payment status |
| **Downloads** | `GET` | `/downloads/my-products` | List purchased digital products |
| **Downloads** | `GET` | `/downloads/{productId}` | Download the digital product file |

## ✨ Features

- **Secure Authentication:** Registration, login, and session persistence with JWT tokens stored encrypted via `flutter_secure_storage`.
- **Catalog & Search:** Browse digital products with category filtering and detailed views by `slug`.
- **Shopping Cart:** Add, list, and remove items synchronized with the backend API.
- **Checkout & PIX Payment:** Order completion with dynamic PIX QR Code generation (`qr_flutter`) and real-time payment status tracking.
- **Downloads Library:** Access purchased products with local file download and native file opening (`path_provider` and `open_filex`).
- **Order History & Admin:** Track past orders and access an integrated admin panel.
- **Cross-Platform:** Native support for Mobile (Android/iOS) and Web with responsive layout.

## 🛠️ Technologies & Tools Used

| Layer / Purpose | Technology | Description |
| :--- | :--- | :--- |
| **Main Language** | **Dart 3.10.7** | Strong typing, null safety, and modern language features |
| **UI Framework** | **Flutter (Material 3)** | Cross-platform native UI development (Mobile & Web) |
| **State Management & DI** | **Flutter Riverpod 2.6.1** | Reactive, compile-safe state management and dependency injection |
| **HTTP Client** | **Dio 5.7.0** | HTTP client with interceptors (`AuthInterceptor`) and timeout handling |
| **Routing** | **GoRouter 14.6.2** | Declarative navigation with named routes and deep linking |
| **Secure Storage** | **Flutter Secure Storage 9.2.2** | Encrypted storage for JWT tokens and sensitive data |
| **PIX Payment** | **QR Flutter 4.1.0** | Native PIX QR Code rendering in the UI |
| **Files & Downloads** | **Path Provider 2.1.5 & Open Filex 4.7.0** | Local directory resolution and native file opening |
| **Formatting & I18n** | **Intl 0.19.0** | Currency (BRL) and date formatting |
| **Icons** | **Lucide Icons Flutter 4.0.5** | Modern and consistent icon set |
| **Testing & Linting** | **Flutter Test & Flutter Lints 6.0.0** | Unit/widget tests and strict static analysis |

## 🏛️ Solution Architecture

The app follows a **Feature-First** architecture combined with **Clean Architecture**, clearly separating responsibilities between `core` (shared infrastructure) and `features` (isolated business domains split into `data`, `domain`, and `presentation` layers).

```mermaid
flowchart TB
    subgraph UI["🎨 Presentation Layer (Widgets & Riverpod Providers)"]
        A["Auth / Catalog / Cart"]
        B["Checkout (PIX) / Orders / Downloads / Admin"]
    end

    subgraph DOMAIN["🧠 Domain Layer"]
        C["Entities & Use Cases / Repository Interfaces"]
    end

    subgraph DATA["💾 Data Layer"]
        D["Repository Impl & DataSources (Models/DTOs)"]
    end

    subgraph CORE["⚙️ Core Infrastructure"]
        E["GoRouter (Navigation)"]
        F["DioClient + AuthInterceptor"]
        G["SecureStorageService"]
        H["Exceptions & Failures"]
    end

    API[("🌐 DigitalHub REST API\n(localhost:3333 / 10.0.2.2:3333)")]

    UI --> DOMAIN
    UI --> E
    DOMAIN --> DATA
    DATA --> F
    F --> G
    F --> H
    F <-->|"HTTP / JSON + JWT"| API
```

## 📁 Repository Structure

```text
app-digitalhub/
├── images/                         # Demo GIFs (mobile and web)
├── lib/
│   ├── core/                       # Shared infrastructure
│   │   ├── config/                 # Environment config and base URL (AppConfig)
│   │   ├── constants/              # Color palette and global constants
│   │   ├── errors/                 # Exception and failure handling
│   │   ├── network/                # DioClient, AuthInterceptor, and ApiEndpoints
│   │   ├── router/                 # GoRouter route configuration
│   │   ├── storage/                # Secure storage service (JWT)
│   │   ├── theme/                  # Global Material 3 theme
│   │   ├── utils/                  # Formatters (e.g., CurrencyFormatter)
│   │   └── widgets/                # Reusable UI components (buttons, inputs, logo)
│   ├── features/                   # Business modules (data, domain, presentation)
│   │   ├── admin/                  # Admin panel
│   │   ├── auth/                   # Authentication (login, register, session)
│   │   ├── cart/                   # Shopping cart
│   │   ├── catalog/                # Product catalog and details
│   │   ├── checkout/               # Checkout and PIX payment
│   │   ├── downloads/              # Digital product library and downloads
│   │   └── orders/                 # Order history and details
│   ├── app.dart                    # Root application widget
│   └── main.dart                   # Entry point and ProviderScope
├── test/                           # Unit and widget tests
│   ├── unit/                       # Unit tests (e.g., currency_formatter_test.dart)
│   └── widget_test.dart            # Widget tests
├── pubspec.yaml                    # Project dependencies and metadata
└── analysis_options.yaml           # Lint rules (flutter_lints)
```

## 💡 Technical Decisions

- **Feature-First + Clean Architecture:** Organizing code by feature (`auth`, `catalog`, `cart`, `checkout`, `downloads`, `orders`, `admin`) rather than solely by file type improves scalability and enables parallel work on independent modules.
- **Riverpod for State & DI:** `flutter_riverpod` provides compile-time safety, easy isolated provider testing, and automatic lifecycle management without relying on `BuildContext`.
- **Dio with `AuthInterceptor`:** Centralizing JWT Bearer token injection and HTTP error handling in an interceptor eliminates boilerplate across DataSources.
- **Dynamic Base URL Detection (`AppConfig`):** The API URL automatically adapts between Web/Desktop (`localhost:3333`) and Android Emulator (`10.0.2.2:3333`), streamlining local development without manual code changes.

## 🚀 How to Run the Project

### Prerequisites

- **Flutter SDK** (compatible with Dart `^3.10.7`)
- **DigitalHub Backend** running on port `3333`
- Android/iOS emulator, physical device, or browser (Chrome) for Web

### Step-by-step

1. **Clone the repository:**
   ```bash
   git clone https://github.com/ludson96/app-digitalhub.git
   cd app-digitalhub
   ```

2. **Install dependencies:**
   ```bash
   flutter pub get
   ```

3. **Run tests:**
   ```bash
   flutter test
   ```

4. **Start the application:**
   - **Mobile (Android/iOS):**
     ```bash
     flutter run
     ```
   - **Web (Chrome):**
     ```bash
     flutter run -d chrome
     ```

<div align="center">
  Developed by <strong>Ludson Pereira dos Santos</strong> 🚀<br />
  <a href="https://www.linkedin.com/in/ludson96/">LinkedIn</a> • <a href="https://github.com/ludson96">GitHub</a> • <a href="mailto:ludson_ps27@hotmail.com">E-mail</a>
</div>
