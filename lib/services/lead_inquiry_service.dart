import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../core/l10n/app_locale.dart';
import 'chat_service.dart';

/// Website-style lead inquiry form (logged-in students).
class LeadInquiryService {
  LeadInquiryService._();
  static final LeadInquiryService instance = LeadInquiryService._();

  final _db = FirebaseFirestore.instance;

  Future<void> submit({
    required String fullName,
    required String phone,
    required String email,
    required String highSchoolScore,
    required String certificateType,
    required String annualBudget,
    required String desiredMajor,
    String? notes,
  }) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) throw StateError(app.t('يجب تسجيل الدخول', 'Please sign in'));

    final summary = app.t(
      'استفسار جديد\nالمجموع: $highSchoolScore%\nالشهادة: $certificateType\nالميزانية: $annualBudget ج.م\nالتخصص: $desiredMajor',
      'New inquiry\nScore: $highSchoolScore%\nCertificate: $certificateType\nBudget: $annualBudget EGP\nMajor: $desiredMajor',
    );

    await _db.collection('application_requests').add({
      'studentId': uid,
      'studentName': fullName,
      'requestType': 'lead',
      'phone': phone.trim(),
      'email': email.trim(),
      'highSchoolScore': highSchoolScore.trim(),
      'certificateType': certificateType,
      'annualBudget': annualBudget.trim(),
      'desiredMajor': desiredMajor.trim(),
      'message': notes?.trim() ?? '',
      'status': 'new',
      'createdAt': FieldValue.serverTimestamp(),
    });

    await ChatService.instance.sendStudentMessage(
      threadId: uid,
      senderId: uid,
      studentName: fullName,
      text: '📋 $summary${notes != null && notes.trim().isNotEmpty ? '\n${notes.trim()}' : ''}',
    );
  }
}
