import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../core/l10n/app_locale.dart';

/// إشعارات داخل التطبيق (مركز الإشعارات).
class UserNotificationService {
  UserNotificationService._();
  static final UserNotificationService instance = UserNotificationService._();

  final _db = FirebaseFirestore.instance;

  Stream<QuerySnapshot<Map<String, dynamic>>> watchForCurrentUser() {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return const Stream.empty();
    return _db
        .collection('user_notifications')
        .where('userId', isEqualTo: uid)
        .orderBy('createdAt', descending: true)
        .limit(50)
        .snapshots();
  }

  Stream<int> watchUnreadCount() {
    return watchForCurrentUser().map((s) {
      return s.docs.where((d) => d.data()['read'] != true).length;
    });
  }

  Future<void> markRead(String id) async {
    await _db.collection('user_notifications').doc(id).update({'read': true});
  }

  Future<void> markAllRead() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    final snap = await _db
        .collection('user_notifications')
        .where('userId', isEqualTo: uid)
        .where('read', isEqualTo: false)
        .get();
    final batch = _db.batch();
    for (final doc in snap.docs) {
      batch.update(doc.reference, {'read': true});
    }
    await batch.commit();
  }

  Future<void> notifyUser({
    required String userId,
    required String titleAr,
    required String titleEn,
    required String bodyAr,
    required String bodyEn,
    required String type,
    String? linkId,
  }) async {
    await _db.collection('user_notifications').add({
      'userId': userId,
      'titleAr': titleAr,
      'titleEn': titleEn,
      'bodyAr': bodyAr,
      'bodyEn': bodyEn,
      'type': type,
      if (linkId != null) 'linkId': linkId,
      'read': false,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  String title(Map<String, dynamic> data) =>
      app.isArabic ? data['titleAr']?.toString() ?? '' : data['titleEn']?.toString() ?? data['titleAr']?.toString() ?? '';

  String body(Map<String, dynamic> data) =>
      app.isArabic ? data['bodyAr']?.toString() ?? '' : data['bodyEn']?.toString() ?? data['bodyAr']?.toString() ?? '';
}
