enum SubscriptionStatus {
  none('none', 'No plan'),
  pending('pending', 'Pending review'),
  active('active', 'Active'),
  expired('expired', 'Expired');

  const SubscriptionStatus(this.value, this.label);

  /// Stored in Firestore.
  final String value;

  /// Shown in the UI.
  final String label;

  static SubscriptionStatus fromValue(String? value) =>
      SubscriptionStatus.values.firstWhere((e) => e.value == value, orElse: () => SubscriptionStatus.none);
}
