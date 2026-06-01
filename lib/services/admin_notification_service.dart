import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:google_fonts/google_fonts.dart';

import '../core/constants/app_colors.dart';
import '../core/l10n/app_locale.dart';
import '../core/l10n/localized_field.dart';
import 'admin_background_service.dart';
import 'admin_request_service.dart';

/// تنبيه صوتي + SnackBar + Local Notification عند وصول طلب تقديم جديد.
class AdminNotificationService {
  AdminNotificationService._();
  static final AdminNotificationService instance = AdminNotificationService._();

  final Set<String> _knownIds = {};
  bool _ready = false;
  StreamSubscription? _sub;
  BuildContext? _context;
  FlutterLocalNotificationsPlugin? _local;

  void _ensureLocal() {
    if (_local != null) return;
    _local = FlutterLocalNotificationsPlugin();
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const ios = DarwinInitializationSettings();
    _local!.initialize(const InitializationSettings(android: android, iOS: ios));
  }

  void attach(BuildContext context) {
    _context = context;
    _sub?.cancel();
    _sub = AdminRequestService.instance.watchNewRequests().listen(_onSnapshot);
    AdminBackgroundService.instance.register();
  }

  void detach() {
    _sub?.cancel();
    _sub = null;
    _context = null;
    _ready = false;
    _knownIds.clear();
  }

  void _onSnapshot(QuerySnapshot<Map<String, dynamic>> snapshot) {
    for (final doc in snapshot.docs) {
      if (!_knownIds.contains(doc.id)) {
        if (_ready) {
          _alertNew(doc.data());
        }
        _knownIds.add(doc.id);
      }
    }
    _ready = true;
  }

  void _alertNew(Map<String, dynamic> data) {
    SystemSound.play(SystemSoundType.alert);
    final name = data['studentName']?.toString() ?? '';
    final uni = L10n.applicationUniversity(data);
    final major = L10n.applicationMajor(data);
    final title = app.t('طلب جديد', 'New request');
    final body = app.t('$name — $uni / $major', '$name — $uni / $major');

    _ensureLocal();
    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        'gouni_admin',
        'GoUni Admin',
        importance: Importance.high,
        priority: Priority.high,
      ),
      iOS: DarwinNotificationDetails(),
    );
    _local?.show(DateTime.now().millisecondsSinceEpoch ~/ 1000, title, body, details);

    final ctx = _context;
    if (ctx == null || !ctx.mounted) return;
    ScaffoldMessenger.of(ctx).showSnackBar(
      SnackBar(
        backgroundColor: kGold,
        duration: const Duration(seconds: 6),
        content: Text(
          '🔔 $title: $body',
          style: GoogleFonts.cairo(color: kNavy, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}
