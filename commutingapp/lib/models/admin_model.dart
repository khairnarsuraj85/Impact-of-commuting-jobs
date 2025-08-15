// lib/models/admin_model.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:commutingapp/models/faculty_model.dart';

class Admin {
  final String id;
  final String name;
  final String email;
  final DateTime joinDate;
  final List<String> permissions;

  Admin({
    required this.id,
    required this.name,
    required this.email,
    DateTime? joinDate,
    required this.permissions,
  }) : joinDate = joinDate ?? DateTime.now();

  /// Creates an Admin instance from a Firestore document.
  factory Admin.fromMap(Map<String, dynamic> data, String id) {
    return Admin(
      id: id,
      name: data['name'] ?? '',
      email: data['email'] ?? '',
      joinDate: data['joinDate'] != null
          ? (data['joinDate'] as Timestamp).toDate()
          : null,
      permissions: List<String>.from(data['permissions'] ?? []),
    );
  }
  
  /// A factory to create a basic Admin object from a Faculty object.
  factory Admin.fromFaculty(Faculty faculty) {
    return Admin(
      id: faculty.id,
      name: faculty.name,
      email: faculty.email,
      joinDate: faculty.joinDate,
      permissions: ['basic_admin'], // Default permissions
    );
  }


  /// Converts the Admin instance to a map for Firestore storage.
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'email': email,
      'joinDate': Timestamp.fromDate(joinDate),
      'permissions': permissions,
    };
  }

  /// Checks if the admin has a specific permission.
  bool hasPermission(String permission) {
    // An 'admin_all' permission grants access to everything.
    return permissions.contains(permission) ||
           permissions.contains('admin_all');
  }

  /// A static list of all possible permissions in the system.
  static const List<String> allPermissions = [
    'admin_all',
    'manage_faculty',
    'view_reports',
    'generate_reports',
    'edit_system_settings',
  ];

  /// A map providing user-friendly descriptions for each permission.
  static const Map<String, String> permissionDescriptions = {
    'admin_all': 'Full Administrator Access',
    'manage_faculty': 'Can edit and delete faculty accounts',
    'view_reports': 'Can view all analytics and reports',
    'generate_reports': 'Can generate and download new reports',
    'edit_system_settings': 'Can change application-wide settings',
  };
}