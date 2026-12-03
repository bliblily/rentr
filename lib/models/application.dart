import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:rentr/core/core.dart';

/// A tenant's application for a room.
class Application {
  const Application({
    required this.id,
    required this.tenantId,
    required this.tenantName,
    required this.houseId,
    required this.houseName,
    required this.roomId,
    required this.roomLabel,
    this.message = '',
    this.status = ApplicationStatus.applied,
    this.createdAt,
  });

  final String id;
  final String tenantId;
  final String tenantName;
  final String houseId;
  final String houseName;
  final String roomId;
  final String roomLabel;
  final String message;
  final ApplicationStatus status;
  final DateTime? createdAt;

  bool get isPending => status == ApplicationStatus.applied;

  factory Application.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final m = doc.data() ?? const <String, dynamic>{};
    return Application(
      id: doc.id,
      tenantId: FirestoreConverters.string(m['tenantId']),
      tenantName: FirestoreConverters.string(m['tenantName']),
      houseId: FirestoreConverters.string(m['houseId']),
      houseName: FirestoreConverters.string(m['houseName']),
      roomId: FirestoreConverters.string(m['roomId']),
      roomLabel: FirestoreConverters.string(m['roomLabel']),
      message: FirestoreConverters.string(m['message']),
      status: ApplicationStatus.fromValue(m['status'] as String?),
      createdAt: FirestoreConverters.date(m['createdAt']),
    );
  }

  Map<String, dynamic> toMap() => {
        'tenantId': tenantId,
        'tenantName': tenantName,
        'houseId': houseId,
        'houseName': houseName,
        'roomId': roomId,
        'roomLabel': roomLabel,
        'message': message,
        'status': status.value,
      };
}
