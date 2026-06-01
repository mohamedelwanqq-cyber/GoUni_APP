import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../core/l10n/app_locale.dart';
import '../core/l10n/app_strings.dart';
import 'application_progress_service.dart';

class UrgentService {
  UrgentService._();
  static final UrgentService instance = UrgentService._();

  final _db = FirebaseFirestore.instance;

  Future<void> requestUrgent({
    required String studentName,
    String? message,
    required Map<String, dynamic>? application,
  }) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) throw StateError(AppStrings.notAuthenticated);

    final eligibility = ApplicationProgressService.urgentEligibility(
      application,
    );
    if (!eligibility.canRequest) {
      throw StateError(eligibility.message());
    }

    final pending = await _db
        .collection('urgent_requests')
        .where('studentId', isEqualTo: uid)
        .where('status', isEqualTo: 'pending')
        .limit(1)
        .get();
    if (pending.docs.isNotEmpty) {
      throw StateError(
        app.isArabic
            ? 'لديك طلب استعجال قيد المراجعة'
            : 'You already have a pending urgent request',
      );
    }

    await _db.collection('urgent_requests').add({
      'studentId': uid,
      'studentName': studentName,
      'message': message ?? 'طلب استعجال — يرجى مراجعة الأوراق',
      'status': 'pending',
      'createdAt': FieldValue.serverTimestamp(),
      'read': false,
    });
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> watchPendingForAdmin() {
    return _db
        .collection('urgent_requests')
        .where('status', isEqualTo: 'pending')
        .snapshots();
  }

  Future<void> markHandled(String requestId) async {
    await _db.collection('urgent_requests').doc(requestId).update({
      'status': 'handled',
      'handledAt': FieldValue.serverTimestamp(),
    });
  }
}
