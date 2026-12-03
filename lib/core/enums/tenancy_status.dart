enum TenancyStatus {
  active('active', 'Active'),
  ended('ended', 'Ended');

  const TenancyStatus(this.value, this.label);

  /// Stored in Firestore.
  final String value;

  /// Shown in the UI.
  final String label;

  static TenancyStatus fromValue(String? value) =>
      TenancyStatus.values.firstWhere((e) => e.value == value, orElse: () => TenancyStatus.active);
}
