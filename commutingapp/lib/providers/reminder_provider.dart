// lib/providers/reminder_provider.dart
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart' show TimeOfDay;

//import 'package.flutter/material.dart';
import 'package:commutingapp/models/reminder_model.dart';
// import 'package:commutingapp/services/notification_service.dart'; // To be created later
// import 'package:commutingapp/services/storage_service.dart'; // To be created later

class ReminderProvider with ChangeNotifier {
  // final NotificationService _notificationService = NotificationService();
  // final StorageService _storageService = StorageService();

  List<Reminder> _reminders = [];
  bool _isLoading = false;

  /// Public getter for the list of reminders.
  List<Reminder> get reminders => _reminders;
  bool get isLoading => _isLoading;

  ReminderProvider() {
    // Load reminders when the provider is first created.
    loadReminders();
  }

  /// Loads reminders from local storage.
  Future<void> loadReminders() async {
    _isLoading = true;
    notifyListeners();

    // --- Placeholder Logic ---
    // In a real app, you would load this from a local database or shared_preferences.
    // final savedReminders = await _storageService.getReminders();
    // _reminders = savedReminders;
    _reminders = [
      Reminder(
        id: '1',
        title: 'Log Morning Commute',
        type: ReminderType.commute,
        time: const TimeOfDay(hour: 10, minute: 0),
        days: [1, 2, 3, 4, 5], // Weekdays
        isEnabled: true,
      ),
       Reminder(
        id: '2',
        title: 'Log Evening Performance',
        type: ReminderType.performance,
        time: const TimeOfDay(hour: 18, minute: 30),
        days: [1, 2, 3, 4, 5], // Weekdays
        isEnabled: false,
      ),
    ];
    // --- End Placeholder ---

    _isLoading = false;
    notifyListeners();
  }

  /// Adds a new reminder and schedules a notification.
  Future<void> addReminder(Reminder newReminder) async {
    _reminders.add(newReminder);
    // await _storageService.saveReminders(_reminders);
    // await _notificationService.scheduleWeeklyReminder(newReminder);
    notifyListeners();
  }

  /// Updates an existing reminder and reschedules its notification.
  Future<void> updateReminder(Reminder updatedReminder) async {
    final index = _reminders.indexWhere((r) => r.id == updatedReminder.id);
    if (index != -1) {
      _reminders[index] = updatedReminder;
      // await _storageService.saveReminders(_reminders);
      // First, cancel the old notification.
      // await _notificationService.cancelReminder(updatedReminder.id);
      // Then, schedule the new one if it's enabled.
      // if (updatedReminder.isEnabled) {
      //   await _notificationService.scheduleWeeklyReminder(updatedReminder);
      // }
      notifyListeners();
    }
  }

  /// Deletes a reminder and cancels its notification.
  Future<void> deleteReminder(String reminderId) async {
    _reminders.removeWhere((r) => r.id == reminderId);
    // await _storageService.saveReminders(_reminders);
    // await _notificationService.cancelReminder(reminderId);
    notifyListeners();
  }
}