import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:rentr/core/core.dart';

class AppNotification {
  const AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.type,
    required this.read,
    this.link,
    this.createdAt,
  });

  final String id;
  final String title;
  final String body;
  final String type;
  final bool read;
  final String? link;
  final DateTime? createdAt;

  factory AppNotification.fromDoc(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? const <String, dynamic>{};
    return AppNotification(
      id: doc.id,
      title: FirestoreConverters.string(data['title']),
      body: FirestoreConverters.string(data['body']),
      type: FirestoreConverters.string(data['type']),
      read: data['read'] as bool? ?? false,
      link: data['link'] as String?,
      createdAt: FirestoreConverters.date(data['createdAt']),
    );
  }
}
