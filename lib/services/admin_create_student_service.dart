import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

import '../core/constants/required_documents.dart';
import '../core/l10n/app_locale.dart';
import '../firebase_options.dart';
import 'auth_service.dart';

/// Creates a student Auth user without signing out the current admin.
class AdminCreateStudentService {
  AdminCreateStudentService._();
  static final AdminCreateStudentService instance = AdminCreateStudentService._();

  final _db = FirebaseFirestore.instance;

  Future<String> createStudent({
    required String fullName,
    required String email,
    required String password,
    int? highSchoolScore,
    String? universityName,
    String? major,
  }) async {
    final trimmedEmail = AuthService.normalizeEmail(email);
    if (password.length < 6) {
      throw FirebaseAuthException(
        code: 'weak-password',
        message: 'Password must be at least 6 characters',
      );
    }

    final secondary = await Firebase.initializeApp(
      name: 'admin_create_student_${DateTime.now().millisecondsSinceEpoch}',
      options: DefaultFirebaseOptions.currentPlatform,
    );

    try {
      final auth = FirebaseAuth.instanceFor(app: secondary);
      final cred = await auth.createUserWithEmailAndPassword(
        email: trimmedEmail,
        password: password,
      );
      final uid = cred.user!.uid;

      await _db.collection('users').doc(uid).set({
        'name': fullName.trim(),
        'email': trimmedEmail,
        'role': 'student',
        'hasPassword': true,
        if (highSchoolScore != null) 'highSchoolScore': highSchoolScore,
        'createdAt': FieldValue.serverTimestamp(),
      });

      await _db.collection('email_registry').doc(AuthService.emailRegistryId(trimmedEmail)).set({
        'userId': uid,
        'email': trimmedEmail,
        'createdAt': FieldValue.serverTimestamp(),
      });

      String? appId;
      if (universityName != null &&
          universityName.trim().isNotEmpty &&
          major != null &&
          major.trim().isNotEmpty) {
        final appRef = await _db.collection('applications').add({
          'studentId': uid,
          'studentName': fullName.trim(),
          'universityName': universityName.trim(),
          'major': major.trim(),
          if (highSchoolScore != null) 'highSchoolScore': highSchoolScore,
          'status': 'pending',
          'completion': 0,
          'source': 'admin',
          'step1': false,
          'step2': false,
          'step3': false,
          'step4': false,
          'step5': false,
          'createdAt': FieldValue.serverTimestamp(),
        });
        appId = appRef.id;
        for (final req in kRequiredDocuments) {
          await _db.collection('documents').add({
            'studentId': uid,
            'applicationId': appId,
            'docType': req.docType,
            'name': req.name,
            'emoji': req.emoji,
            'status': 'missing',
            'note': app.t('ارفع صورة واضحة للمستند', 'Upload a clear photo of this document'),
            'createdAt': FieldValue.serverTimestamp(),
          });
        }
      }

      await auth.signOut();
      return uid;
    } finally {
      await secondary.delete();
    }
  }
}
