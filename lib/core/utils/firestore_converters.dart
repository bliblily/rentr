import 'package:cloud_firestore/cloud_firestore.dart';

/// Safe readers for loosely typed Firestore data.
abstract final class FirestoreConverters {
  static DateTime? date(Object? value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    return null;
  }

  static Timestamp? timestamp(DateTime? value) => value == null ? null : Timestamp.fromDate(value);

  static List<String> stringList(Object? value) =>
      value is Iterable ? value.map((e) => e.toString()).toList() : const [];

  static num number(Object? value, [num fallback = 0]) => value is num ? value : fallback;

  static String string(Object? value, [String fallback = '']) => value is String ? value : fallback;

  /// Sorts by a date field. Items without a date (pending server timestamp) count as "now".
  static List<T> sortedByDate<T>(
    Iterable<T> items,
    DateTime? Function(T item) dateOf, {
    bool newestFirst = true,
  }) {
    final now = DateTime.now();
    final list = items.toList();
    list.sort((a, b) {
      final x = dateOf(a) ?? now;
      final y = dateOf(b) ?? now;
      return newestFirst ? y.compareTo(x) : x.compareTo(y);
    });
    return list;
  }
}
