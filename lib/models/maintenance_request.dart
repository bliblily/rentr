import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:rentr/core/core.dart';

class MaintenanceRequest {
  const MaintenanceRequest({
    required this.id,
    required this.tenantId,
    required this.tenantName,
    required this.houseId,
    required this.roomId,
    required this.roomLabel,
    required this.title,
    this.description = '',
    this.photoUrls = const [],
    this.status = RequestStatus.open,
    this.ownerNote,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String tenantId;
  final String tenantName;
  final String houseId;
  final String roomId;
  final String roomLabel;
  final String title;
  final String description;
  final List<String> photoUrls;
  final RequestStatus status;
  final String? ownerNote;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  bool get isOpen => status != RequestStatus.done;

  factory MaintenanceRequest.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final m = doc.data() ?? const <String, dynamic>{};
    return MaintenanceRequest(
      id: doc.id,
      tenantId: FirestoreConverters.string(m['tenantId']),
      tenantName: FirestoreConverters.string(m['tenantName']),
      houseId: FirestoreConverters.string(m['houseId']),
      roomId: FirestoreConverters.string(m['roomId']),
      roomLabel: FirestoreConverters.string(m['roomLabel']),
      title: FirestoreConverters.string(m['title']),
      description: FirestoreConverters.string(m['description']),
      photoUrls: FirestoreConverters.stringList(m['photoUrls']),
      status: RequestStatus.fromValue(m['status'] as String?),
      ownerNote: m['ownerNote'] as String?,
      createdAt: FirestoreConverters.date(m['createdAt']),
      updatedAt: FirestoreConverters.date(m['updatedAt']),
    );
  }

  Map<String, dynamic> toMap() => {
        'tenantId': tenantId,
        'tenantName': tenantName,
        'houseId': houseId,
        'roomId': roomId,
        'roomLabel': roomLabel,
        'title': title,
        'description': description,
        'photoUrls': photoUrls,
        'status': status.value,
        'ownerNote': ownerNote,
      };
}
