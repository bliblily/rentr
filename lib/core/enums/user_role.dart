enum UserRole {
  owner('owner', 'Owner'),
  tenant('tenant', 'Tenant');

  const UserRole(this.value, this.label);

  /// Stored in Firestore.
  final String value;

  /// Shown in the UI.
  final String label;

  static UserRole fromValue(String? value) =>
      UserRole.values.firstWhere((e) => e.value == value, orElse: () => UserRole.tenant);
}
