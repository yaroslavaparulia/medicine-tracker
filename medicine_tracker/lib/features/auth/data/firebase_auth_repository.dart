import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart' show visibleForTesting;

import '../domain/user_role.dart';
import 'auth_repository.dart';

/// Відповідність кодів помилок Firebase (Authentication та Firestore)
/// причинам [AuthFailure]. Новий код додається рядком у таблицю, без зміни функції.
const Map<String, AuthFailure> _firebaseErrorCodes = {
  'email-already-in-use': AuthFailure.emailAlreadyInUse,
  'invalid-email': AuthFailure.invalidEmail,
  'weak-password': AuthFailure.weakPassword,
  'user-not-found': AuthFailure.wrongCredentials,
  'wrong-password': AuthFailure.wrongCredentials,
  'invalid-credential': AuthFailure.wrongCredentials,
  'user-disabled': AuthFailure.userDisabled,
  'too-many-requests': AuthFailure.tooManyRequests,
  'network-request-failed': AuthFailure.network,
  'unavailable': AuthFailure.network,
  'deadline-exceeded': AuthFailure.network,
};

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

  /// Перетворює код помилки Firebase на [AuthFailure]; невідомий код дає
  /// [AuthFailure.unknown].
  @visibleForTesting
  static AuthFailure mapFirebaseErrorCode(String code) =>
      _firebaseErrorCodes[code] ?? AuthFailure.unknown;

  @override
  Future<void> register({
    required String email,
    required String password,
    required bool consentAccepted,
  }) async {
    _ensureConsent(consentAccepted);
    final user = await _createAccount(email, password);
    try {
      await _createUserProfile(user);
    } on AuthException {
      // Профіль не створено: відкочуємо акаунт, щоб не лишати «напівреєстрацію».
      await _deleteQuietly(user);
      rethrow;
    }
  }

  void _ensureConsent(bool consentAccepted) {
    if (!consentAccepted) {
      throw ArgumentError.value(
        consentAccepted,
        'consentAccepted',
        'Згода на обробку даних обов’язкова',
      );
    }
  }

  Future<User> _createAccount(String email, String password) async {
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
    return user;
  }

  Future<void> _createUserProfile(User user) {
    return _guard(
          () => _userDoc(user.uid).set({
        'email': user.email,
        'role': null,
        'consentAcceptedAt': FieldValue.serverTimestamp(),
        'createdAt': FieldValue.serverTimestamp(),
      }),
    );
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
    final snapshot = await _guard(() => _userDoc(user.uid).get());
    return UserRole.fromName(snapshot.data()?['role'] as String?);
  }

  @override
  Future<void> setRole(UserRole role) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw const AuthException(AuthFailure.notSignedIn);
    }
    await _guard(() => _userDoc(user.uid).update({'role': role.name}));
  }

  @override
  Future<void> signOut() => _auth.signOut();

  /// Виконує дію й перетворює будь-яку [FirebaseException] (Auth або Firestore)
  /// на [AuthException], яку вміє показати інтерфейс.
  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on FirebaseException catch (error) {
      throw AuthException(mapFirebaseErrorCode(error.code));
    }
  }

  Future<void> _deleteQuietly(User user) async {
    try {
      await user.delete();
    } on FirebaseAuthException {
      // Нічого не робимо: користувач побачить загальну помилку й спробує ще раз.
    }
  }
}
