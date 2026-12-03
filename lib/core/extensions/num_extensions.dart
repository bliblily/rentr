import 'package:intl/intl.dart';

extension NumX on num {
  /// 3500 -> "₱3,500", 3500.5 -> "₱3,500.50"
  String get peso {
    final whole = this % 1 == 0;
    return NumberFormat.currency(symbol: '₱', decimalDigits: whole ? 0 : 2).format(this);
  }
}
