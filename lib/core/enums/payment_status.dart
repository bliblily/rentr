/// `overdue` is derived (unpaid or partial after the due date), not stored.
enum PaymentStatus {
  unpaid('unpaid', 'Unpaid'),
  partial('partial', 'Partial'),
  paid('paid', 'Paid'),
  overdue('overdue', 'Overdue');

  const PaymentStatus(this.value, this.label);

  /// Stored in Firestore.
  final String value;

  /// Shown in the UI.
  final String label;

  static PaymentStatus fromValue(String? value) =>
      PaymentStatus.values.firstWhere((e) => e.value == value, orElse: () => PaymentStatus.unpaid);
}
