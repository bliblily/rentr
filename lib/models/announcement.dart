import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:rentr/core/core.dart';

class Announcement {
  const Announcement({
    required this.id,
    required this.houseId,
    required this.title,
    this.body = '',
    this.authorId = '',
    this.createdAt,
  });

  final String id;
  final String houseId;
  final String title;
  final String body;
  final String authorId;
  final DateTime? createdAt;

  factory Announcement.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final m = doc.data() ?? const <String, dynamic>{};
    return Announcement(
      id: doc.id,
      houseId: FirestoreConverters.string(m['houseId']),
      title: FirestoreConverters.string(m['title']),
      body: FirestoreConverters.string(m['body']),
      authorId: FirestoreConverters.string(m['authorId']),
      createdAt: FirestoreConverters.date(m['createdAt']),
    );
  }

  Map<String, dynamic> toMap() => {
        'houseId': houseId,
        'title': title,
        'body': body,
        'authorId': authorId,
      };
}
