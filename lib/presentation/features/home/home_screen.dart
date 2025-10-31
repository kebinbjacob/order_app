import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../data/repositories/auth_repository.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text('B2B Order Management'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await AuthRepository().signOut();
            },
          )
        ],
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (user != null)
              Text(
                'Welcome, ${user.email}!',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: () => context.go('/products'),
              child: const Text('Manage Products'),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => context.go('/clients'),
              child: const Text('Manage Clients'),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => context.go('/orders'),
              child: const Text('Manage Orders'),
            ),
          ],
        ),
      ),
    );
  }
}
