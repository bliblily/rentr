enum RoomStatus {
  vacant('vacant', 'Vacant'),
  occupied('occupied', 'Occupied'),
  underRepair('under_repair', 'Under repair');

  const RoomStatus(this.value, this.label);

  /// Stored in Firestore.
  final String value;

  /// Shown in the UI.
  final String label;

  static RoomStatus fromValue(String? value) =>
      RoomStatus.values.firstWhere((e) => e.value == value, orElse: () => RoomStatus.vacant);
}
