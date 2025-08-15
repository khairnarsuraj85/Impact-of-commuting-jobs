// lib/providers/performance_provider.dart
// ignore_for_file: unnecessary_cast

import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:commutingapp/models/performance_model.dart';
import 'package:commutingapp/providers/auth_provider.dart';

class PerformanceProvider with ChangeNotifier {
  final AuthProvider? _auth;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  List<Performance> _performances = [];
  bool _isLoading = false;
  String? _error;

  // Public getters
  List<Performance> get performances => _performances;
  bool get isLoading => _isLoading;
  String? get error => _error;

  PerformanceProvider({required AuthProvider? auth}) : _auth = auth;

  /// Fetches all performance records for the currently authenticated faculty member.
  Future<void> fetchPerformances() async {
    if (_auth?.faculty == null) return;

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final snapshot = await _firestore
          .collection('performances')
          .where('facultyId', isEqualTo: _auth!.faculty!.id)
          .orderBy('date', descending: true)
          .get();

      _performances = snapshot.docs
          .map((doc) => Performance.fromMap(doc.data() as Map<String, dynamic>, doc.id))
          .toList();
    } catch (e) {
      _error = "Failed to fetch performance data: ${e.toString()}";
      if (kDebugMode) {
        print(_error);
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Adds a new performance record to Firestore.
  Future<void> addPerformance({
    required int rating,
    required int fatigue,
    required int stress,
    required double workHours,
    required DateTime date,
    int? missedClasses,
    String? notes,
  }) async {
    if (_auth?.faculty == null) {
      throw Exception("User is not authenticated.");
    }

    final newPerformanceData = {
      'facultyId': _auth!.faculty!.id,
      'rating': rating,
      'fatigue': fatigue,
      'stress': stress,
      'workHours': workHours,
      'date': Timestamp.fromDate(date),
      'missedClasses': missedClasses,
      'notes': notes,
    };

    try {
      final docRef = await _firestore.collection('performances').add(newPerformanceData);
      // Optimistically update the local list.
      final newPerformance = Performance.fromMap(newPerformanceData, docRef.id);
      _performances.insert(0, newPerformance);
      _performances.sort((a, b) => b.date.compareTo(a.date));
      notifyListeners();
    } catch (e) {
      if (kDebugMode) {
        print("Error adding performance: $e");
      }
      throw Exception("Failed to save performance record.");
    }
  }

  /// Updates an existing performance record in Firestore.
  Future<void> updatePerformance({
    required String performanceId,
    required int rating,
    required int fatigue,
    required int stress,
    required double workHours,
    required DateTime date,
    int? missedClasses,
    String? notes,
  }) async {
    if (_auth?.faculty == null) {
      throw Exception("User is not authenticated.");
    }

    final updatedPerformance = Performance(
      id: performanceId,
      facultyId: _auth!.faculty!.id,
      date: date,
      rating: rating,
      fatigue: fatigue,
      stress: stress,
      workHours: workHours,
      missedClasses: missedClasses,
      notes: notes,
    );

    try {
      await _firestore.collection('performances').doc(performanceId).update(updatedPerformance.toMap());
      // Optimistically update the local list.
      final index = _performances.indexWhere((p) => p.id == performanceId);
      if (index != -1) {
        _performances[index] = updatedPerformance;
        _performances.sort((a, b) => b.date.compareTo(a.date));
        notifyListeners();
      }
    } catch (e) {
      if (kDebugMode) {
        print("Error updating performance: $e");
      }
      throw Exception("Failed to update performance record.");
    }
  }

  /// Deletes a performance record from Firestore.
  Future<void> deletePerformance(String performanceId) async {
    try {
      await _firestore.collection('performances').doc(performanceId).delete();
      // Optimistically remove from the local list.
      _performances.removeWhere((p) => p.id == performanceId);
      notifyListeners();
    } catch (e) {
      if (kDebugMode) {
        print("Error deleting performance: $e");
      }
      throw Exception("Failed to delete performance record.");
    }
  }
}