import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/constants/required_documents.dart';
import '../core/l10n/app_locale.dart';

/// Auto completion % + urgent-button rules for application timeline.
class ApplicationProgressService {
  ApplicationProgressService._();
  static final ApplicationProgressService instance = ApplicationProgressService._();

  final _db = FirebaseFirestore.instance;

  static const _uploadedStatuses = {'uploaded', 'done', 'review'};

  /// 30% profile · 35% uploaded docs · 35% admin steps (each step 7%).
  static int computeCompletion({
    required Map<String, dynamic> application,
    required int uploadedDocsCount,
    required bool profileComplete,
  }) {
    final profilePart = profileComplete ? 30 : 0;
    final docPart = ((uploadedDocsCount.clamp(0, 5) / 5) * 35).round();
    final stepsDone = [1, 2, 3, 4, 5].where((n) => application['step$n'] == true).length;
    final stepPart = ((stepsDone / 5) * 35).round();
    return (profilePart + docPart + stepPart).clamp(0, 100);
  }

  static int countUploadedFromSnapshot(
    Iterable<QueryDocumentSnapshot<Map<String, dynamic>>> docs,
  ) {
    final requiredTypes = kRequiredDocuments.map((r) => r.docType).toSet();
    var count = 0;
    for (final d in docs) {
      final type = d.data()['docType'] as String?;
      if (type == null || !requiredTypes.contains(type)) continue;
      final status = d.data()['status']?.toString() ?? '';
      final hasFile = (d.data()['fileUrl']?.toString() ?? '').isNotEmpty;
      if (_uploadedStatuses.contains(status) || hasFile) count++;
    }
    return count;
  }

  Future<int> countUploadedDocs(String? studentId) async {
    if (studentId == null || studentId.isEmpty) return 0;
    final snap = await _db
        .collection('documents')
        .where('studentId', isEqualTo: studentId)
        .get();
    return countUploadedFromSnapshot(snap.docs);
  }

  Future<void> syncForStudent(
    String studentId, {
    bool profileComplete = true,
  }) async {
    final apps = await _db
        .collection('applications')
        .where('studentId', isEqualTo: studentId)
        .get();
    if (apps.docs.isEmpty) return;

    final uploaded = await countUploadedDocs(studentId);
    for (final doc in apps.docs) {
      final appData = doc.data();
      final completion = computeCompletion(
        application: appData,
        uploadedDocsCount: uploaded,
        profileComplete: profileComplete,
      );
      if ((appData['completion'] as int?) != completion) {
        await doc.reference.update({'completion': completion});
      }
    }
  }

  static UrgentEligibility urgentEligibility(Map<String, dynamic>? application) {
    if (application == null) {
      return UrgentEligibility(
        canRequest: false,
        dismissCard: true,
        messageAr: 'لا يوجد ملف تقديم بعد',
        messageEn: 'No application on file yet',
      );
    }

    final status = application['status']?.toString() ?? '';
    if (status == 'accepted' || status == 'rejected') {
      return UrgentEligibility(
        canRequest: false,
        dismissCard: true,
      );
    }

    if (application['step1'] != true) {
      return UrgentEligibility(
        canRequest: false,
        messageAr: 'يُفعّل بعد استلام المكتب لأوراقك (الخطوة الأولى)',
        messageEn: 'Available after the office marks documents as received',
      );
    }

    if (application['step2'] == true) {
      return UrgentEligibility(
        canRequest: false,
        messageAr: 'الملف قيد المراجعة — لا حاجة للاستعجال الآن',
        messageEn: 'Your file is already under review',
      );
    }

    final step1At = _readTimestamp(application['step1At']);
    if (step1At == null) {
      return UrgentEligibility(
        canRequest: false,
        messageAr: 'بانتظار تسجيل وقت استلام الأوراق من الإدارة',
        messageEn: 'Waiting for admin to record document receipt time',
      );
    }

    const wait = Duration(hours: 24);
    final elapsed = DateTime.now().difference(step1At);
    if (elapsed < wait) {
      final left = wait - elapsed;
      return UrgentEligibility(
        canRequest: false,
        remaining: left,
        messageAr: 'يتاح الاستعجال بعد ${_formatDurationAr(left)}',
        messageEn: 'Urgent available in ${_formatDurationEn(left)}',
      );
    }

    return const UrgentEligibility(canRequest: true);
  }

  static DateTime? _readTimestamp(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    return null;
  }

  static String _formatDurationAr(Duration d) {
    if (d.inHours >= 1) return '${d.inHours} ساعة';
    return '${d.inMinutes} دقيقة';
  }

  static String _formatDurationEn(Duration d) {
    if (d.inHours >= 1) return '${d.inHours}h';
    return '${d.inMinutes}m';
  }

  /// Call before saving admin step checkboxes.
  static Map<String, dynamic> applyStepTimestamps({
    required Map<String, dynamic> previous,
    required Map<String, dynamic> current,
  }) {
    final out = Map<String, dynamic>.from(current);
    for (var n = 1; n <= 5; n++) {
      final key = 'step$n';
      final atKey = 'step${n}At';
      final now = current[key] == true;
      final was = previous[key] == true;
      if (now && !was) {
        out[atKey] = FieldValue.serverTimestamp();
      } else if (!now && was) {
        out[atKey] = FieldValue.delete();
      }
    }
    if (out['step1'] == true && out['step1At'] == null && previous['step1At'] == null) {
      out['step1At'] = FieldValue.serverTimestamp();
    }
    return out;
  }
}

class UrgentEligibility {
  final bool canRequest;
  final bool dismissCard;
  final String? messageAr;
  final String? messageEn;
  final Duration? remaining;

  const UrgentEligibility({
    required this.canRequest,
    this.dismissCard = false,
    this.messageAr,
    this.messageEn,
    this.remaining,
  });

  String message() {
    if (app.isArabic) return messageAr ?? messageEn ?? '';
    return messageEn ?? messageAr ?? '';
  }
}
