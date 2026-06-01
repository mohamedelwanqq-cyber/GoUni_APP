import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../core/l10n/app_locale.dart';
import '../core/l10n/localized_field.dart';
import 'user_notification_service.dart';

/// FCM token + تنبيهات محلية عند تغيّر الحالة (بدون بوابة دفع).
class PushNotificationService {
  PushNotificationService._();
  static final PushNotificationService instance = PushNotificationService._();

  final _messaging = FirebaseMessaging.instance;
  final _local = FlutterLocalNotificationsPlugin();
  final Map<String, String> _lastAppStatus = {};
  bool _listening = false;

  Future<void> init() async {
    if (kIsWeb) {
      await _saveToken();
      return;
    }

    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const ios = DarwinInitializationSettings();
    await _local.initialize(
      const InitializationSettings(android: android, iOS: ios),
    );

    await _messaging.requestPermission();
    await _saveToken();
    _messaging.onTokenRefresh.listen((_) => _saveToken());

    FirebaseMessaging.onMessage.listen((msg) {
      final n = msg.notification;
      if (n != null) {
        _showLocal(n.title ?? 'GoUni', n.body ?? '');
      }
    });
  }

  Future<void> _saveToken() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    try {
      final token = await _messaging.getToken();
      if (token == null) return;
      await FirebaseFirestore.instance.collection('users').doc(uid).set(
        {'fcmToken': token, 'fcmUpdatedAt': FieldValue.serverTimestamp()},
        SetOptions(merge: true),
      );
    } catch (_) {}
  }

  void startApplicationWatch() {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null || _listening) return;
    _listening = true;

    FirebaseFirestore.instance
        .collection('applications')
        .where('studentId', isEqualTo: uid)
        .snapshots()
        .listen((snap) async {
      for (final doc in snap.docs) {
        final data = doc.data();
        final status = data['status']?.toString() ?? 'pending';
        final prev = _lastAppStatus[doc.id];
        _lastAppStatus[doc.id] = status;
        if (prev != null && prev != status) {
          final uni = L10n.applicationUniversity(data);
          final titleAr = 'تحديث حالة التقديم';
          final titleEn = 'Application status updated';
          final bodyAr = '$uni: ${_statusAr(status)}';
          final bodyEn = '$uni: $status';
          await UserNotificationService.instance.notifyUser(
            userId: uid,
            titleAr: titleAr,
            titleEn: titleEn,
            bodyAr: bodyAr,
            bodyEn: bodyEn,
            type: 'application_status',
            linkId: doc.id,
          );
          if (!kIsWeb) {
            _showLocal(
              app.isArabic ? titleAr : titleEn,
              app.isArabic ? bodyAr : bodyEn,
            );
          }
        }
      }
    });
  }

  String _statusAr(String s) {
    switch (s) {
      case 'accepted':
        return 'مقبول';
      case 'rejected':
        return 'مرفوض';
      case 'reviewing':
        return 'قيد المراجعة';
      default:
        return 'قيد الانتظار';
    }
  }

  Future<void> _showLocal(String title, String body) async {
    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        'gouni_main',
        'GoUni',
        importance: Importance.high,
        priority: Priority.high,
      ),
      iOS: DarwinNotificationDetails(),
    );
    await _local.show(
      DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title,
      body,
      details,
    );
  }

  void reset() {
    _listening = false;
    _lastAppStatus.clear();
  }
}
