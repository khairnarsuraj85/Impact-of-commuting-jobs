// lib/main.dart
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';

// IMPORTANT: Add this import for the generated Firebase options
import 'package:commutingapp/firebase_options.dart'; 

import 'package:commutingapp/constants/app_colors.dart';
import 'package:commutingapp/navigation/app_router.dart';
import 'package:commutingapp/providers/auth_provider.dart';
import 'package:commutingapp/providers/commute_provider.dart';
import 'package:commutingapp/providers/performance_provider.dart';
import 'package:commutingapp/providers/admin_provider.dart';
import 'package:commutingapp/providers/reminder_provider.dart';
import 'package:commutingapp/screens/faculty/dashboard_screen.dart';
import 'package:commutingapp/screens/shared/splash_screen.dart';
import 'package:commutingapp/screens/auth/login_screen.dart';
import 'package:commutingapp/screens/admin/admin_dashboard.dart';

void main() async {
  // Ensure Flutter bindings are initialized for async operations.
  WidgetsFlutterBinding.ensureInitialized();
  
  // UPDATED: Initialize Firebase with platform-specific options.
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(
    // Use MultiProvider to provide multiple objects to the widget tree.
    MultiProvider(
      providers: [
        // Provides authentication state and logic.
        ChangeNotifierProvider(create: (_) => AuthProvider()..initialize()),
        // CommuteProvider depends on AuthProvider to get the current user.
        ChangeNotifierProxyProvider<AuthProvider, CommuteProvider>(
          create: (_) => CommuteProvider(auth: null),
          update: (_, auth, previousCommuteProvider) =>
              CommuteProvider(auth: auth),
        ),
        // PerformanceProvider also depends on AuthProvider.
        ChangeNotifierProxyProvider<AuthProvider, PerformanceProvider>(
          create: (_) => PerformanceProvider(auth: null),
          update: (_, auth, previousPerformanceProvider) =>
              PerformanceProvider(auth: auth),
        ),
        // AdminProvider is independent but can be a proxy if needed.
        ChangeNotifierProvider(create: (_) => AdminProvider()),
        // ReminderProvider is independent.
        ChangeNotifierProvider(create: (_) => ReminderProvider()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CommutingApp',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        scaffoldBackgroundColor: AppColors.background,
        fontFamily: 'Roboto',
        appBarTheme: const AppBarTheme(
          elevation: 0,
          backgroundColor: AppColors.primary,
          iconTheme: IconThemeData(color: Colors.white),
          titleTextStyle: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: AppColors.lightText),
          ),
          filled: true,
          fillColor: Colors.white,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10)),
          ),
        ),
        cardTheme: CardTheme(
          elevation: 3,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
        ),
      ),
      debugShowCheckedModeBanner: false,
      // Use a Consumer to determine the home screen based on auth state.
      home: Consumer<AuthProvider>(
        builder: (context, auth, _) {
          if (auth.isLoading) {
            return const SplashScreen();
          } else if (auth.isAuthenticated) {
            return auth.isAdmin ? const AdminDashboard() : const FacultyDashboard();
          } else {
            return const LoginScreen();
          }
        },
      ),
      // The AppRouter handles all other named routes for navigation.
      onGenerateRoute: AppRouter.generateRoute,
    );
  }
}