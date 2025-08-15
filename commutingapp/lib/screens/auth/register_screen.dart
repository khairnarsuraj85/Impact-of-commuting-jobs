// lib/screens/auth/register_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:commutingapp/providers/auth_provider.dart';
import 'package:commutingapp/widgets/common/app_button.dart';
import 'package:commutingapp/widgets/common/input_field.dart';
import 'package:commutingapp/utils/validators.dart';
import 'package:commutingapp/constants/app_colors.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _departmentController = TextEditingController();
  final _roleController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _departmentController.dispose();
    _roleController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  /// Attempts to register a new user with the provided details.
  Future<void> _registerUser() async {
    // Validate the form inputs.
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _isLoading = true);

    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      await authProvider.register(
        name: _nameController.text.trim(),
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
        department: _departmentController.text.trim(),
        role: _roleController.text.trim(),
      );

      // On successful registration, the AuthProvider's listener will handle navigation.

    } on AuthException catch (e) {
      // Show an error message if registration fails.
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.message),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Account'),
        elevation: 0,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Join the Community',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Enter your details to get started',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16, color: AppColors.lightText),
                ),
                const SizedBox(height: 40),

                // Input Fields for user details
                InputField(controller: _nameController, label: "Full Name", icon: Icons.person_outline, validator: (v) => Validators.validateRequired(v, 'Full Name')),
                const SizedBox(height: 20),
                InputField(controller: _emailController, label: "Email", icon: Icons.email_outlined, keyboardType: TextInputType.emailAddress, validator: Validators.validateEmail),
                const SizedBox(height: 20),
                InputField(controller: _departmentController, label: "Department", icon: Icons.work_outline, validator: (v) => Validators.validateRequired(v, 'Department')),
                const SizedBox(height: 20),
                InputField(controller: _roleController, label: "Role/Designation", icon: Icons.badge_outlined, validator: (v) => Validators.validateRequired(v, 'Role')),
                const SizedBox(height: 20),
                InputField(controller: _passwordController, label: "Password", icon: Icons.lock_outline, isPassword: true, validator: Validators.validatePassword),
                const SizedBox(height: 20),
                InputField(
                  controller: _confirmPasswordController,
                  label: "Confirm Password",
                  icon: Icons.lock_reset,
                  isPassword: true,
                  validator: (value) {
                    if (value != _passwordController.text) return 'Passwords do not match.';
                    return Validators.validatePassword(value);
                  },
                ),
                const SizedBox(height: 30),

                // Register Button
                AppButton(text: 'Sign Up', onPressed: _registerUser, isLoading: _isLoading),
                const SizedBox(height: 24),

                // Navigation to Login Screen
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text("Already have an account?"),
                    TextButton(
                      onPressed: () => Navigator.pop(context), // Go back to the login screen
                      child: const Text('Sign In'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}