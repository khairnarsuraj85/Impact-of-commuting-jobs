// lib/utils/validators.dart
class Validators {
  /// Validates that a field is not empty.
  /// Returns an error message if the value is null or empty, otherwise returns null.
  static String? validateRequired(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required.';
    }
    return null;
  }

  /// Validates that a string is a valid email address.
  /// Returns an error message for invalid formats, otherwise returns null.
  static String? validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Email is required.';
    }
    // Regular expression for basic email format validation.
    final emailRegex = RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$');
    if (!emailRegex.hasMatch(value)) {
      return 'Please enter a valid email address.';
    }
    return null;
  }

  /// Validates that a password meets the minimum security requirements.
  /// Returns an error message if requirements are not met, otherwise returns null.
  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password is required.';
    }
    if (value.length < 6) {
      return 'Password must be at least 6 characters long.';
    }
    return null;
  }

  /// Validates that a string can be parsed into a positive number.
  /// Returns an error message for invalid numbers, otherwise returns null.
  static String? validateNumber(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required.';
    }
    final number = double.tryParse(value);
    if (number == null) {
      return 'Please enter a valid number.';
    }
    if (number <= 0) {
      return '$fieldName must be greater than zero.';
    }
    return null;
  }
}