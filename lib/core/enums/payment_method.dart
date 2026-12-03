/// How a payment was made. Always encoded manually, no payment gateway.
enum PaymentMethod {
  cash('cash', 'Cash'),
  bankTransfer('bank_transfer', 'Bank transfer'),
  eWallet('e_wallet', 'E-wallet'),
  other('other', 'Other');

  const PaymentMethod(this.value, this.label);

  /// Stored in Firestore.
  final String value;

  /// Shown in the UI.
  final String label;

  static PaymentMethod fromValue(String? value) =>
      PaymentMethod.values.firstWhere((e) => e.value == value, orElse: () => PaymentMethod.cash);
}
