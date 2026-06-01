import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/auth/auth_navigation.dart';
import '../../core/constants/app_colors.dart';
import '../../core/l10n/app_locale.dart';
import '../../core/l10n/app_strings.dart';
import '../../services/auth_service.dart';

/// بعد أول دخول بـ OTP: إنشاء كلمة مرور للدخول لاحقاً.
class SetPasswordScreen extends StatefulWidget {
  const SetPasswordScreen({super.key});

  @override
  State<SetPasswordScreen> createState() => _SetPasswordScreenState();
}

class _SetPasswordScreenState extends State<SetPasswordScreen> {
  final _pass = TextEditingController();
  final _confirm = TextEditingController();
  bool _obscure1 = true;
  bool _obscure2 = true;
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _pass.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_pass.text.length < 6) {
      setState(
        () => _error = app.t(
          'كلمة المرور 6 أحرف على الأقل',
          'Password must be at least 6 characters',
        ),
      );
      return;
    }
    if (_pass.text != _confirm.text) {
      setState(
        () => _error = app.t(
          'كلمتا المرور غير متطابقتين',
          'Passwords do not match',
        ),
      );
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await AuthService.instance.setAccountPassword(_pass.text);
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid == null) throw StateError(AppStrings.notAuthenticated);
      final data = await AuthService.instance.getUserProfile(uid);
      if (!mounted || data == null) return;
      navigateAfterAuth(context, data);
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = AuthService.friendlyAuthError(e);
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = AuthService.userMessage(e);
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: app.bg,
      appBar: AppBar(
        backgroundColor: kNavy,
        foregroundColor: Colors.white,
        title: Text(
          app.t('كلمة المرور', 'Password'),
          style: GoogleFonts.cairo(fontWeight: FontWeight.w700),
        ),
        automaticallyImplyLeading: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFE8F0FE),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(
                app.t(
                  'اختر كلمة مرور لحسابك. استخدمها عند الخروج للدخول من تبويب «كلمة مرور» بدون انتظار كود الإيميل.',
                  'Choose a password for your account. Use it to sign in from the Password tab after you sign out, without waiting for an email code.',
                ),
                style: GoogleFonts.cairo(
                  fontSize: 13,
                  color: kNavy,
                  height: 1.5,
                ),
                textAlign: TextAlign.start,
              ),
            ),
            const SizedBox(height: 20),
            _field(
              _pass,
              app.t('كلمة المرور', 'Password'),
              obscure: _obscure1,
              onToggle: () => setState(() => _obscure1 = !_obscure1),
            ),
            _field(
              _confirm,
              app.t('تأكيد كلمة المرور', 'Confirm password'),
              obscure: _obscure2,
              onToggle: () => setState(() => _obscure2 = !_obscure2),
            ),
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(
                _error!,
                style: GoogleFonts.cairo(color: kRed, fontSize: 13),
                textAlign: TextAlign.center,
              ),
            ],
            const SizedBox(height: 24),
            SizedBox(
              height: 52,
              child: ElevatedButton(
                onPressed: _loading ? null : _save,
                style: ElevatedButton.styleFrom(
                  backgroundColor: kGold,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: _loading
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          color: kNavy,
                          strokeWidth: 2,
                        ),
                      )
                    : Text(
                        app.t('حفظ ومتابعة', 'Save & continue'),
                        style: GoogleFonts.cairo(
                          fontWeight: FontWeight.w800,
                          color: kNavy,
                          fontSize: 16,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _field(
    TextEditingController c,
    String hint, {
    required bool obscure,
    required VoidCallback onToggle,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextField(
        controller: c,
        obscureText: obscure,
        textAlign: TextAlign.start,
        style: GoogleFonts.cairo(),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: GoogleFonts.cairo(color: app.subText),
          filled: true,
          fillColor: app.card,
          suffixIcon: IconButton(
            icon: Icon(
              obscure ? Icons.visibility_off : Icons.visibility,
              color: app.subText,
            ),
            onPressed: onToggle,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: app.border),
          ),
        ),
      ),
    );
  }
}
