import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../core/l10n/app_strings.dart';
import 'application_progress_service.dart';
import 'auth_service.dart';
import 'cloudinary_service.dart';
import 'document_service.dart';
import 'student_registry_service.dart';

export 'auth_service.dart'
    show PhoneAlreadyRegisteredException, NationalIdAlreadyRegisteredException;

class StudentProfileService {
  StudentProfileService._();
  static final StudentProfileService instance = StudentProfileService._();

  final _db = FirebaseFirestore.instance;

  Stream<DocumentSnapshot<Map<String, dynamic>>> watchCurrentUser() {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return const Stream.empty();
    return _db.collection('users').doc(uid).snapshots();
  }

  Future<String> uploadProfilePhoto({
    required Uint8List bytes,
    required String contentType,
  }) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) throw StateError(AppStrings.notAuthenticated);

    final ext = contentType.contains('png')
        ? 'png'
        : contentType.contains('webp')
        ? 'webp'
        : 'jpg';
    final uploaded = await CloudinaryService.instance.upload(
      bytes: bytes,
      fileName: 'avatar.$ext',
      folder: 'gouni/profiles/${user.uid}',
      contentType: contentType,
    );

    await _db.collection('users').doc(user.uid).set({
      'photoUrl': uploaded.secureUrl,
      'photoPublicId': uploaded.publicId,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
    return uploaded.secureUrl;
  }

  bool isProfileComplete(Map<String, dynamic>? data) {
    if (data == null) return false;
    if (data['role'] == 'admin') return true;
    return data['profileComplete'] == true;
  }

  String buildFullName({
    required String first,
    required String father,
    required String grandfather,
    required String family,
  }) {
    return '$first $father $grandfather $family'.trim();
  }

  Future<bool> isPhoneTakenByOther(String phoneE164, String currentUid) {
    return StudentRegistryService.instance.isPhoneTakenByOther(
      phoneE164,
      currentUid,
    );
  }

  Future<Map<String, dynamic>> saveStudentProfile({
    required String firstName,
    required String fatherName,
    required String grandfatherName,
    required String familyName,
    required int highSchoolScore,
    required String phoneE164,
    required String nationalId,
    required String governorate,
    required String city,
  }) async {
    print('🔵 [SERVICE] saveStudentProfile called');
    print('   firstName: $firstName');

    final user = FirebaseAuth.instance.currentUser;
    print('🔵 [SERVICE] Firebase user: ${user?.uid}');
    if (user == null) {
      print('❌ [SERVICE] User is null - not authenticated');
      throw StateError(AppStrings.notAuthenticated);
    }

    final phone = AuthService.normalizeEgyptPhone(phoneE164);
    final nid = StudentRegistryService.normalizeNationalId(nationalId);
    print('🔵 [SERVICE] Normalized phone: $phone, nid: $nid');

    if (!StudentRegistryService.isValidEgyptNationalId(nid)) {
      print('❌ [SERVICE] Invalid national ID');
      throw ArgumentError('invalid_national_id');
    }

    final fullName = buildFullName(
      first: firstName.trim(),
      father: fatherName.trim(),
      grandfather: grandfatherName.trim(),
      family: familyName.trim(),
    );

    if (highSchoolScore < 0 || highSchoolScore > 100) {
      print('❌ [SERVICE] Invalid score');
      throw ArgumentError('invalid_score');
    }

    final email = AuthService.normalizeEmail(user.email ?? '');
    print('🔵 [SERVICE] Email: $email');

    final userRef = _db.collection('users').doc(user.uid);
    final prevSnap = await userRef.get();
    final previous = prevSnap.data();
    print('🔵 [SERVICE] Previous user data exists: ${previous != null}');

    // تحقق قبل الـ transaction — يتجنب أخطاء Flutter Web الغامضة
    print('🔵 [SERVICE] Checking phone availability...');
    await StudentRegistryService.instance.assertPhoneAvailable(phone, user.uid);
    print('✅ [SERVICE] Phone is available');

    print('🔵 [SERVICE] Checking national ID availability...');
    await StudentRegistryService.instance.assertNationalIdAvailable(
      nid,
      user.uid,
    );
    print('✅ [SERVICE] National ID is available');

    if (email.isNotEmpty &&
        await AuthService.instance.isEmailTakenByOther(email, user.uid)) {
      print('❌ [SERVICE] Email already taken by another user');
      throw EmailAlreadyRegisteredException();
    }

    final userData = {
      'role': 'student',
      'profileComplete': true,
      'firstName': firstName.trim(),
      'fatherName': fatherName.trim(),
      'grandfatherName': grandfatherName.trim(),
      'familyName': familyName.trim(),
      'name': fullName,
      'phone': phone,
      'nationalId': nid,
      'highSchoolScore': highSchoolScore,
      'governorate': governorate,
      'city': city,
      'email': email.isNotEmpty ? email : (user.email ?? ''),
      'updatedAt': FieldValue.serverTimestamp(),
    };

    print('🔵 [SERVICE] Starting Firestore transaction...');
    await _db.runTransaction((tx) async {
      final userSnap = await tx.get(userRef);
      final isNewUser = !userSnap.exists;
      print('   Is new user: $isNewUser');

      await StudentRegistryService.instance.applyInTransaction(
        tx: tx,
        uid: user.uid,
        phoneE164: phone,
        nationalId: nid,
        email: email.isEmpty ? null : email,
        previousPhone: previous?['phone']?.toString(),
        previousNationalId: previous?['nationalId']?.toString(),
      );

      final data = Map<String, dynamic>.from(userData);
      if (isNewUser) {
        data['createdAt'] = FieldValue.serverTimestamp();
      }
      tx.set(userRef, data, SetOptions(merge: true));
      print('✅ [SERVICE] Transaction set user data');
    });

    print('✅ [SERVICE] Firestore transaction completed');
    print('🔵 [SERVICE] Syncing application progress...');
    await _ensureApplication(user.uid, fullName, highSchoolScore);
    await ApplicationProgressService.instance.syncForStudent(
      user.uid,
      profileComplete: true,
    );

    print('✅ [SERVICE] Getting saved user data...');
    final saved = await userRef.get();
    print('✅ [SERVICE] User data saved successfully');
    return saved.data()!;
  }

  Future<void> _ensureApplication(String uid, String name, int score) async {
    final existing = await _db
        .collection('applications')
        .where('studentId', isEqualTo: uid)
        .limit(1)
        .get();
    if (existing.docs.isNotEmpty) {
      final appId = existing.docs.first.id;
      await existing.docs.first.reference.update({
        'studentName': name,
        'highSchoolScore': score,
      });
      await DocumentService.instance.ensureRequiredDocumentsForApplication(
        appId,
      );
      return;
    }
    final appRef = await _db.collection('applications').add({
      'studentId': uid,
      'studentName': name,
      'highSchoolScore': score,
      'universityName': '',
      'major': '',
      'status': 'pending',
      'completion': 0,
      'step1': false,
      'step2': false,
      'step3': false,
      'step4': false,
      'step5': false,
      'createdAt': FieldValue.serverTimestamp(),
    });
    await DocumentService.instance.ensureRequiredDocumentsForApplication(
      appRef.id,
    );
  }
}
