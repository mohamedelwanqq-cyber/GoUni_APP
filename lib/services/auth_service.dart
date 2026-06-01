import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../core/l10n/app_locale.dart';
import '../core/l10n/app_strings.dart';

/// Email + password authentication.
class EmailAlreadyRegisteredException implements Exception {
  final String message;
  EmailAlreadyRegisteredException([
    this.message = 'هذا الإيميل مسجّل مسبقاً — سجّل دخول بنفس الإيميل',
  ]);
  @override
  String toString() => message;
}

class PhoneAlreadyRegisteredException implements Exception {
  final String message;
  PhoneAlreadyRegisteredException([
    this.message = 'رقم الموبايل مسجّل مسبقاً — لا يمكن استخدامه مرتين',
  ]);
  @override
  String toString() => message;
}

class NationalIdAlreadyRegisteredException implements Exception {
  final String message;
  NationalIdAlreadyRegisteredException([
    this.message = 'الرقم القومي مسجّل مسبقاً — لا يمكن استخدامه مرتين',
  ]);
  @override
  String toString() => message;
}

class AuthService {
  AuthService._();
  static final AuthService instance = AuthService._();

  final _auth = FirebaseAuth.instance;
  final _db = FirebaseFirestore.instance;

  static String normalizeEmail(String input) => input.trim().toLowerCase();

  static String emailRegistryId(String email) {
    return normalizeEmail(email).replaceAll(RegExp(r'[^a-z0-9]'), '_');
  }

  /// هل الإيميل مربوط بحساب طالب آخر؟
  Future<bool> isEmailTakenByOther(String email, String currentUid) async {
    final id = emailRegistryId(email);
    final reg = await _db.collection('email_registry').doc(id).get();
    if (!reg.exists) return false;
    return reg.data()?['userId']?.toString() != currentUid;
  }

