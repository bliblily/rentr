import '../extensions/date_extensions.dart';
import '../extensions/num_extensions.dart';

abstract final class Formatters {
  static String peso(num amount) => amount.peso;
  static String date(DateTime date) => date.shortDate;
  static String monthYear(DateTime date) => date.monthLabel;

  /// "09171234567" -> "0917 123 4567" (11-digit PH mobile); anything else is returned as typed.
  static String phone(String raw) {
    final d = raw.replaceAll(RegExp(r'\D'), '');
    if (d.length != 11) return raw;
    return '${d.substring(0, 4)} ${d.substring(4, 7)} ${d.substring(7)}';
  }

  /// Plural helper: count(1, 'room') -> "1 room", count(3, 'room') -> "3 rooms".
  static String count(int n, String noun) => '$n ${n == 1 ? noun : '${noun}s'}';

  /// "2026-11" -> "November 2026" (returns the input if it is not a month key).
  static String monthKeyLabel(String key) {
    final parts = key.split('-');
    final y = parts.length == 2 ? int.tryParse(parts[0]) : null;
    final m = parts.length == 2 ? int.tryParse(parts[1]) : null;
    return (y == null || m == null) ? key : DateTime(y, m).monthLabel;
  }
}
