import 'package:cloud_firestore/cloud_firestore.dart';

import 'auth_service.dart';

/// تسجيل فريد: إيميل · موبايل · رقم قومي (مرة واحدة لكل طالب).
class StudentRegistryService {
  StudentRegistryService._();
  static final StudentRegistryService instance = StudentRegistryService._();

  final _db = FirebaseFirestore.instance;

  static String normalizeNationalId(String input) {
    return input.replaceAll(RegExp(r'\D'), '');
  }

  static bool isValidEgyptNationalId(String digits) {
    return digits.length == 14;
  }

  Future<bool> isPhoneTakenByOther(String phoneE164, String currentUid) async {
    final normalized = AuthService.normalizeEgyptPhone(phoneE164);
    final reg = await _db.collection('phone_registry').doc(normalized).get();
    if (!reg.exists) return false;
    return reg.data()?['userId']?.toString() != currentUid;
  }

  Future<bool> isNationalIdTakenByOther(String nationalId, String currentUid) async {
    final id = normalizeNationalId(nationalId);
    if (id.isEmpty) return false;
    final reg = await _db.collection('national_id_registry').doc(id).get();
    if (!reg.exists) return false;
    return reg.data()?['userId']?.toString() != currentUid;
  }

  Future<void> assertPhoneAvailable(String phoneE164, String uid) async {
    if (await isPhoneTakenByOther(phoneE164, uid)) {
      throw PhoneAlreadyRegisteredException();
    }
  }

  Future<void> assertNationalIdAvailable(String nationalId, String uid) async {
    final id = normalizeNationalId(nationalId);
    if (!isValidEgyptNationalId(id)) {
      throw ArgumentError('invalid_national_id');
    }
    if (await isNationalIdTakenByOther(id, uid)) {
      throw NationalIdAlreadyRegisteredException();
    }
  }

  /// داخل Firestore transaction — كل القراءات أولاً ثم الكتابات (مطلوب من Firestore).
  Future<void> applyInTransaction({
    required Transaction tx,
    required String uid,
    required String phoneE164,
    required String nationalId,
    String? email,
    String? previousPhone,
    String? previousNationalId,
  }) async {
    final phone = AuthService.normalizeEgyptPhone(phoneE164);
    final nid = normalizeNationalId(nationalId);
    final registerNid = isValidEgyptNationalId(nid);

    final phoneRef = _db.collection('phone_registry').doc(phone);
    DocumentReference<Map<String, dynamic>>? nidRef;
    DocumentReference<Map<String, dynamic>>? emailRef;
    DocumentReference<Map<String, dynamic>>? oldPhoneRef;
    DocumentReference<Map<String, dynamic>>? oldNidRef;

    final phoneSnap = await tx.get(phoneRef);

    DocumentSnapshot<Map<String, dynamic>>? nidSnap;
    if (registerNid) {
      nidRef = _db.collection('national_id_registry').doc(nid);
      nidSnap = await tx.get(nidRef);
    }

    DocumentSnapshot<Map<String, dynamic>>? emailSnap;
    if (email != null && email.isNotEmpty) {
      emailRef = _db.collection('email_registry').doc(AuthService.emailRegistryId(email));
      emailSnap = await tx.get(emailRef);
    }

    DocumentSnapshot<Map<String, dynamic>>? oldPhoneSnap;
    if (previousPhone != null && previousPhone.isNotEmpty) {
      final oldP = AuthService.normalizeEgyptPhone(previousPhone);
      if (oldP != phone) {
        oldPhoneRef = _db.collection('phone_registry').doc(oldP);
        oldPhoneSnap = await tx.get(oldPhoneRef);
      }
    }

    DocumentSnapshot<Map<String, dynamic>>? oldNidSnap;
    if (previousNationalId != null && previousNationalId.isNotEmpty) {
      final oldN = normalizeNationalId(previousNationalId);
      if (oldN != nid && oldN.isNotEmpty) {
        oldNidRef = _db.collection('national_id_registry').doc(oldN);
        oldNidSnap = await tx.get(oldNidRef);
      }
    }

    if (phoneSnap.exists && phoneSnap.data()?['userId'] != uid) {
      throw FirebaseException(
        plugin: 'cloud_firestore',
        code: 'phone-already-registered',
        message: 'phone-already-registered',
      );
    }
    if (nidSnap != null && nidSnap.exists && nidSnap.data()?['userId'] != uid) {
      throw FirebaseException(
        plugin: 'cloud_firestore',
        code: 'national-id-already-registered',
        message: 'national-id-already-registered',
      );
    }
    if (emailSnap != null && emailSnap.exists && emailSnap.data()?['userId'] != uid) {
      throw FirebaseException(
        plugin: 'cloud_firestore',
        code: 'email-already-registered',
        message: 'email-already-registered',
      );
    }

    if (oldPhoneRef != null &&
        oldPhoneSnap != null &&
        oldPhoneSnap.exists &&
        oldPhoneSnap.data()?['userId'] == uid) {
      tx.delete(oldPhoneRef);
    }
    if (oldNidRef != null &&
        oldNidSnap != null &&
        oldNidSnap.exists &&
        oldNidSnap.data()?['userId'] == uid) {
      tx.delete(oldNidRef);
    }

    tx.set(phoneRef, {
      'userId': uid,
      'phone': phone,
      'updatedAt': FieldValue.serverTimestamp(),
    });
    if (registerNid && nidRef != null) {
      tx.set(nidRef, {
        'userId': uid,
        'nationalId': nid,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    }
    if (emailRef != null && email != null && email.isNotEmpty) {
      tx.set(emailRef, {
        'userId': uid,
        'email': email,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    }
  }

  /// حفظ/تحديث سجلات الموبايل والرقم القومي والإيميل بعد التحقق.
  Future<void> commitRegistries({
    required String uid,
    required String phoneE164,
    String? nationalId,
    String? email,
    Map<String, dynamic>? previousUser,
    bool requireNationalId = false,
  }) async {
    final phone = AuthService.normalizeEgyptPhone(phoneE164);
    final nid = nationalId != null ? normalizeNationalId(nationalId) : '';
    if (requireNationalId && !isValidEgyptNationalId(nid)) {
      throw ArgumentError('invalid_national_id');
    }
    if (nid.isNotEmpty && !isValidEgyptNationalId(nid)) {
      throw ArgumentError('invalid_national_id');
    }

    await assertPhoneAvailable(phone, uid);
    if (nid.isNotEmpty) {
      await assertNationalIdAvailable(nid, uid);
    }
    final normalizedEmail = email != null ? AuthService.normalizeEmail(email) : '';
    if (normalizedEmail.isNotEmpty) {
      if (await AuthService.instance.isEmailTakenByOther(normalizedEmail, uid)) {
        throw EmailAlreadyRegisteredException();
      }
    }

    await _db.runTransaction((tx) async {
      await applyInTransaction(
        tx: tx,
        uid: uid,
        phoneE164: phone,
        nationalId: nid,
        email: normalizedEmail.isEmpty ? null : normalizedEmail,
        previousPhone: previousUser?['phone']?.toString(),
        previousNationalId: previousUser?['nationalId']?.toString(),
      );
    });
  }
}
