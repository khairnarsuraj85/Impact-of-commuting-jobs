// lib/utils/formatters.dart
import 'package:intl/intl.dart';

class AppFormatters {
  /// Formats a double value into a currency string for Indian Rupees (₹).
  ///
  /// Example: 1250.5 -> "₹1,250.50"
  static String formatCurrency(double amount) {
    final format = NumberFormat.currency(
      locale: 'en_IN',
      symbol: '₹',
      decimalDigits: 2,
    );
    return format.format(amount);
  }

  /// Formats a distance in kilometers with the "km" unit.
  ///
  /// Example: 25.56 -> "25.6 km"
  static String formatDistance(double distanceInKm) {
    return '${distanceInKm.toStringAsFixed(1)} km';
  }

  /// Formats a carbon value in kilograms with the "kg CO₂" unit.
  ///
  /// Example: 3.14 -> "3.1 kg CO₂"
  static String formatCarbon(double carbonInKg) {
    return '${carbonInKg.toStringAsFixed(1)} kg CO₂';
  }
}