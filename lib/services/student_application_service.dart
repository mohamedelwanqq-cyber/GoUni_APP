import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../core/constants/application_fees.dart';
import '../core/l10n/app_locale.dart';
import 'chat_service.dart';
import 'document_service.dart';

class ApplyToUniversityResult {
  final String applicationId;
  final String paymentId;
  final int serviceFee;

  const ApplyToUniversityResult({
    required this.applicationId,
    required this.paymentId,
    required this.serviceFee,
  });
}

/// Student-initiated university applications + office notification.
class StudentApplicationService {
  StudentApplicationService._();
  static final StudentApplicationService instance = StudentApplicationService._();

  final _db = FirebaseFirestore.instance;

  /// Returns application + payment ids. Throws [StateError] with Arabic/English message on duplicate.
  Future<ApplyToUniversityResult> applyToUniversity({
    required String universityId,
    required String universityNameAr,
    required String universityNameEn,
    required String majorAr,
    required String majorEn,
    required String studentName,
    required int serviceFee,
    String? studentMessage,
  }) async {
    final universityName = app.isArabic ? universityNameAr : universityNameEn;
    final major = app.isArabic ? majorAr : majorEn;
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) throw StateError(app.t('يجب تسجيل الدخول', 'Please sign in'));

    final majorNorm = major.trim();
    if (majorNorm.isEmpty) {
      throw StateError(app.t('اختر التخصص', 'Choose a major'));
    }

    final existing = await _db
        .collection('applications')
        .where('studentId', isEqualTo: uid)
        .get();

    final duplicate = existing.docs.any((d) {
      final data = d.data();
      final sameUni = data['universityId']?.toString() == universityId ||
          (data['universityName']?.toString().trim() == universityName.trim() &&
              universityId.isEmpty);
      final sameMajor =
          (data['major']?.toString().trim().toLowerCase() ?? '') == majorNorm.toLowerCase();
      return sameUni && sameMajor;
    });

    if (duplicate) {
      throw StateError(
        app.t(
          'لديك تقديم مسجّل على هذا التخصص مسبقاً',
          'You already applied for this major',
        ),
      );
    }

    final appRef = await _db.collection('applications').add({
      'studentId': uid,
      'studentName': studentName,
      'universityId': universityId,
      'universityName': universityName.trim(),
      'universityNameAr': universityNameAr.trim(),
      'universityNameEn': universityNameEn.trim().isNotEmpty
          ? universityNameEn.trim()
          : universityNameAr.trim(),
      'major': majorNorm,
      'majorAr': majorAr.trim(),
      'majorEn': majorEn.trim().isNotEmpty ? majorEn.trim() : majorAr.trim(),
      'serviceFee': serviceFee,
      'status': 'pending',
      'completion': 0,
      'source': 'student',
      if (studentMessage != null && studentMessage.trim().isNotEmpty)
        'studentMessage': studentMessage.trim(),
      'step1': false,
      'step2': false,
      'step3': false,
      'step4': false,
      'step5': false,
      'createdAt': FieldValue.serverTimestamp(),
    });

    await DocumentService.instance.ensureRequiredDocumentsForApplication(appRef.id);

    final paymentLabel = ApplicationFees.paymentLabel(
      majorName: majorNorm,
      universityName: universityName.trim(),
    );

    final paymentRef = await _db.collection('payments').add({
      'studentId': uid,
      'applicationId': appRef.id,
      'universityId': universityId,
      'label': paymentLabel,
      'labelAr': ApplicationFees.paymentLabel(
        majorName: majorAr.trim(),
        universityName: universityNameAr.trim(),
      ),
      'labelEn': ApplicationFees.paymentLabel(
        majorName: majorEn.trim().isNotEmpty ? majorEn.trim() : majorAr.trim(),
        universityName: universityNameEn.trim().isNotEmpty
            ? universityNameEn.trim()
            : universityNameAr.trim(),
      ),
      'amount': serviceFee,
      'status': 'required',
      'type': 'application_service',
      'createdAt': FieldValue.serverTimestamp(),
    });

    final chatText = _buildAdminNotification(
      universityNameAr: universityNameAr,
      universityNameEn: universityNameEn,
      majorAr: majorAr,
      majorEn: majorEn,
      serviceFee: serviceFee,
      studentMessage: studentMessage,
    );

    await ChatService.instance.sendStudentMessage(
      threadId: uid,
      senderId: uid,
      studentName: studentName,
      text: chatText,
    );

    await _db.collection('application_requests').add({
      'studentId': uid,
      'studentName': studentName,
      'applicationId': appRef.id,
      'universityId': universityId,
      'universityName': universityName.trim(),
      'universityNameAr': universityNameAr.trim(),
      'universityNameEn': universityNameEn.trim().isNotEmpty
          ? universityNameEn.trim()
          : universityNameAr.trim(),
      'major': majorNorm,
      'majorAr': majorAr.trim(),
      'majorEn': majorEn.trim().isNotEmpty ? majorEn.trim() : majorAr.trim(),
      'serviceFee': serviceFee,
      'message': studentMessage?.trim() ?? '',
      'status': 'new',
      'createdAt': FieldValue.serverTimestamp(),
    });

    return ApplyToUniversityResult(
      applicationId: appRef.id,
      paymentId: paymentRef.id,
      serviceFee: serviceFee,
    );
  }

  String _buildAdminNotification({
    required String universityNameAr,
    required String universityNameEn,
    required String majorAr,
    required String majorEn,
    required int serviceFee,
    String? studentMessage,
  }) {
    final uni = app.isArabic ? universityNameAr : universityNameEn;
    final maj = app.isArabic ? majorAr : majorEn;
    final feeLine = app.t(
      'رسوم الخدمة: ${ApplicationFees.formatAmount(serviceFee)}',
      'Service fee: ${ApplicationFees.formatAmount(serviceFee)}',
    );
    final base = app.t(
      '🎓 طلب تقديم جديد\nالجامعة: $uni\nالتخصص: $maj\n$feeLine',
      '🎓 New application request\nUniversity: $uni\nMajor: $maj\n$feeLine',
    );
    final msg = studentMessage?.trim();
    if (msg == null || msg.isEmpty) {
      return '$base\n${app.t('يرجى التواصل معي لاستكمال الملف', 'Please contact me to complete my file')}';
    }
    return '$base\n${app.t('رسالتي', 'My message')}: $msg';
  }
}
