// lib/models/reminder_model.dart
import 'package:flutter/material.dart';

/// Enum to define the type of reminder.
enum ReminderType { commute, performance }

class Reminder {
  final String id;
  final String title;
  final ReminderType type;
  final TimeOfDay time;
  final bool isEnabled;
  /// List of days of the week to repeat on (Monday=1, Sunday=7).
  final List<int> days;

  Reminder({
    required this.id,
    required this.title,
    required this.type,
    required this.time,
    this.isEnabled = true,
    required this.days,
  });

  /// Creates a Reminder instance from a map (e.g., from Firestore or local storage).
  factory Reminder.fromMap(Map<String, dynamic> data, String id) {
    return Reminder(
      id: id,
      title: data['title'] ?? '',
      type: ReminderType.values.byName(data['type'] ?? 'commute'),
      // Time is stored as "HH:mm"
      time: TimeOfDay(
        hour: int.tryParse(data['time'].split(':')[0]) ?? 12,
        minute: int.tryParse(data['time'].split(':')[1]) ?? 00,
      ),
      isEnabled: data['isEnabled'] ?? true,
      days: List<int>.from(data['days'] ?? []),
    );
  }

  /// Converts the Reminder instance to a map for storage.
  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'type': type.name,
      // Store time as a simple string "HH:mm" for easy serialization.
      'time': '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}',
      'isEnabled': isEnabled,
      'days': days,
    };
  }
}