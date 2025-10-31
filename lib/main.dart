import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'core/theme_provider.dart';
import 'firebase_options.dart';
import 'presentation/auth/auth_gate.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(
    ChangeNotifierProvider(
      create: (context) => ThemeProvider(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'B2B Order Manager',
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.lightTheme, // Forcing light theme
      themeMode: Provider.of<ThemeProvider>(context).themeMode,
      home: const AuthGate(),
      debugShowCheckedModeBanner: false,
    );
  }
}
