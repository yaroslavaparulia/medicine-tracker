import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../domain/family_link.dart';
import 'family_invite_service.dart';

/// Спільне сховище кодів запрошення у Cloud Firestore.
///
/// Документ `invites/{code}` містить ім’я пацієнта, час створення,
/// ім’я підключеного родича та `ownerUid` для правил безпеки.
/// Завдяки цьому код діє на будь-якому пристрої, де користувач
/// увійшов у застосунок.
class FirestoreFamilyInviteService implements FamilyInviteService {
  FirestoreFamilyInviteService({this.firestore});

  static const String collectionName = 'invites';

  /// Дозволяє підмінити Firestore у тестах; у застосунку — `null`.
  final FirebaseFirestore? firestore;

  FirebaseFirestore get _db => firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _invites =>
      _db.collection(collectionName);

  @override
  Future<void> publish(FamilyLink link) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) {
      // Без входу в Firebase документ не створити: правила вимагають ownerUid.
      // Виклик обгорнутий у try/catch, тому локальний код усе одно працює.
      throw StateError('Користувач не увійшов у Firebase');
    }
    await _invites.doc(link.code).set({
      'code': link.code,
      'patientName': link.patientName,
      'createdAt': FieldValue.serverTimestamp(),
      'caregiverName': link.caregiverName,
      'ownerUid': uid,
    });
  }

  @override
  Future<FamilyLink?> find(String code) async {
    final snapshot = await _invites.doc(code.trim()).get();
    return _fromSnapshot(snapshot);
  }

  @override
  Future<FamilyLink?> linkCaregiver(String code, String caregiverName) async {
    final document = _invites.doc(code.trim());
    await document.update({'caregiverName': caregiverName});
    return _fromSnapshot(await document.get());
  }

  @override
  Future<void> unlink(String code) async {
    await _invites.doc(code.trim()).update({'caregiverName': null});
  }

  @override
  Future<void> unpublish(String code) async {
    await _invites.doc(code.trim()).delete();
  }

  FamilyLink? _fromSnapshot(DocumentSnapshot<Map<String, dynamic>> snapshot) {
    final data = snapshot.data();
    if (!snapshot.exists || data == null) return null;
    final createdAt = data['createdAt'];
    return FamilyLink(
      code: data['code'] as String? ?? snapshot.id,
      patientName: data['patientName'] as String? ?? 'Пацієнт',
      createdAt: createdAt is Timestamp ? createdAt.toDate() : DateTime.now(),
      caregiverName: data['caregiverName'] as String?,
    );
  }
}
