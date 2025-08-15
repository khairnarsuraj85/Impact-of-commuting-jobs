// lib/models/performance_model.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class Performance {
  final String id;
  final String facultyId;
  final DateTime date;
  /// Self-assessed performance rating, on a scale of 1 to 5.
  final int rating;
  /// Self-assessed fatigue level, on a scale of 1 (low) to 5 (high).
  final int fatigue;
  /// Self-assessed stress level, on a scale of 1 (low) to 5 (high).
  final int stress;
  final double workHours;
  final int? missedClasses;
  final String? notes;

  Performance({
    required this.id,
    required this.facultyId,
    required this.date,
    required this.rating,
    required this.fatigue,
    required this.stress,
    required this.workHours,
    this.missedClasses,
    this.notes,
  });

  /// Creates a Performance instance from a Firestore document.
  factory Performance.fromMap(Map<String, dynamic> data, String id) {
    return Performance(
      id: id,
      facultyId: data['facultyId'] ?? '',
      date: (data['date'] as Timestamp).toDate(),
      rating: data['rating'] ?? 3,
      fatigue: data['fatigue'] ?? 3,
      stress: data['stress'] ?? 3,
      workHours: (data['workHours'] ?? 0.0).toDouble(),
      missedClasses: data['missedClasses'],
      notes: data['notes'],
    );
  }

  /// Converts the Performance instance to a map for Firestore storage.
  Map<String, dynamic> toMap() {
    return {
      'facultyId': facultyId,
      'date': Timestamp.fromDate(date),
      'rating': rating,
      'fatigue': fatigue,
      'stress': stress,
      'workHours': workHours,
      if (missedClasses != null) 'missedClasses': missedClasses,
      if (notes != null && notes!.isNotEmpty) 'notes': notes,
    };
  }

  /// Formats the date as 'MMM dd, yyyy'.
  String get formattedDate {
    return DateFormat('MMM dd, yyyy').format(date);
  }

  /// Calculates a composite performance score from 0-100.
  ///
  /// The score is calculated based on:
  /// - Base score from performance rating.
  /// - Penalties for high fatigue and stress.
  /// - A small bonus for overtime work hours.
  double get performanceScore {
    // Rating (1-5) is converted to a 20-100 scale.
    final baseScore = (rating * 20).toDouble();
    // Penalties are applied for fatigue and stress.
    final fatiguePenalty = (fatigue * 2).toDouble();
    final stressPenalty = (stress * 2).toDouble();
    // A small bonus is added for hours worked beyond the standard 8.
    final hoursBonus = workHours > 8 ? (workHours - 8) * 2 : 0.0;

    // The final score is clamped between 0 and 100.
    return (baseScore - fatiguePenalty - stressPenalty + hoursBonus)
        .clamp(0.0, 100.0);
  }

  /// Determines the performance category based on the calculated score.
  String get performanceCategory {
    final score = performanceScore;
    if (score >= 85) return 'Excellent';
    if (score >= 70) return 'Good';
    if (score >= 50) return 'Average';
    return 'Needs Improvement';
  }

  /// Returns a color corresponding to the performance category for UI elements.
  Color get performanceColor {
    final score = performanceScore;
    if (score >= 85) return Colors.green;
    if (score >= 70) return Colors.lightGreen;
    if (score >= 50) return Colors.orange;
    return Colors.red;
  }
  
  /// Creates a copy of the instance with optional new values.
  Performance copyWith({
    String? id,
    String? facultyId,
    DateTime? date,
    int? rating,
    int? fatigue,
    int? stress,
    double? workHours,
    int? missedClasses,
    String? notes,
  }) {
    return Performance(
      id: id ?? this.id,
      facultyId: facultyId ?? this.facultyId,
      date: date ?? this.date,
      rating: rating ?? this.rating,
      fatigue: fatigue ?? this.fatigue,
      stress: stress ?? this.stress,
      workHours: workHours ?? this.workHours,
      missedClasses: missedClasses ?? this.missedClasses,
      notes: notes ?? this.notes,
    );
  }
}