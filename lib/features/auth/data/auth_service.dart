import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../domain/app_user.dart';

/// Service d'authentification anonyme adossé à Firebase.
class AuthService {
  final FirebaseAuth _firebaseAuth;
  final FirebaseFirestore _firestore;

  const AuthService({
    required FirebaseAuth firebaseAuth,
    required FirebaseFirestore firestore,
  })  : _firebaseAuth = firebaseAuth,
        _firestore = firestore;

  Stream<User?> authStateChanges() => _firebaseAuth.authStateChanges();

  Future<User> signInAnonymously() async {
    final UserCredential credential = await _firebaseAuth.signInAnonymously();
    final User? firebaseUser = credential.user;

    if (firebaseUser == null) {
      throw FirebaseAuthException(
        code: 'anonymous-sign-in-failed',
        message: 'Aucun utilisateur Firebase n\'a été retourné.',
      );
    }

    await _upsertUserDocument(firebaseUser);
    return firebaseUser;
  }

  Future<void> signOut() => _firebaseAuth.signOut();

  User? getCurrentUser() => _firebaseAuth.currentUser;

  Stream<AppUser?> watchAppUser(String firebaseUid) => _firestore
      .collection('users')
      .doc(firebaseUid)
      .snapshots()
      .map((final snapshot) {
    if (!snapshot.exists) {
      return null;
    }

    final Map<String, dynamic> data = snapshot.data() ?? <String, dynamic>{};
    return AppUser(
      id: snapshot.id,
      firebaseUid: data['firebaseUid'] as String? ?? snapshot.id,
      currentTicketId: data['currentTicketId'] as String?,
      role: AppUserRole.fromFirestore(data['role'] as String?),
      fcmToken: data['fcmToken'] as String?,
    );
  });

  Future<void> ensureUserDocument() async {
    final User? user = _firebaseAuth.currentUser;
    if (user == null) {
      return;
    }

    await _upsertUserDocument(user);
  }

  Future<void> updateCurrentTicketId({
    required String firebaseUid,
    required String? currentTicketId,
  }) =>
      _firestore.collection('users').doc(firebaseUid).set(
            <String, dynamic>{
              'firebaseUid': firebaseUid,
              'currentTicketId': currentTicketId,
            },
            SetOptions(merge: true),
          );

  Future<void> updateFcmToken({
    required String firebaseUid,
    required String? fcmToken,
  }) =>
      _firestore.collection('users').doc(firebaseUid).set(
            <String, dynamic>{
              'firebaseUid': firebaseUid,
              'fcmToken': fcmToken,
            },
            SetOptions(merge: true),
          );

  Future<void> _upsertUserDocument(User firebaseUser) =>
      _firestore.collection('users').doc(firebaseUser.uid).set(
            <String, dynamic>{
              'id': firebaseUser.uid,
              'firebaseUid': firebaseUser.uid,
              'currentTicketId': null,
              'role': AppUserRole.client.firestoreValue,
              'updatedAt': FieldValue.serverTimestamp(),
              'createdAt': FieldValue.serverTimestamp(),
            },
            SetOptions(merge: true),
          );
}
