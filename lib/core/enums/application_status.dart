enum ApplicationStatus {
  applied('applied', 'Pending'),
  approved('approved', 'Approved'),
  rejected('rejected', 'Rejected'),
  closed('closed', 'Closed');

  const ApplicationStatus(this.value, this.label);

  /// Stored in Firestore.
  final String value;

  /// Shown in the UI.
  final String label;

  static ApplicationStatus fromValue(String? value) =>
      ApplicationStatus.values.firstWhere((e) => e.value == value, orElse: () => ApplicationStatus.applied);
}
