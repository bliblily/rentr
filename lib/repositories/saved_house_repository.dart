import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:rentr/core/core.dart';

class SavedHouseRepository {
  SavedHouseRepository(this._db);

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> _collection(String uid) =>
      _db.collection(FirestorePaths.users).doc(uid).collection('savedHouses');

  Stream<List<String>> watchSavedHouseIds(String uid) => _collection(uid)
      .snapshots()
      .map((snapshot) => snapshot.docs.map((doc) => doc.id).toList());

  Future<void> setSaved(String uid, String houseId, bool isSaved) {
    final doc = _collection(uid).doc(houseId);
    if (isSaved) {
      return doc.set({'savedAt': FieldValue.serverTimestamp()});
    }
    return doc.delete();
  }
}