// lib/models/commute_model.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class Commute {
  final String id;
  final String facultyId;
  final DateTime date;
  final String startLocation;
  final String endLocation;
  final String mode;
  /// Distance of the commute in kilometers (km).
  final double distance;
  /// Carbon footprint generated in kilograms (kg) of CO₂.
  final double carbonFootprint;
  /// Cost of the commute in Indian Rupees (₹).
  final double cost;
  final String? notes;

  Commute({
    required this.id,
    required this.facultyId,
    required this.date,
    required this.startLocation,
    required this.endLocation,
    required this.mode,
    required this.distance,
    required this.carbonFootprint,
    required this.cost,
    this.notes,
  });

  /// Creates a Commute instance from a Firestore document.
  factory Commute.fromMap(Map<String, dynamic> data, String id) {
    return Commute(
      id: id,
      facultyId: data['facultyId'] ?? '',
      date: (data['date'] as Timestamp).toDate(),
      startLocation: data['startLocation'] ?? '',
      endLocation: data['endLocation'] ?? '',
      mode: data['mode'] ?? 'Car',
      distance: (data['distance'] ?? 0.0).toDouble(),
      carbonFootprint: (data['carbonFootprint'] ?? 0.0).toDouble(),
      cost: (data['cost'] ?? 0.0).toDouble(),
      notes: data['notes'],
    );
  }

  /// Converts the Commute instance to a map for Firestore storage.
  Map<String, dynamic> toMap() {
    return {
      'facultyId': facultyId,
      'date': Timestamp.fromDate(date),
      'startLocation': startLocation,
      'endLocation': endLocation,
      'mode': mode,
      'distance': distance,
      'carbonFootprint': carbonFootprint,
      'cost': cost,
      if (notes != null && notes!.isNotEmpty) 'notes': notes,
    };
  }

  //- Getters for formatted strings -//

  /// Formats the date as 'MMM dd, yyyy'.
  String get formattedDate {
    return DateFormat('MMM dd, yyyy').format(date);
  }

  /// Formats the time as 'hh:mm a'.
  String get formattedTime {
    return DateFormat('hh:mm a').format(date);
  }

  /// Returns the distance as a formatted string, e.g., "10.5 km".
  String get distanceString {
    return '${distance.toStringAsFixed(1)} km';
  }

  /// Returns the carbon footprint as a formatted string, e.g., "2.1 kg CO₂".
  String get carbonFootprintString {
    return '${carbonFootprint.toStringAsFixed(1)} kg CO₂';
  }

  /// Returns the cost as a formatted string, e.g., "₹150.00".
  String get costString {
    return '₹${cost.toStringAsFixed(2)}';
  }

  //- Helper methods for UI -//

  /// Returns the appropriate icon based on the transport mode.
  IconData get modeIcon {
    switch (mode.toLowerCase()) {
      case 'car':
        return Icons.directions_car;
      case 'bus':
        return Icons.directions_bus;
      case 'bike':
        return Icons.pedal_bike;
      case 'walk':
        return Icons.directions_walk;
      case 'train':
        return Icons.train;
      default:
        return Icons.help_outline;
    }
  }

  /// Returns a color associated with the transport mode for UI consistency.
  Color get modeColor {
    switch (mode.toLowerCase()) {
      case 'car':
        return Colors.red;
      case 'bus':
        return Colors.orange;
      case 'bike':
        return Colors.green;
      case 'walk':
        return Colors.blue;
      case 'train':
        return Colors.purple;
      default:
        return Colors.grey;
    }
  }

  /// Creates a copy of the instance with optional new values.
  Commute copyWith({
    String? id,
    String? facultyId,
    DateTime? date,
    String? startLocation,
    String? endLocation,
    String? mode,
    double? distance,
    double? carbonFootprint,
    double? cost,
    String? notes,
  }) {
    return Commute(
      id: id ?? this.id,
      facultyId: facultyId ?? this.facultyId,
      date: date ?? this.date,
      startLocation: startLocation ?? this.startLocation,
      endLocation: endLocation ?? this.endLocation,
      mode: mode ?? this.mode,
      distance: distance ?? this.distance,
      carbonFootprint: carbonFootprint ?? this.carbonFootprint,
      cost: cost ?? this.cost,
      notes: notes ?? this.notes,
    );
  }
}