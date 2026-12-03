import 'package:intl/intl.dart';

extension DateX on DateTime {
  /// "Nov 5, 2026"
  String get shortDate => DateFormat('MMM d, yyyy').format(this);

  /// "November 2026"
  String get monthLabel => DateFormat('MMMM yyyy').format(this);

  /// "2026-11", the key used for monthly rent records.
  String get monthKey => DateFormat('yyyy-MM').format(this);

  DateTime get startOfMonth => DateTime(year, month);

  /// Due date for this month, clamped to the month length (e.g. day 31 in February).
  DateTime dueDate(int dueDay) {
    final lastDay = DateTime(year, month + 1, 0).day;
    return DateTime(year, month, dueDay.clamp(1, lastDay));
  }

  bool isSameMonth(DateTime other) => year == other.year && month == other.month;
}
