# Project Blueprint

## Overview

This document outlines the architecture, features, and design of the Flutter application, which serves as a mobile client for the B2B Order Management System. It serves as a single source of truth for the project's structure and implementation details.

## Version Control

*   **Git Repository**: The project is version controlled with Git and hosted on GitHub at [https://github.com/kebinbjacob/order_app](https://github.com/kebinbjacob/order_app).

## Style and Design

The application has been redesigned with a modern and professional aesthetic. The design system is centralized in `lib/core/theme_provider.dart` and applied globally.

*   **Color Palette**: A professional teal-based color scheme (`primary: 0xFF008080`, `background: 0xFFE0F2F1`).
*   **Typography**: The `Lato` font from `google_fonts` is used for a clean, readable look.
*   **Component Styling**: Custom styles for input fields, buttons, and app bars create a consistent and polished user interface.

## Implemented Features

### Firebase Authentication
*   **Purpose**: Secure user sign-up, sign-in, and session management using `firebase_auth`.
*   **UI**: The `AuthGate` manages the authentication flow, directing users to a redesigned `SignInScreen` or `SignUpScreen`.

### Product Management with Generative AI
*   **Purpose**: Allows users to manage a product catalog and use generative AI to create product descriptions.
*   **Technology**: Uses `firebase_ai` (Gemini 1.5 Flash) for description generation.
*   **UI**: The `ProductsScreen` displays a real-time list of products. It now features an optimized, server-side search for high performance and includes a dialog for adding new items with a "Generate with AI" button.

### Client Management
*   **Purpose**: Enables users to manage a private list of their business clients.
*   **Data**: Client data is stored and retrieved from the `/users/{userId}/clients` collection in Firestore.
*   **UI**: The `ClientsScreen` displays a list of clients and allows for the addition of new ones.

### Order Management
*   **Purpose**: Allows users to create new orders by selecting a client and adding products. It also provides a history of past orders.
*   **Data**: Order data is stored and retrieved from the `/users/{userId}/orders` collection.
*   **UI**: The `OrdersScreen` displays a list of past orders. The `CreateOrderScreen` provides a comprehensive interface for building a new order, including a search bar to filter products.

## Error Resolution and Final Refinements

*   **Dependency Update Fix**: Resolved an `undefined_identifier` error for the `Content` and `FirebaseVertexAI` classes by adding the `google_generative_ai` import and renaming to `FirebaseGenerativeAI`. This was necessary due to a breaking change in a recent `firebase_ai` package update.
*   **Performance Optimization**: Refactored the product search functionality to be server-side instead of client-side. The `ProductsRepository` now accepts a search term and applies the filter directly to the Firestore query. This significantly improves performance and scalability by minimizing the data downloaded to the client.
*   **Data Model Correction**: Fixed a critical bug in the `Order` data model by properly defining the `LineItem` class, which stabilized the order creation feature.
*   **Ambiguous Import Fix**: Resolved an `ambiguous_import` error in the `OrdersRepository` by using `hide Order` on the `cloud_firestore` import.
*   **UI/UX Enhancements**:
    *   **Consistent Product Search**: Added a search bar to the `CreateOrderScreen` product selection view.
    *   **Client Name Display**: Corrected the `OrdersScreen` to display the human-readable `clientName` instead of the `clientId`.
    *   **Robustness**: Added null checks and improved user feedback throughout the order creation process.

## Current Plan

The application is now stable, performant, and all major features are implemented and error-free. The UI has been redesigned, and the generative AI feature is integrated. The project is ready for further development or testing.