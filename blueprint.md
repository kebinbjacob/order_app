# Project Blueprint

## Overview

This document outlines the architecture, features, and design of the Flutter application, which serves as a mobile client for the B2B Order Management System. It serves as a single source of truth for the project's structure and implementation details.

## Style and Design

The application has been redesigned with a modern and professional aesthetic, inspired by the provided UI mockups. The new design system is centralized in `lib/core/theme_provider.dart` and applied globally.

*   **Color Palette**:
    *   **Primary Color**: `Color(0xFF008080)` (Dark Teal) - Used for buttons, highlights, and focused borders.
    *   **Accent Color**: `Color(0xFF00A0A0)`
    *   **Background Color**: `Color(0xFFE0F2F1)` (Light Teal) - Used for the main scaffold background.
    *   **Text Color**: `Color(0xFF333333)`
*   **Typography**:
    *   The app now uses the `Lato` font from the `google_fonts` package for a clean and readable look.
    *   Specific text styles (`displayLarge`, `titleLarge`, `bodyMedium`) are defined in the `AppTheme` for consistency.
*   **Component Styling**:
    *   **Input Fields**: White background, no border by default, with a dark teal border on focus.
    *   **Buttons**: `ElevatedButton`s have a dark teal background and white text. `OutlinedButton`s are used for secondary actions.
    *   **AppBar**: Transparent background to blend with the main scaffold background.

## Implemented Features

### Initial Project Setup
*   **Dependencies**: Added `firebase_core`, `cloud_firestore`, `go_router`, `firebase_auth`, `provider`, `google_fonts`, and more to `pubspec.yaml`.
*   **Firebase Configuration**:
    *   Generated `lib/firebase_options.dart` to connect the Flutter app with the Firebase project.
    *   Initialized Firebase in `lib/main.dart`.
*   **Project Structure**:
    *   Established a feature-first, layered architecture.
    *   Created `core`, `data`, and `presentation` directories.

### Firebase Authentication
*   **Purpose**: To provide secure user sign-up, sign-in, and session management.
*   **Implementation**:
    *   Uses the `firebase_auth` package for all authentication operations.
*   **Presentation (UI)**:
    *   **Redesigned UI**: The sign-in and sign-up screens have been completely redesigned to match the new, modern aesthetic.
    *   `lib/presentation/auth/auth_gate.dart`: A widget that acts as the entry point for authentication. It listens to `FirebaseAuth.instance.authStateChanges()` and shows the `DashboardScreen` if the user is logged in, or the newly designed `SignInScreen` otherwise.
    *   `lib/presentation/auth/sign_in_screen.dart`: A screen for existing users to sign in. The layout now perfectly matches the provided mockup, featuring the app logo, new typography, and restyled input fields and buttons. A "Log in as Demo User" button has been added for future functionality.
    *   `lib/presentation/auth/sign_up_screen.dart`: A screen for new users to create an account. The design is consistent with the sign-in screen, providing a seamless and intuitive user experience.

### Product Management Feature with Generative AI
*   **Purpose**: Allows vendors to view and add products to their catalog, with AI-powered assistance for generating product descriptions.
*   **Data Model**:
    *   `lib/data/models/product.dart`: Defines the `Product` class, now including a `description` field.
*   **Repository**:
    *   `lib/data/repositories/products_repository.dart`: Handles all Firestore interactions for the `/users/{userId}/products` collection.
*   **Presentation (UI)**:
    *   `lib/presentation/features/products/products_screen.dart`: Displays a real-time list of products and provides a dialog to add new ones. This screen now includes:
        *   An "Add Product" dialog with a `TextField` for the product description.
        *   A "Generate with AI" button that uses the `firebase_ai` package to generate a product description based on the product's name using the Gemini 1.5 Flash model.
        *   A terms of service dialog that appears before the first use of the generative AI feature, ensuring user consent.
*   **Dependencies**:
    *   Added `firebase_ai`, `url_launcher`, and `shared_preferences` to support the generative AI feature and the terms of service flow.

### Client Management Feature
*   **Purpose**: Allows users to manage a private list of their business clients.
*   **Data Model**:
    *   `lib/data/models/client.dart`: Defines the `Client` class.
*   **Repository**:
    *   `lib/data/repositories/clients_repository.dart`: Manages CRUD operations for the `/users/{userId}/clients` Firestore collection.
*   **Presentation (UI)**:
    *   `lib/presentation/features/clients/clients_screen.dart`: Displays a list of the user's clients and provides a dialog for adding new ones.

### Order Management Feature
*   **Purpose**: Enables users to create new orders by selecting a client and adding products from their catalog. It also provides a history of past orders.
*   **Data Models**:
    *   `lib/data/models/order.dart`: Defines the `Order` and `LineItem` classes.
*   **Repository**:
    *   `lib/data/repositories/orders_repository.dart`: Manages CRUD operations for the `/users/{userId}/orders` collection.
*   **Presentation (UI)**:
    *   `lib/presentation/features/orders/orders_screen.dart`: Displays a history of all orders for the user.
    *   `lib/presentation/features/orders/create_order_screen.dart`: A comprehensive screen for building a new order.

## Current Plan

The application's UI has been successfully redesigned with a new, modern theme. The authentication screens now match the provided mockup, creating a professional and intuitive user experience from the moment the app is launched.

Future enhancements could include:
*   **Dashboard**: Redesign the `DashboardScreen` and other feature screens to align with the new theme.
*   **Demo User**: Implement the "Log in as Demo User" functionality.
*   **Testing**: Add unit, widget, and integration tests to ensure code quality and reliability.
