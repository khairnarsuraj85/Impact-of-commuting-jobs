// lib/models/faculty_model.dart
import 'package:cloud_firestore/cloud_firestore.dart';
//import 'package:flutter/material.dart';
import 'package:commutingapp/utils/date_utils.dart';

class Faculty {
  final String id;
  final String name;
  final String department;
  final String role;
  final String email;
  final DateTime joinDate;
  final bool isAdmin;

  Faculty({
    required this.id,
    required this.name,
    required this.department,
    required this.role,
    required this.email,
    DateTime? joinDate,
    this.isAdmin = false,
  }) : joinDate = joinDate ?? DateTime.now();

  /// Creates a Faculty instance from a Firestore document.
  factory Faculty.fromMap(Map<String, dynamic> data, String id) {
    return Faculty(
      id: id,
      name: data['name'] ?? '',
      department: data['department'] ?? '',
      role: data['role'] ?? '',
      email: data['email'] ?? '',
      joinDate: data['joinDate'] != null
          ? (data['joinDate'] as Timestamp).toDate()
          : DateTime.now(),
      isAdmin: data['isAdmin'] ?? false,
    );
  }

  /// Converts the Faculty instance to a map for Firestore storage.
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'department': department,
      'role': role,
      'email': email,
      'joinDate': Timestamp.fromDate(joinDate),
      'isAdmin': isAdmin,
    };
  }

  // --- UI Helper Getters ---

  /// Returns the user's initials, e.g., "JS" for "John Smith".
  String get initials {
    final nameParts = name.trim().split(' ');
    if (nameParts.length > 1 && nameParts.last.isNotEmpty) {
      return '${nameParts.first[0]}${nameParts.last[0]}'.toUpperCase();
    } else if (name.isNotEmpty) {
      return name.substring(0, 1).toUpperCase();
    }
    return '?';
  }

  /// Returns the join date formatted as a string, e.g., "Aug 03, 2025".
  String get formattedJoinDate {
     return AppDateUtils.yMMMd(joinDate); // Assumes AppDateUtils is available
  }
  
  /// Creates a copy of the instance with optional new values.
  Faculty copyWith({
    String? id,
    String? name,
    String? department,
    String? role,
    String? email,
    DateTime? joinDate,
    bool? isAdmin,
  }) {
    return Faculty(
      id: id ?? this.id,
      name: name ?? this.name,
      department: department ?? this.department,
      role: role ?? this.role,
      email: email ?? this.email,
      joinDate: joinDate ?? this.joinDate,
      isAdmin: isAdmin ?? this.isAdmin,
    );
  }
}