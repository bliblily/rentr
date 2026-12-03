import '../extensions/string_extensions.dart';

/// Form validators. Each returns an error message, or null when valid.
abstract final class Validators {
  static String? required(String? value, [String field = 'This field']) =>
      (value == null || value.trim().isEmpty) ? '$field is required' : null;

  static String? email(String? value) {
    if (value == null || value.trim().isEmpty) return 'Email is required';
    return value.isValidEmail ? null : 'Enter a valid email';
  }

  static String? password(String? value) {
    if (value == null || value.isEmpty) return 'Password is required';
    return value.length < 6 ? 'Use at least 6 characters' : null;
  }

  /// Optional phone number: empty is fine, otherwise 7+ digits.
  static String? phone(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    final digits = value.replaceAll(RegExp(r'\D'), '');
    return digits.length < 7 ? 'Enter a valid phone number' : null;
  }

  static String? positiveNumber(String? value, [String field = 'Amount']) {
    final n = num.tryParse((value ?? '').replaceAll(',', '').trim());
    return (n == null || n <= 0) ? '$field must be greater than 0' : null;
  }
}
