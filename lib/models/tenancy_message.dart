import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:rentr/core/core.dart';

class TenancyMessage {
  const TenancyMessage({
    required this.id,
    required this.senderId,
    required this.senderName,
    required this.text,
    this.createdAt,
  });

  final String id;
  final String senderId;
  final String senderName;
  final String text;
  final DateTime? createdAt;

  factory TenancyMessage.fromDoc(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? const <String, dynamic>{};
    return TenancyMessage(
      id: doc.id,
      senderId: FirestoreConverters.string(data['senderId']),
      senderName: FirestoreConverters.string(data['senderName']),
      text: FirestoreConverters.string(data['text']),
      createdAt: FirestoreConverters.date(data['createdAt']),
    );
  }
}
