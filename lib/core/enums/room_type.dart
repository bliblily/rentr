enum RoomType {
  single('single', 'Single'),
  double('double', 'Double'),
  bedspace('bedspace', 'Bedspace');

  const RoomType(this.value, this.label);

  /// Stored in Firestore.
  final String value;

  /// Shown in the UI.
  final String label;

  static RoomType fromValue(String? value) =>
      RoomType.values.firstWhere((e) => e.value == value, orElse: () => RoomType.single);
}
