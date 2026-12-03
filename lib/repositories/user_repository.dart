import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:rentr/core/core.dart';
import 'package:rentr/models/models.dart';

class UserRepository {
  UserRepository(this._db);

  final FirebaseFirestore _db;

  DocumentReference<Map<String, dynamic>> _doc(String uid) =>
      _db.collection(FirestorePaths.users).doc(uid);

  /// Emits null when the profile document does not exist yet.
  Stream<AppUser?> watchUser(String uid) =>
      _doc(uid).snapshots().map((d) => d.exists ? AppUser.fromDoc(d) : null);

  Future<AppUser?> getUser(String uid) async {
    final d = await _doc(uid).get();
    return d.exists ? AppUser.fromDoc(d) : null;
  }

  /// Only non-null arguments are written.
  Future<void> updateProfile(String uid, {String? name, String? phone, String? photoUrl}) {
    final data = <String, dynamic>{
      if (name != null) 'name': name,
      if (phone != null) 'phone': phone,
      if (photoUrl != null) 'photoUrl': photoUrl,
    };
    if (data.isEmpty) return Future.value();
    return _doc(uid).update(data);
  }
}
