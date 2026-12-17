import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:rentr/core/core.dart';

/// Firebase Auth + the `users/{uid}` profile document.
/// Google/Apple credentials are obtained by SocialSignInService (auth/controllers),
/// then passed to [signInWithCredential].
class AuthRepository {
  AuthRepository(this._auth, this._db);

  final FirebaseAuth _auth;
  final FirebaseFirestore _db;

  Stream<User?> authStateChanges() => _auth.authStateChanges();
  User? get currentUser => _auth.currentUser;

  Future<void> signInWithEmail(String email, String password) =>
      _auth.signInWithEmailAndPassword(email: email.trim(), password: password);

  Future<UserCredential> signInWithCredential(AuthCredential credential) =>
      _auth.signInWithCredential(credential);

  /// Creates the auth account and the profile document.
  Future<void> registerWithEmail({
    required String name,
    required String email,
    required String password,
    required UserRole role,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    final cred = await _auth.createUserWithEmailAndPassword(
      email: normalizedEmail,
      password: password,
    );
    final user = cred.user!;
    await user.updateDisplayName(name);
    await createProfile(
      uid: user.uid,
      name: name,
      email: normalizedEmail,
      role: role,
    );
  }

  /// Also used after social sign-in, once a new user has chosen a role.
  Future<void> createProfile({
    required String uid,
    required String name,
    required String email,
    required UserRole role,
    String? photoUrl,
  }) => _db.collection(FirestorePaths.users).doc(uid).set({
    'name': name,
    'email': email,
    'role': role.value,
    'phone': null,
    'photoUrl': photoUrl,
    'createdAt': FieldValue.serverTimestamp(),
  });

  Future<bool> profileExists(String uid) async =>
      (await _db.collection(FirestorePaths.users).doc(uid).get()).exists;

  Future<void> sendPasswordReset(String email) =>
      _auth.sendPasswordResetEmail(email: email.trim());

  Future<void> signOut() => _auth.signOut();
}
