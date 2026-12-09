import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:rentr/core/core.dart';

/// Stored at houses/{houseId}/rooms/{roomId}.
class Room {
  const Room({
    required this.id,
    required this.houseId,
    required this.label,
    required this.type,
    required this.monthlyRate,
    this.status = RoomStatus.vacant,
    this.capacity = 1,
    this.description = '',
    this.amenities = const [],
    this.photoUrls = const [],
  });

  final String id;
  final String houseId;
  final String label;
  final RoomType type;
  final num monthlyRate;
  final RoomStatus status;
  final int capacity;
  final String description;
  final List<String> amenities;
  final List<String> photoUrls;

  bool get isVacant => status == RoomStatus.vacant;
  bool get isOccupied => status == RoomStatus.occupied;
  bool get waterIncluded => amenities.contains(Amenities.waterIncluded);
  bool get electricityIncluded =>
      amenities.contains(Amenities.electricityIncluded);

  factory Room.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final m = doc.data() ?? const <String, dynamic>{};
    return Room(
      id: doc.id,
      houseId: doc.reference.parent.parent?.id ?? '',
      label: FirestoreConverters.string(m['label']),
      type: RoomType.fromValue(m['type'] as String?),
      monthlyRate: FirestoreConverters.number(m['monthlyRate']),
      status: RoomStatus.fromValue(m['status'] as String?),
      capacity: FirestoreConverters.number(m['capacity'], 1).toInt(),
      description: FirestoreConverters.string(m['description']),
      amenities: FirestoreConverters.stringList(m['amenities']),
      photoUrls: FirestoreConverters.stringList(m['photoUrls']),
    );
  }

  Map<String, dynamic> toMap() => {
        'label': label,
        'type': type.value,
        'monthlyRate': monthlyRate,
        'status': status.value,
        'capacity': capacity,
        'description': description,
        'amenities': amenities,
        'photoUrls': photoUrls,
      };

  Room copyWith({
    String? label,
    RoomType? type,
    num? monthlyRate,
    RoomStatus? status,
    int? capacity,
    String? description,
    List<String>? amenities,
    List<String>? photoUrls,
  }) =>
      Room(
        id: id,
        houseId: houseId,
        label: label ?? this.label,
        type: type ?? this.type,
        monthlyRate: monthlyRate ?? this.monthlyRate,
        status: status ?? this.status,
        capacity: capacity ?? this.capacity,
        description: description ?? this.description,
        amenities: amenities ?? this.amenities,
        photoUrls: photoUrls ?? this.photoUrls,
      );
}
