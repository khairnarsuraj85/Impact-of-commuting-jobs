// lib/providers/auth_provider.dart
import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:commutingapp/models/faculty_model.dart';

/// A custom exception for authentication-related errors.
class AuthException implements Exception {
  final String message;
  AuthException(this.message);

  @override
  String toString() => message;
}

class AuthProvider with ChangeNotifier {
  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Faculty? _faculty;
  bool _isLoading = true;
  bool _isAuthenticated = false;
  bool _isAdmin = false;

  // Public getters
  Faculty? get faculty => _faculty;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _isAuthenticated;
  bool get isAdmin => _isAdmin;

  /// Initializes the provider by setting up an authentication state listener.
  Future<void> initialize() async {
    _firebaseAuth.authStateChanges().listen((User? user) async {
      _isLoading = true;
      notifyListeners();

      if (user == null) {
        _isAuthenticated = false;
        _isAdmin = false;
        _faculty = null;
      } else {
        await _fetchFacultyData(user.uid);
      }

      _isLoading = false;
      notifyListeners();
    });
  }

  /// Fetches faculty data from Firestore and updates the auth state.
  Future<void> _fetchFacultyData(String uid) async {
    try {
      final doc = await _firestore.collection('faculty').doc(uid).get();

      if (doc.exists) {
        _faculty = Faculty.fromMap(doc.data()!, doc.id);
        _isAuthenticated = true;
        _isAdmin = _faculty?.isAdmin ?? false;
      } else {
        // Handle case where user exists in Auth but not in Firestore.
        await logout();
      }
    } catch (e) {
      // If fetching fails, treat the user as logged out.
      _isAuthenticated = false;
      _faculty = null;
      if (kDebugMode) {
        print("Error fetching faculty data: $e");
      }
    }
  }

  /// Logs in a user with email and password.
  Future<void> login(String email, String password) async {
    try {
      await _firebaseAuth.signInWithEmailAndPassword(email: email, password: password);
    } on FirebaseAuthException catch (e) {
      throw AuthException(e.message ?? 'Login failed. Please try again.');
    }
  }

  /// Registers a new faculty member.
  Future<void> register(
      {required String name,
      required String email,
      required String password,
      required String department,
      required String role}) async {
    try {
      // Create user in Firebase Auth
      final credential = await _firebaseAuth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (credential.user != null) {
        // Create faculty document in Firestore
        final newFaculty = Faculty(
          id: credential.user!.uid,
          name: name,
          department: department,
          role: role,
          email: email,
          joinDate: DateTime.now(),
        );
        await _firestore
            .collection('faculty')
            .doc(credential.user!.uid)
            .set(newFaculty.toMap());
      }
    } on FirebaseAuthException catch (e) {
      throw AuthException(e.message ?? 'Registration failed. Please try again.');
    }
  }

  /// Updates the profile for the currently logged-in faculty member.
  Future<void> updateProfile(
      {required String name,
      required String department,
      required String role}) async {
    if (_faculty == null) return;

    try {
      final updatedFaculty = _faculty!.copyWith(
        name: name,
        department: department,
        role: role,
      );
      await _firestore
          .collection('faculty')
          .doc(_faculty!.id)
          .update(updatedFaculty.toMap());

      _faculty = updatedFaculty;
      notifyListeners();
    } catch (e) {
      throw AuthException('Profile update failed. Please try again.');
    }
  }

  /// Changes the password for the currently logged-in user.
  Future<void> changePassword(
      {required String currentPassword, required String newPassword}) async {
    final user = _firebaseAuth.currentUser;
    if (user == null || user.email == null) {
      throw AuthException('No user is currently signed in.');
    }

    try {
      // Re-authenticate the user to confirm their identity.
      final cred = EmailAuthProvider.credential(
          email: user.email!, password: currentPassword);
      await user.reauthenticateWithCredential(cred);

      // If re-authentication is successful, update the password.
      await user.updatePassword(newPassword);
    } on FirebaseAuthException catch (e) {
      throw AuthException(e.message ?? 'Password change failed.');
    }
  }

  /// Logs out the current user.
  Future<void> logout() async {
    await _firebaseAuth.signOut();
    _faculty = null;
    _isAuthenticated = false;
    _isAdmin = false;
    notifyListeners();
  }
}