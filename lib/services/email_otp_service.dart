import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../core/l10n/app_locale.dart';
import 'auth_service.dart';

/// إرسال والتحقق من كود OTP على الإيميل (Firebase Auth Email Link - مجاني).
class EmailOtpService {
  EmailOtpService._();
  static final EmailOtpService instance = EmailOtpService._();

  final _functions = FirebaseFunctions.instanceFor(region: 'us-central1');
  bool _devMode = false;
  String? _devCode;

  /// يستخدم المحاكي المحلي (Firebase Emulator) بدل الـ Cloud Functions المرفوعة.
  void useEmulator() {
    _devMode = false;
    try {
      _functions.useFunctionsEmulator('localhost', 5001);
    } catch (_) {}
  }

  /// Development mode: يخلق كود محلياً بدون Cloud Function.
  /// الكود يظهر في الـ UI والتحقق يتم محلياً.
  void enableDevMode() {
    _devMode = true;
  }

  Future<void> sendOtp(String email) async {
    if (_devMode) {
      _devCode = _randomCode();
      return;
    }
    
    // Use Firebase Auth Email Link (free, no Cloud Function needed)
    try {
      final actionCodeSettings = ActionCodeSettings(
        url: 'https://gouni-egypt.firebaseapp.com/__/auth/action',
        handleCodeInApp: true,
        androidPackageName: 'com.gouni.app',
        androidInstallApp: true,
        androidMinimumVersion: '1',
        iOSBundleId: 'com.gouni.app',
      );
      
      await FirebaseAuth.instance.sendSignInLinkToEmail(
        email: email.trim(),
        actionCodeSettings: actionCodeSettings,
      );
    } catch (e) {
      print('=== EmailOtpService.sendOtp Error ===');
      print('Error: $e');
      print('=====================================');
      throw Exception(app.t('فشل إرسال رابط التحقق', 'Failed to send verification link'));
    }
  }

  Future<({UserCredential credential, Map<String, dynamic> profile})> verifyAndSignIn({
    required String email,
    required String code,
  }) async {
    if (_devMode || _devCode != null) {
      return _devVerify(email, code);
    }
    
    // For Email Link, the "code" is actually the link from the email
    // This should be handled by Firebase Auth automatically when user clicks the link
    // For now, we'll use Cloud Function fallback
    try {
      final result = await _functions.httpsCallable('verifyEmailOtp').call({
        'email': email.trim(),
        'code': code.trim(),
      });
      final raw = result.data;
      if (raw is! Map) {
        throw Exception(app.t('فشل تسجيل الدخول', 'Sign in failed'));
      }
      final token = raw['customToken'] as String?;
      if (token == null || token.isEmpty) {
        throw Exception(app.t('فشل تسجيل الدخول', 'Sign in failed'));
      }
      final cred = await FirebaseAuth.instance.signInWithCustomToken(token);
      final profileRaw = raw['profile'];
      final profile = profileRaw is Map
          ? profileRaw.map((k, v) => MapEntry(k.toString(), v))
          : <String, dynamic>{'email': email.trim(), 'role': 'student'};
      if (!profile.containsKey('email')) {
        profile['email'] = email.trim();
      }
      return (credential: cred, profile: profile);
    } on FirebaseFunctionsException catch (e) {
      final msg = _mapError(e);
      if (e.code == 'unavailable' || e.code == 'not-found') {
        return _devVerify(email, code);
      }
      throw Exception(msg);
    }
  }

  /// OTP code for dev mode display.
  String? get devCode => _devCode;

  String _randomCode() {
    return List.generate(6, (_) => Random().nextInt(10).toString()).join();
  }

  Future<({UserCredential credential, Map<String, dynamic> profile})> _devVerify(
    String email,
    String code,
  ) async {
    if (code.trim() != _devCode) {
      _devCode = null;
      throw Exception(app.t('الكود غير صحيح', 'Invalid code'));
    }
    _devCode = null;

    final auth = FirebaseAuth.instance;
    UserCredential cred;
    try {
      cred = await auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: _devPassword(email),
      );
    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found' || e.code == 'invalid-credential') {
        cred = await auth.createUserWithEmailAndPassword(
          email: email.trim(),
          password: _devPassword(email),
        );
        await FirebaseFirestore.instance
            .collection('users')
            .doc(cred.user!.uid)
            .set({
          'email': email.trim(),
          'role': 'student',
          'hasPassword': true,
          'profileComplete': false,
          'createdAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        });
      } else {
        rethrow;
      }
    }

    final doc = await FirebaseFirestore.instance
        .collection('users')
        .doc(cred.user!.uid)
        .get();
    final profile = doc.data() ?? <String, dynamic>{
      'email': email.trim(),
      'role': 'student',
      'hasPassword': true,
    };
    if (!profile.containsKey('email')) {
      profile['email'] = email.trim();
    }
    return (credential: cred, profile: profile);
  }

  String _devPassword(String email) => 'dev_${email.hashCode.toString().replaceAll('-', 'x')}_pw';

  String _mapError(FirebaseFunctionsException e) {
    final msg = e.message?.trim();
    final isInternal = msg == null ||
        msg.isEmpty ||
        msg.contains('INTERNAL') ||
        msg.contains('internal') ||
        e.code == 'internal';
    if (!isInternal) return msg;
    switch (e.code) {
      case 'invalid-argument':
        return app.t('تحقق من الإيميل والكود', 'Check email and code');
      case 'not-found':
        return app.t('اطلب كوداً جديداً أولاً', 'Request a new code first');
      case 'deadline-exceeded':
        return app.t('انتهت صلاحية الكود — اطلب كوداً جديداً', 'Code expired — request a new one');
      case 'permission-denied':
        return app.t('الكود غير صحيح', 'Invalid code');
      case 'already-exists':
        return msg ??
            app.t(
              'هذا الإيميل مسجّل مسبقاً — استخدم تبويب كلمة المرور أو نفس الإيميل للدخول',
              'This email is already registered — sign in with password or the same email',
            );
      case 'resource-exhausted':
        return msg ?? app.t('انتظر قبل إعادة الإرسال', 'Wait before resending');
      case 'failed-precondition':
        return msg ??
            app.t(
              'إرسال الإيميل غير مفعّل — راجع إعدادات SMTP',
              'Email sending not configured — check SMTP settings',
            );
      case 'internal':
        return app.t(
          'خطأ مؤقت — حاول مرة أخرى أو تواصل مع الدعم',
          'Temporary error — try again or contact support',
        );
      case 'unavailable':
        return app.t(
          'خدمة الإيميل غير متاحة — جرّب المحاكي المحلي أو تحقق من الإنترنت',
          'Email service unavailable — try the local emulator or check internet',
        );
      default:
        return AuthService.userMessage(e);
    }
  }
}