  Future<UserCredential> signInWithEmail(String email, String password) {
    return _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  /// يرسل رابط إعادة تعيين كلمة المرور إلى الإيميل (Firebase Auth).
  Future<void> sendPasswordResetEmail(String email) {
    final normalized = normalizeEmail(email);
    if (normalized.isEmpty || !normalized.contains('@')) {
      throw FirebaseAuthException(
        code: 'invalid-email',
        message: app.t('أدخل بريداً إلكترونياً صحيحاً', 'Enter a valid email'),
      );
    }
    return _auth.sendPasswordResetEmail(email: normalized);
  }

  Future<Map<String, dynamic>?> getUserProfile(String uid) {
    return getUserProfileWithRetry(uid);
  }

  /// يتجنب خطأ Firestore على الويب بعد custom token مباشرة.
  Future<Map<String, dynamic>?> getUserProfileWithRetry(
    String uid, {
    int attempts = 3,
    bool forceServer = false,
  }) async {
    Object? lastError;
    for (var i = 0; i < attempts; i++) {
      if (i > 0) {
        await Future.delayed(Duration(milliseconds: 200 + i * 150));
      }
      try {
        final useServer = forceServer || i > 0;
        final doc = await _db
            .collection('users')
            .doc(uid)
            .get(useServer ? const GetOptions(source: Source.server) : null);
        if (!doc.exists) return null;
        return doc.data();
      } catch (e) {
        lastError = e;
        final text = e.toString();
        final retryable =
            text.contains('INTERNAL ASSERTION') ||
            text.contains('unavailable') ||
            text.contains('deadline-exceeded');
        if (!retryable) rethrow;
      }
    }
    if (lastError != null) throw lastError;
    return null;
  }

  Future<void> signOut() => _auth.signOut();

  Future<UserCredential> signInWithCustomToken(String token) {
    return _auth.signInWithCustomToken(token);
  }

  /// بعد أول دخول بـ OTP — يضبط كلمة مرور للدخول لاحقاً من تبويب «كلمة مرور».
  Future<void> setAccountPassword(String password) async {
    final user = _auth.currentUser;
    if (user == null) throw StateError(AppStrings.notAuthenticated);
    if (password.length < 6) {
      throw FirebaseAuthException(
        code: 'weak-password',
        message: app.t(
          'كلمة المرور 6 أحرف على الأقل',
          'Password must be at least 6 characters',
        ),
      );
    }
    await user.updatePassword(password);
    final email = normalizeEmail(user.email ?? '');
    await _db.collection('users').doc(user.uid).set({
      'hasPassword': true,
      if (email.isNotEmpty) 'email': email,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
    if (email.isNotEmpty) {
      final taken = await isEmailTakenByOther(email, user.uid);
      if (taken) throw EmailAlreadyRegisteredException();
      await _db.collection('email_registry').doc(emailRegistryId(email)).set({
        'userId': user.uid,
        'email': email,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    }
  }

  static bool hasPasswordSet(Map<String, dynamic>? data) {
    if (data == null) return false;
    return data['hasPassword'] == true;
  }

  static String normalizeEgyptPhone(String input) {
    var p = input.replaceAll(RegExp(r'\s+'), '');
    if (p.startsWith('+')) return p;
    if (p.startsWith('0')) return '+20${p.substring(1)}';
    if (p.startsWith('20')) return '+$p';
    return '+20$p';
  }

  static Object unwrapError(Object error) {
    if (error is Error && error.toString().contains('converted Future')) {
      try {
        final inner = (error as dynamic).error;
        if (inner != null) {
          return unwrapError(inner as Object);
        }
      } catch (_) {}
    }
    return error;
  }

  static String userMessage(Object error) {
    error = unwrapError(error);
    if (error is EmailAlreadyRegisteredException) {
      return error.message;
    }
    if (error is PhoneAlreadyRegisteredException) {
      return error.message;
    }
    if (error is NationalIdAlreadyRegisteredException) {
      return error.message;
    }
    if (error is ArgumentError && error.message == 'invalid_national_id') {
      return app.t('الرقم القومي 14 رقماً', 'National ID must be 14 digits');
    }
    if (error is FirebaseAuthException) {
      return friendlyAuthError(error);
    }
    if (error is FirebaseException) {
      switch (error.code) {
        case 'phone-already-registered':
          return PhoneAlreadyRegisteredException().message;
        case 'national-id-already-registered':
          return NationalIdAlreadyRegisteredException().message;
        case 'email-already-registered':
          return EmailAlreadyRegisteredException().message;
      }
      return friendlyFirebaseError(error);
    }
    var text = error.toString().trim();
    if (text.startsWith('Exception: ')) {
      text = text.substring('Exception: '.length).trim();
    }
    text = text.replaceFirst(RegExp(r'^\[[^\]]+\]\s*'), '');
    if (text.contains('INTERNAL ASSERTION FAILED')) {
      return app.t(
        'خطأ مؤقت — انتظر ثانية وأعد المحاولة',
        'Temporary error — wait a moment and try again',
      );
    }
    if (text.contains('converted Future')) {
      return app.t(
        'حدث خطأ أثناء الحفظ — جرّب مرة أخرى',
        'Something went wrong while saving — try again',
      );
    }
    if (text.contains('permission-denied')) {
      return app.t(
        'تعذّر حفظ بياناتك — سجّل خروج وادخل من جديد',
        'Could not save your data — sign out and sign in again',
      );
    }
    return text.isEmpty ? app.t('حدث خطأ', 'Something went wrong') : text;
  }

  static String friendlyAuthError(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-email':
        return 'البريد الإلكتروني غير صحيح';
      case 'user-disabled':
        return 'هذا الحساب معطّل';
      case 'user-not-found':
        return 'لا يوجد حساب بهذا الإيميل';
      case 'wrong-password':
        return 'كلمة المرور غير صحيحة';
      case 'invalid-credential':
      case 'invalid-login-credentials':
        return 'الإيميل أو كلمة المرور غير صحيحة';
      case 'weak-password':
        return app.t(
          'كلمة المرور ضعيفة — 6 أحرف على الأقل',
          'Weak password — use at least 6 characters',
        );
      case 'email-already-in-use':
        return app.t(
          'هذا الإيميل مسجّل مسبقاً — سجّل دخول',
          'This email is already registered — sign in',
        );
      case 'too-many-requests':
        return 'محاولات كثيرة — انتظر قليلاً';
      case 'missing-email':
        return app.t('أدخل البريد الإلكتروني', 'Enter your email');
      case 'network-request-failed':
        return 'تحقق من اتصال الإنترنت';
      default:
        final msg = e.message?.trim();
        if (msg != null && msg.isNotEmpty && !msg.contains('firebase')) {
          return msg;
        }
        return app.t('فشل تسجيل الدخول', 'Sign in failed');
    }
  }

  static String friendlyFirebaseError(FirebaseException e) {
    switch (e.code) {
      case 'permission-denied':
        return app.t(
          'تعذّر حفظ بياناتك — سجّل خروج وادخل من جديد، أو جرّب بعد دقيقة',
          'Could not save your data — sign out, sign in again, or try in a minute',
        );
      case 'unavailable':
        return 'الخدمة غير متاحة — تحقق من الإنترنت';
      default:
        final msg = e.message?.trim();
        if (msg != null && msg.isNotEmpty) return msg;
        return app.t('حدث خطأ', 'Something went wrong');
    }
  }
}
