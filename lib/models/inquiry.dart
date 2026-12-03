import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:rentr/core/core.dart';

/// A tenant's question about a house or room, sent before applying.
class Inquiry {
  const Inquiry({
    required this.id,
    required this.houseId,
    required this.houseName,
    required this.tenantId,
    required this.tenantName,
    required this.message,
    this.roomId,
    this.roomLabel,
    this.isRead = false,
    this.createdAt,
  });

  final String id;
  final String houseId;
  final String houseName;
  final String? roomId;
  final String? roomLabel;
  final String tenantId;
  final String tenantName;
  final String message;
  final bool isRead;
  final DateTime? createdAt;

  factory Inquiry.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final m = doc.data() ?? const <String, dynamic>{};
    return Inquiry(
      id: doc.id,
      houseId: FirestoreConverters.string(m['houseId']),
      houseName: FirestoreConverters.string(m['houseName']),
      roomId: m['roomId'] as String?,
      roomLabel: m['roomLabel'] as String?,
      tenantId: FirestoreConverters.string(m['tenantId']),
      tenantName: FirestoreConverters.string(m['tenantName']),
      message: FirestoreConverters.string(m['message']),
      isRead: m['isRead'] as bool? ?? false,
      createdAt: FirestoreConverters.date(m['createdAt']),
    );
  }

  Map<String, dynamic> toMap() => {
        'houseId': houseId,
        'houseName': houseName,
        'roomId': roomId,
        'roomLabel': roomLabel,
        'tenantId': tenantId,
        'tenantName': tenantName,
        'message': message,
        'isRead': isRead,
      };
}
