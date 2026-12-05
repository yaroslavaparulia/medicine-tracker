import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../domain/user_role.dart';
import 'auth_repository.dart';

/// Реалізація [AuthRepository] на Firebase Authentication та Cloud Firestore.
///
/// Профіль користувача зберігається в документі `users/{uid}`.
class FirebaseAuthRepository implements AuthRepository {
  FirebaseAuthRepository({FirebaseAuth? auth, FirebaseFirestore? firestore})
      : _auth = auth ?? FirebaseAuth.instance,
        _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  static const String _usersCollection = 'users';

  DocumentReference<Map<String, dynamic>> _userDoc(String uid) =>
      _firestore.collection(_usersCollection).doc(uid);

  @override
  Future<void> register({
    required String email,
    required String password,
    required bool consentAccepted,
  }) async {
    if (!consentAccepted) {
      throw ArgumentError.value(
        consentAccepted,
        'consentAccepted',
        'Згода на обробку даних обов’язкова',
      );
    }

    final credential = await _guard(
      () => _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      ),
    );
    final user = credential.user;
    if (user == null) {
      throw const AuthException(AuthFailure.unknown);
    }

    try {
      await _userDoc(user.uid).set({
        'email': user.email,
        'role': null,
        'consentAcceptedAt': FieldValue.serverTimestamp(),
        'createdAt': FieldValue.serverTimestamp(),
      });
    } on FirebaseException {
      // Профіль не створено: відкочуємо акаунт, щоб не лишати «напівреєстрацію».
      await _deleteQuietly(user);
      throw const AuthException(AuthFailure.unknown);
    }
  }

  @override
  Future<void> signIn({required String email, required String password}) {
    return _guard(
      () => _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      ),
    );
  }

  @override
  Future<void> sendPasswordReset(String email) {
    return _guard(() => _auth.sendPasswordResetEmail(email: email.trim()));
  }

  @override
  Future<UserRole?> fetchRole() async {
    final user = _auth.currentUser;
    if (user == null) {
      return null;
    }
    final snapshot = await _userDoc(user.uid).get();
    return UserRole.fromName(snapshot.data()?['role'] as String?);
  }

  @override
  Future<void> setRole(UserRole role) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw const AuthException(AuthFailure.notSignedIn);
    }
    await _userDoc(user.uid).update({'role': role.name});
  }

  @override
  Future<void> signOut() => _auth.signOut();

  /// Виконує дію й перетворює [FirebaseAuthException] на [AuthException].
  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on FirebaseAuthException catch (error) {
      throw AuthException(_mapCode(error.code));
    }
  }

  Future<void> _deleteQuietly(User user) async {
    try {
      await user.delete();
    } on FirebaseAuthException {
      // Нічого не робимо: користувач побачить загальну помилку й спробує ще раз.
    }
  }

  static AuthFailure _mapCode(String code) {
    switch (code) {
      case 'email-already-in-use':
        return AuthFailure.emailAlreadyInUse;
      case 'invalid-email':
        return AuthFailure.invalidEmail;
      case 'weak-password':
        return AuthFailure.weakPassword;
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return AuthFailure.wrongCredentials;
      case 'user-disabled':
        return AuthFailure.userDisabled;
      case 'too-many-requests':
        return AuthFailure.tooManyRequests;
      case 'network-request-failed':
        return AuthFailure.network;
      default:
        return AuthFailure.unknown;
    }
  }
}
