import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'core/constants/auth_config.dart';
import 'core/l10n/app_locale.dart';
import 'core/utils/date_format_util.dart';
import 'firebase_options.dart';
import 'services/push_notification_service.dart';
import 'services/email_otp_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await app.loadFromStorage();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await ensureDateLocales();

  if (kIsWeb) {
    FirebaseFirestore.instance.settings = const Settings(
      persistenceEnabled: false,
    );
  }

  if (kDebugMode && kUseFunctionsEmulator) {
    FirebaseFunctions.instanceFor(region: 'us-central1').useFunctionsEmulator(
      kFunctionsEmulatorHost,
      kFunctionsEmulatorPort,
    );
  }

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ),
  );
  
  // Enable dev mode for OTP (simple, free, works immediately)
  EmailOtpService.instance.enableDevMode();
  
  runApp(const ProviderScope(child: GoUniApp()));

  // لا نعطل أول إطار — الإشعارات بعد ما التطبيق يظهر
  WidgetsBinding.instance.addPostFrameCallback((_) {
    PushNotificationService.instance.init();
  });
}
