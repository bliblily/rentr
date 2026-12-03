extension StringX on String {
  /// "Maya Santos" -> "MS"
  String get initials {
    final parts = trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    final first = parts.first[0];
    final last = parts.length > 1 ? parts.last[0] : '';
    return (first + last).toUpperCase();
  }

  String get capitalized => isEmpty ? this : this[0].toUpperCase() + substring(1);

  bool get isValidEmail => RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(trim());

  /// Null when empty or whitespace, otherwise the trimmed string.
  String? get nullIfBlank => trim().isEmpty ? null : trim();
}
