import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../presentation/features/orders/create_order_screen.dart';
import '../presentation/features/orders/orders_screen.dart';
import '../presentation/features/auth/login_screen.dart';
import '../presentation/features/home/home_screen.dart';
import '../presentation/features/products/products_screen.dart';
import '../presentation/features/clients/clients_screen.dart';

final router = GoRouter(
  refreshListenable: GoRouterRefreshStream(FirebaseAuth.instance.authStateChanges()),
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const HomeScreen(),
    ),
    GoRoute(
      path: '/products',
      builder: (context, state) => const ProductsScreen(),
    ),
    GoRoute(
      path: '/clients',
      builder: (context, state) => const ClientsScreen(),
    ),
    GoRoute(
      path: '/orders',
      builder: (context, state) => const OrdersScreen(),
    ),
    GoRoute(
      path: '/create-order',
      builder: (context, state) => const CreateOrderScreen(),
    ),
    GoRoute(
      path: '/login',
      builder: (context, state) => const LoginScreen(),
    ),
  ],
  redirect: (context, state) {
    final loggedIn = FirebaseAuth.instance.currentUser != null;
    final isGoingToLogin = state.matchedLocation == '/login';

    // If the user is not logged in and not going to login, redirect to login
    if (!loggedIn && !isGoingToLogin) {
      return '/login';
    }

    // If the user is logged in and going to login, redirect to home
    if (loggedIn && isGoingToLogin) {
      return '/';
    }

    return null; // No redirect needed
  },
);

// Helper class to convert a Stream to a Listenable for GoRouter
class GoRouterRefreshStream extends ChangeNotifier {
  GoRouterRefreshStream(Stream<dynamic> stream) {
    notifyListeners();
    _subscription = stream.asBroadcastStream().listen((_) => notifyListeners());
  }

  late final StreamSubscription<dynamic> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
