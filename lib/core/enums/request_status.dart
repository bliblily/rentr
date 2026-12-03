enum RequestStatus {
  open('open', 'Open'),
  inProgress('in_progress', 'In progress'),
  done('done', 'Done');

  const RequestStatus(this.value, this.label);

  /// Stored in Firestore.
  final String value;

  /// Shown in the UI.
  final String label;

  static RequestStatus fromValue(String? value) =>
      RequestStatus.values.firstWhere((e) => e.value == value, orElse: () => RequestStatus.open);
}
