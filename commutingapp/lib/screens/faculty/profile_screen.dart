// lib/screens/faculty/profile_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:commutingapp/providers/auth_provider.dart';
import 'package:commutingapp/models/faculty_model.dart';
import 'package:commutingapp/constants/app_colors.dart';
import 'package:commutingapp/utils/validators.dart';
import 'package:commutingapp/widgets/common/app_button.dart';
import 'package:commutingapp/widgets/common/input_field.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _departmentController = TextEditingController();
  final _roleController = TextEditingController();
  final _emailController = TextEditingController();

  final _passwordFormKey = GlobalKey<FormState>();
  final _currentPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _isEditingProfile = false;
  bool _isEditingPassword = false;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadProfileData();
  }

  @override
  void dispose() {
    // Dispose all text controllers
    _nameController.dispose();
    _departmentController.dispose();
    _roleController.dispose();
    _emailController.dispose();
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  /// Loads faculty data from the AuthProvider into the text controllers.
  void _loadProfileData() {
    final faculty = Provider.of<AuthProvider>(context, listen: false).faculty;
    if (faculty != null) {
      _nameController.text = faculty.name;
      _departmentController.text = faculty.department;
      _roleController.text = faculty.role;
      _emailController.text = faculty.email;
    }
  }

  /// Toggles the view to the profile editing form.
  void _setEditingProfile(bool isEditing) {
    setState(() {
      _isEditingProfile = isEditing;
      _isEditingPassword = false; // Ensure only one form is active
      if (!isEditing) {
        _loadProfileData(); // Reset form fields on cancel
      }
    });
  }

  /// Toggles the view to the password change form.
  void _setEditingPassword(bool isEditing) {
    setState(() {
      _isEditingPassword = isEditing;
      _isEditingProfile = false; // Ensure only one form is active
      if (!isEditing) {
        // Clear password fields on cancel
        _currentPasswordController.clear();
        _newPasswordController.clear();
        _confirmPasswordController.clear();
      }
    });
  }

  /// Saves the updated profile information.
  Future<void> _saveProfileChanges() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      await authProvider.updateProfile(
        name: _nameController.text,
        department: _departmentController.text,
        role: _roleController.text,
      );
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile updated successfully')),
      );
      _setEditingProfile(false);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error updating profile: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  /// Updates the user's password.
  Future<void> _updatePassword() async {
    if (!_passwordFormKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      await authProvider.changePassword(
        currentPassword: _currentPasswordController.text,
        newPassword: _newPasswordController.text,
      );
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Password updated successfully')),
      );
      _setEditingPassword(false);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error updating password: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  /// Logs the user out after confirmation.
  Future<void> _logout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirm Logout'),
        content: const Text('Are you sure you want to log out?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Logout', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await Provider.of<AuthProvider>(context, listen: false).logout();
      // Navigate to login screen and remove all previous routes.
      Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final faculty = authProvider.faculty;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        actions: [
          if (!_isEditingProfile && !_isEditingPassword)
            IconButton(
              icon: const Icon(Icons.edit),
              onPressed: () => _setEditingProfile(true),
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : Column(
                children: [
                  // Conditionally build the view based on the current mode.
                  if (_isEditingProfile)
                    _buildEditProfileForm()
                  else if (_isEditingPassword)
                    _buildChangePasswordForm()
                  else
                    _buildProfileView(faculty, authProvider.isAdmin),
                ],
              ),
      ),
    );
  }

  /// Builds the main profile view with user information.
  Widget _buildProfileView(Faculty? faculty, bool isAdmin) {
    if (faculty == null) {
      return const Center(child: Text("Could not load profile."));
    }
    return Column(
      children: [
        const CircleAvatar(
          radius: 50,
          backgroundColor: AppColors.primary,
          child: Icon(Icons.person, size: 50, color: Colors.white),
        ),
        const SizedBox(height: 16),
        Text(faculty.name, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Text(faculty.role, style: const TextStyle(fontSize: 18, color: AppColors.lightText)),
        const SizedBox(height: 24),
        _buildInfoTile(Icons.email, 'Email', faculty.email),
        _buildInfoTile(Icons.work, 'Department', faculty.department),
        _buildInfoTile(Icons.badge, 'Member Since', faculty.formattedJoinDate),
        const SizedBox(height: 24),
        AppButton(
          text: 'Change Password',
          onPressed: () => _setEditingPassword(true),
          outlined: true,
        ),
        const SizedBox(height: 16),
        if (isAdmin) ...[
          AppButton(
            text: 'Admin Dashboard',
            onPressed: () => Navigator.pushNamed(context, '/admin/dashboard'),
            icon: Icons.admin_panel_settings,
          ),
          const SizedBox(height: 16),
        ],
        AppButton(
          text: 'Logout',
          onPressed: _logout,
          backgroundColor: AppColors.error.withOpacity(0.1),
          textColor: AppColors.error,
          icon: Icons.logout,
        ),
      ],
    );
  }

  /// Builds the form for editing profile information.
  Widget _buildEditProfileForm() {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Edit Profile', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 20),
          InputField(controller: _nameController, label: "Full Name", icon: Icons.person, validator: (v) => Validators.validateRequired(v, 'Name is required')),
          const SizedBox(height: 20),
          InputField(controller: _departmentController, label: "Department", icon: Icons.work, validator: (v) => Validators.validateRequired(v, 'Department is required')),
          const SizedBox(height: 20),
          InputField(controller: _roleController, label: "Role/Designation", icon: Icons.badge, validator: (v) => Validators.validateRequired(v, 'Role is required')),
          const SizedBox(height: 20),
          InputField(controller: _emailController, label: "Email", icon: Icons.email, readOnly: true),
          const SizedBox(height: 30),
          Row(
            children: [
              Expanded(child: OutlinedButton(onPressed: () => _setEditingProfile(false), child: const Text('Cancel'))),
              const SizedBox(width: 16),
              Expanded(child: AppButton(text: 'Save Changes', onPressed: _saveProfileChanges)),
            ],
          ),
        ],
      ),
    );
  }

  /// Builds the form for changing the user's password.
  Widget _buildChangePasswordForm() {
    return Form(
      key: _passwordFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Change Password', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 20),
          InputField(controller: _currentPasswordController, label: "Current Password", icon: Icons.lock_outline, isPassword: true, validator: Validators.validatePassword),
          const SizedBox(height: 20),
          InputField(controller: _newPasswordController, label: "New Password", icon: Icons.lock, isPassword: true, validator: Validators.validatePassword),
          const SizedBox(height: 20),
          InputField(
            controller: _confirmPasswordController,
            label: "Confirm New Password",
            icon: Icons.lock_reset,
            isPassword: true,
            validator: (value) {
              if (value != _newPasswordController.text) return 'Passwords do not match';
              return Validators.validatePassword(value);
            },
          ),
          const SizedBox(height: 30),
          Row(
            children: [
              Expanded(child: OutlinedButton(onPressed: () => _setEditingPassword(false), child: const Text('Cancel'))),
              const SizedBox(width: 16),
              Expanded(child: AppButton(text: 'Update Password', onPressed: _updatePassword)),
            ],
          ),
        ],
      ),
    );
  }

  /// A reusable widget for displaying a piece of profile information.
  Widget _buildInfoTile(IconData icon, String title, String value) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            Icon(icon, color: AppColors.primary),
            const SizedBox(width: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(color: AppColors.lightText)),
                const SizedBox(height: 4),
                Text(value, style: const TextStyle(fontSize: 16)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}