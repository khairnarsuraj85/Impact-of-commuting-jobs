// lib/screens/auth/login_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
// IMPORTANT: Import FirebaseAuth to catch specific Firebase errors, hiding its AuthProvider.
import 'package:firebase_auth/firebase_auth.dart' hide AuthProvider;

import 'package:commutingapp/providers/auth_provider.dart';
import 'package:commutingapp/widgets/common/app_button.dart';
import 'package:commutingapp/widgets/common/input_field.dart';
import 'package:commutingapp/utils/validators.dart';
import 'package:commutingapp/constants/app_colors.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  /// Attempts to log the user in using the provided credentials.
  Future<void> _loginUser() async {
    // First, validate the form inputs.
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _isLoading = true);

    String errorMessage = 'An unexpected error occurred. Please try again.';

    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      await authProvider.login(
        _emailController.text.trim(),
        _passwordController.text.trim(),
      );

      // After a successful login, the AuthProvider's listener will handle navigation.
      // We don't need to explicitly navigate here if the app is structured to react to auth state changes.
      // If navigation doesn't happen, ensure your AuthProvider listener is working correctly.

    } on FirebaseAuthException catch (e) {
      // Handle specific Firebase authentication errors.
      // e.code will be 'user-not-found', 'wrong-password', 'invalid-credential', etc.
      if (e.message != null) {
        errorMessage = e.message!;
      }
      // You could also use a switch on e.code for custom messages:
      // switch (e.code) {
      //   case 'user-not-found':
      //     errorMessage = 'No user found for that email.';
      //     break;
      //   case 'wrong-password':
      //     errorMessage = 'Wrong password provided.';
      //     break;
      //   default:
      //     errorMessage = 'Invalid credentials. Please check your email and password.';
      // }
    } on AuthException catch (e) {
      // Handle your custom exceptions from the provider.
      errorMessage = e.message;
    } catch (e) {
      // Handle any other generic errors.
      // You can log this error for debugging: print(e);
      // Keep the generic message for the user.
    } finally {
      if (mounted) {
        // Show the error message if login was not successful.
        // Check if the user is authenticated; if so, don't show an error.
        final authProvider = Provider.of<AuthProvider>(context, listen: false);
        if (!authProvider.isAuthenticated) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(errorMessage),
              backgroundColor: AppColors.error,
            ),
          );
        }
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // App logo with Hero animation
                  Hero(
                    tag: 'app-logo',
                    child: Image.asset(
                      'assets/images/logo.png',
                      height: 100,
                      width: 100,
                    ),
                  ),
                  const SizedBox(height: 24),

                  const Text(
                    'Welcome Back',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Sign in to continue',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 16, color: AppColors.lightText),
                  ),
                  const SizedBox(height: 40),

                  // Email Input Field
                  InputField(
                    controller: _emailController,
                    label: 'Email',
                    icon: Icons.email_outlined,
                    keyboardType: TextInputType.emailAddress,
                    validator: Validators.validateEmail,
                  ),
                  const SizedBox(height: 20),

                  // Password Input Field
                  InputField(
                    controller: _passwordController,
                    label: 'Password',
                    icon: Icons.lock_outline,
                    isPassword: true,
                    validator: Validators.validatePassword,
                  ),
                  const SizedBox(height: 30),

                  // Login Button
                  AppButton(
                    text: 'Login',
                    onPressed: _loginUser,
                    isLoading: _isLoading,
                  ),
                  const SizedBox(height: 24),

                  // Navigation to Register Screen
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text("Don't have an account?"),
                      TextButton(
                        onPressed: () =>
                            Navigator.pushNamed(context, '/register'),
                        child: const Text('Sign Up'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // Button to navigate to Admin Dashboard
                  TextButton(
                    onPressed: () {
                      // Note: Ensure the '/admin' route is defined in your app's
                      // main router to point to the AdminDashboard screen.
                      Navigator.pushNamed(context, '/admin/dashboard');
                    },
                    child: const Text(
                      'View Admin Dashboard',
                      style: TextStyle(
                        color: AppColors.primary,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}