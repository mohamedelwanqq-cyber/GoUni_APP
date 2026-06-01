import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:workmanager/workmanager.dart';

import '../firebase_options.dart';
import 'admin_request_service.dart';

/// 📱 صلاحية Android: background task (متكرر كل 15 د)
const kAdminBackgroundTask = 'gouni_admin_check_requests';

/// callbackDispatcher: بتتنفذ في isolate منفصل (مش محتاج Flutter context).
@pragma('vm:entry-point')
void adminBackgroundCallback() {
  Workmanager().executeTask((task, inputData) async {
    if (task != kAdminBackgroundTask) return Future.value(false);

    try {
      await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
    } catch (_) {
      return Future.value(false);
    }

    final db = FirebaseFirestore.instance;
    final snap = await db
        .collection('application_requests')
        .where('status', isEqualTo: 'new')
        .orderBy('createdAt', descending: true)
        .limit(5)
        .get();

    if (snap.docs.isEmpty) return Future.value(false);

    final local = FlutterLocalNotificationsPlugin();
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const ios = DarwinInitializationSettings();
    await local.initialize(const InitializationSettings(android: android, iOS: ios));

    final count = snap.docs.length;
    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        'gouni_admin',
        'GoUni Admin',
        importance: Importance.high,
        priority: Priority.high,
      ),
      iOS: DarwinNotificationDetails(),
    );
    await local.show(
      0,
      count > 1 ? '$count طلبات جديدة' : 'طلب جديد',
      count > 1
          ? 'يوجد $count طلبات جديدة غير معينة'
          : '${snap.docs.first.data()['studentName'] ?? 'طالب'} — طلب تقديم جديد',
      details,
    );

    return Future.value(true);
  });
}

/// تسجيل الـ background task بعد ما الأدمن يسجل دخول.
class AdminBackgroundService {
  AdminBackgroundService._();
  static final AdminBackgroundService instance = AdminBackgroundService._();

  bool _registered = false;

  Future<void> register() async {
    if (_registered || kIsWeb) return;
    _registered = true;
    await Workmanager().initialize(adminBackgroundCallback, isInDebugMode: false);
    await Workmanager().registerPeriodicTask(
      kAdminBackgroundTask,
      kAdminBackgroundTask,
      frequency: const Duration(minutes: 15),
      constraints: Constraints(networkType: NetworkType.connected),
    );
  }

  void cancel() {
    if (kIsWeb) return;
    _registered = false;
    Workmanager().cancelByUniqueName(kAdminBackgroundTask);
  }
}
