// lib/utils/date_utils.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class AppDateUtils {
  /// Converts a string label into a DateTimeRange for filtering.
  static DateTimeRange getDateRangeFromLabel(String label) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    switch (label) {
      case 'Today':
        return DateTimeRange(start: today, end: now);
      case 'Last 7 Days':
        return DateTimeRange(start: now.subtract(const Duration(days: 7)), end: now);
      case 'This Year':
        return DateTimeRange(start: DateTime(now.year, 1, 1), end: now);
      case 'Last 30 Days':
      default:
        return DateTimeRange(start: now.subtract(const Duration(days: 30)), end: now);
    }
  }

  /// Formats a DateTime into a user-friendly, relative "time ago" string.
  static String formatTimeAgo(DateTime date) {
    final duration = DateTime.now().difference(date);

    if (duration.inDays > 7) {
      return DateFormat('d MMM').format(date); // e.g., 15 Jul
    } else if (duration.inDays > 0) {
      return '${duration.inDays}d ago';
    } else if (duration.inHours > 0) {
      return '${duration.inHours}h ago';
    } else if (duration.inMinutes > 0) {
      return '${duration.inMinutes}m ago';
    } else {
      return 'Just now';
    }
  }

  /// A consistent formatter for the "Month Day, Year" format.
  static String yMMMd(DateTime date) {
    return DateFormat.yMMMd().format(date);
  }
}