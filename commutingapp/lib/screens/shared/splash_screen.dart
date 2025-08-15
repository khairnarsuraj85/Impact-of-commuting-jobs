// lib/screens/shared/splash_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:commutingapp/providers/auth_provider.dart';
import 'package:commutingapp/constants/app_colors.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _initializeApp();
  }

  /// Initializes the app and navigates to the appropriate screen.
  Future<void> _initializeApp() async {
    // Artificial delay to ensure the splash screen is visible for branding.
    await Future.delayed(const Duration(seconds: 2));

    if (mounted) {
      // Initialize the authentication provider to check login status.
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      await authProvider.initialize();

      // Determine the navigation route based on authentication and admin status.
      final String route = authProvider.isAuthenticated
          ? (authProvider.isAdmin ? '/admin/dashboard' : '/faculty/dashboard')
          : '/login';
      
      // Navigate to the determined route, replacing the splash screen.
      Navigator.pushReplacementNamed(context, route);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // App logo with a Hero tag for smooth animation.
            Hero(
              tag: 'app-logo',
              child: Image.asset(
                'assets/images/logo.png', // Ensure this asset exists
                width: 120,
                height: 120,
              ),
            ),
            const SizedBox(height: 24),
            // App name text.
            const Text(
              'CommutingApp',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                letterSpacing: 1.5,
              ),
            ),
            const SizedBox(height: 10),
            // App tagline.
            const Text(
              'Tracking Commute Impact',
              style: TextStyle(
                fontSize: 16,
                color: Colors.white70,
              ),
            ),
            const SizedBox(height: 50),
            // Loading indicator.
            const CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const Padding(
        padding: EdgeInsets.all(16.0),
        child: Text(
          '© 2025 CommutingApp | v1.0.0',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Colors.white70,
            fontSize: 12,
          ),
        ),
      ),
    );
  }
}