import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:rentr/core/core.dart';

class AppUser {
  const AppUser({
    required this.uid,
    required this.name,
    required this.email,
    required this.role,
    this.phone,
    this.photoUrl,
    this.createdAt,
  });

  final String uid;
  final String name;
  final String email;
  final UserRole role;
  final String? phone;
  final String? photoUrl;
  final DateTime? createdAt;

  bool get isOwner => role == UserRole.owner;
  bool get isTenant => role == UserRole.tenant;

  factory AppUser.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final m = doc.data() ?? const <String, dynamic>{};
    return AppUser(
      uid: doc.id,
      name: FirestoreConverters.string(m['name']),
      email: FirestoreConverters.string(m['email']),
      role: UserRole.fromValue(m['role'] as String?),
      phone: m['phone'] as String?,
      photoUrl: m['photoUrl'] as String?,
      createdAt: FirestoreConverters.date(m['createdAt']),
    );
  }

  /// Writable fields. Repositories add server timestamps.
  Map<String, dynamic> toMap() => {
        'name': name,
        'email': email,
        'role': role.value,
        'phone': phone,
        'photoUrl': photoUrl,
      };

  AppUser copyWith({String? name, String? phone, String? photoUrl}) => AppUser(
        uid: uid,
        name: name ?? this.name,
        email: email,
        role: role,
        phone: phone ?? this.phone,
        photoUrl: photoUrl ?? this.photoUrl,
        createdAt: createdAt,
      );
}
