import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/auth/auth_navigation.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_links.dart';
import '../../core/l10n/app_locale.dart';
import '../../core/router/app_routes.dart';
import '../../services/auth_service.dart';
import '../../services/email_otp_service.dart';
import '../../shared/widgets/design_system.dart';
import '../../core/utils/external_links.dart';
import '../../shared/widgets/gouni_logo.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> with SingleTickerProviderStateMixin {
  final _email = TextEditingController();
  final _passwordCtrl = TextEditingController();
  bool _loading = false;
  String? _error;
  bool _showPasswordLogin = false;
  late AnimationController _animCtrl;
  late Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 500));
    _slide = Tween<Offset>(begin: const Offset(0, 0.06), end: Offset.zero).animate(
      CurvedAnimation(parent: _animCtrl, curve: Curves.easeOutCubic),
    );
    _animCtrl.forward();
    // Admin account should be created via Firebase Console or Cloud Functions
    // Do not create admin account automatically for security reasons
  }

  @override
  void dispose() {
    _email.dispose();
    _animCtrl.dispose();
    super.dispose();
  }

  bool _validEmail(String v) =>
      RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(v.trim());

  Future<void> _sendCode() async {
    final email = _email.text.trim();
    if (!_validEmail(email)) {
      setState(() => _error = app.t('أدخل بريداً إلكترونياً صحيحاً', 'Enter a valid email'));
      return;
    }
    setState(() { _loading = true; _error = null; });
    try {
      await EmailOtpService.instance.sendOtp(email);
      if (!mounted) return;
      context.go(AppRoutes.verifyCode, extra: email);
    } catch (e) {
      if (!mounted) return;
      // Print detailed error information for debugging
      print('=== Firebase OTP Error Details ===');
      print('Error type: ${e.runtimeType}');
      print('Error: $e');
      if (e is FirebaseFunctionsException) {
        print('Firebase Functions Error Code: ${e.code}');
        print('Firebase Functions Message: ${e.message}');
        print('Firebase Functions Details: ${e.details}');
      } else if (e is FirebaseAuthException) {
        print('Firebase Auth Error Code: ${e.code}');
        print('Firebase Auth Message: ${e.message}');
      }
      print('================================');
      
      setState(() {
        _error = AuthService.userMessage(e);
        _loading = false;
      });
    }
  }

  Future<void> _signInWithPassword() async {
    final email = _email.text.trim();
    final password = _passwordCtrl.text.trim();
    if (!_validEmail(email)) {
      setState(() => _error = app.t('أدخل بريداً إلكترونياً صحيحاً', 'Enter a valid email'));
      return;
    }
    if (password.isEmpty) {
      setState(() => _error = app.t('أدخل كلمة المرور', 'Enter your password'));
      return;
    }
    setState(() { _loading = true; _error = null; });
    try {
      await AuthService.instance.signInWithEmail(email, password);
      if (!mounted) return;
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        context.go(AppRoutes.completeProfile);
        return;
      }
      final doc = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
      final profile = doc.data() ?? <String, dynamic>{'role': 'student'};
      if (!mounted) return;
      navigateAfterAuth(context, profile);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = AuthService.userMessage(e);
        _loading = false;
      });
    }
  }

  Future<void> _openUrl(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  Future<void> _callPhone(String phone) async {
    final uri = Uri.parse('tel:$phone');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F2F5),
      body: SafeArea(
        child: SlideTransition(
          position: _slide,
          child: Column(
            children: [
              _Header(),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _WelcomeMessage(),
                      const SizedBox(height: 16),
                      if (_showPasswordLogin)
                        _PasswordCard(
                          emailCtrl: _email,
                          passwordCtrl: _passwordCtrl,
                          loading: _loading,
                          error: _error,
                          onSignIn: _signInWithPassword,
                          onSwitchToOtp: () => setState(() {
                            _showPasswordLogin = false;
                            _error = null;
                          }),
                        )
                      else
                        _EmailCard(
                          controller: _email,
                          loading: _loading,
                          error: _error,
                          onSendCode: _sendCode,
                          onSwitchToPassword: () => setState(() {
                            _showPasswordLogin = true;
                            _error = null;
                          }),
                        ),
                      const SizedBox(height: 24),
                      _HelpSection(
                        onContact: () => _showContactSheet(context),
                        onWebsite: () => _openUrl(AppLinks.website),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        app.t('Powered by ${AppLinks.poweredBy}', 'Powered by ${AppLinks.poweredBy}'),
                        textAlign: TextAlign.center,
                        style: GoogleFonts.cairo(
                          fontSize: 12,
                          color: const Color(0xFF6B7280),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showContactSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                app.t('خدمة العملاء', 'Customer service'),
                textAlign: TextAlign.center,
                style: GoogleFonts.cairo(fontSize: 18, fontWeight: FontWeight.w800, color: kNavy),
              ),
              const SizedBox(height: 16),
              _PhoneTile(
                label: app.t('واتساب GoUni', 'GoUni WhatsApp'),
                icon: Icons.chat_rounded,
                onTap: () {
                  Navigator.pop(ctx);
                  ExternalLinks.openWhatsApp(
                    message: ExternalLinks.consultationWhatsAppMessage(),
                  );
                },
              ),
              const SizedBox(height: 10),
              _PhoneTile(
                label: AppLinks.supportPhone1,
                onTap: () => _callPhone(AppLinks.supportPhone1),
              ),
              const SizedBox(height: 10),
              _PhoneTile(
                label: AppLinks.supportPhone2,
                onTap: () => _callPhone(AppLinks.supportPhone2),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(24, 28, 24, 32),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [kNavy, kNavyLight],
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(28),
          bottomRight: Radius.circular(28),
        ),
      ),
      child: Column(
        children: [
          const GouniLogo(size: 88, fontSize: 32),
          const SizedBox(height: 14),
          Text(
            'GoUni',
            style: GoogleFonts.cairo(
              fontSize: 34,
              fontWeight: FontWeight.w900,
              color: Colors.white,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            app.t('أول منصة للتقديم للجامعات', 'The first platform for university applications'),
            style: GoogleFonts.cairo(fontSize: 13, color: Colors.white70),
          ),
        ],
      ),
    );
  }
}

class _WelcomeMessage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
      child: Column(
        children: [
          Text(
            app.t('أهلاً بعودتك!', 'Welcome Back!'),
            textAlign: TextAlign.center,
            style: GoogleFonts.cairo(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: kNavy,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            app.t('سعداء برؤيتك مرة أخرى', 'We are glad to see you again'),
            textAlign: TextAlign.center,
            style: GoogleFonts.cairo(
              fontSize: 14,
              color: const Color(0xFF6B7280),
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _EmailCard extends StatelessWidget {
  final TextEditingController controller;
  final bool loading;
  final String? error;
  final VoidCallback onSendCode;
  final VoidCallback onSwitchToPassword;

  const _EmailCard({
    required this.controller,
    required this.loading,
    this.error,
    required this.onSendCode,
    required this.onSwitchToPassword,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            app.t('سجّل الدخول بكود التحقق', 'Sign in with verification code'),
            textAlign: TextAlign.center,
            style: GoogleFonts.cairo(fontSize: 20, fontWeight: FontWeight.w800, color: kNavy),
          ),
          const SizedBox(height: 6),
          Text(
            app.t('أدخل بريدك الإلكتروني ليصلك كود التحقق', 'Enter your email to receive a verification code'),
            textAlign: TextAlign.center,
            style: GoogleFonts.cairo(fontSize: 13, color: const Color(0xFF9CA3AF)),
          ),
          const SizedBox(height: 22),
          Text(
            app.t('البريد الإلكتروني', 'EMAIL').toUpperCase(),
            style: GoogleFonts.cairo(fontSize: 11, fontWeight: FontWeight.w700, color: const Color(0xFF6B7280)),
          ),
          const SizedBox(height: 6),
          _LightField(
            controller: controller,
            hint: app.t('أدخل بريدك الإلكتروني', 'Enter your email'),
            icon: Icons.email_outlined,
            keyboard: TextInputType.emailAddress,
          ),
          if (error != null) ...[
            const SizedBox(height: 12),
            AppErrorBanner(message: error!),
          ],
          const SizedBox(height: 22),
          SizedBox(
            height: 52,
            child: ElevatedButton(
              onPressed: loading ? null : onSendCode,
              style: ElevatedButton.styleFrom(
                backgroundColor: kNavy,
                disabledBackgroundColor: kNavy.withValues(alpha: 0.5),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              child: loading
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                    )
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          app.t('إرسال كود التحقق', 'Send Verification Code'),
                          style: GoogleFonts.cairo(fontSize: 16, fontWeight: FontWeight.w800, color: Colors.white),
                        ),
                        const SizedBox(width: 8),
                        const Icon(Icons.arrow_forward_rounded, color: Colors.white, size: 20),
                      ],
                    ),
            ),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
            decoration: BoxDecoration(
              color: kNavy.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: kNavy.withValues(alpha: 0.2)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  app.t('لديك حساب بالفعل؟', 'Already have an account?'),
                  style: GoogleFonts.cairo(fontSize: 13, fontWeight: FontWeight.w600, color: const Color(0xFF6B7280)),
                ),
                const SizedBox(width: 4),
                GestureDetector(
                  onTap: onSwitchToPassword,
                  child: Text(
                    app.t('سجّل الدخول بكلمة المرور', 'Sign in with password'),
                    style: GoogleFonts.cairo(fontSize: 13, fontWeight: FontWeight.w700, color: kNavy),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LightField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final IconData icon;
  final TextInputType? keyboard;
  final VoidCallback? onSubmitted;
  final bool obscure;

  const _LightField({
    required this.controller,
    required this.hint,
    required this.icon,
    this.keyboard,
    this.onSubmitted,
    this.obscure = false,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      obscureText: obscure,
      keyboardType: keyboard,
      textInputAction: TextInputAction.go,
      onSubmitted: (_) => onSubmitted?.call(),
      textAlign: TextAlign.start,
      style: GoogleFonts.cairo(color: kNavy, fontWeight: FontWeight.w600),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: GoogleFonts.cairo(color: const Color(0xFFB0B8C4)),
        prefixIcon: Icon(icon, color: const Color(0xFF9CA3AF), size: 22),
        filled: true,
        fillColor: const Color(0xFFF3F4F6),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: kNavy, width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      ),
    );
  }
}

class _PasswordCard extends StatelessWidget {
  final TextEditingController emailCtrl;
  final TextEditingController passwordCtrl;
  final bool loading;
  final String? error;
  final VoidCallback onSignIn;
  final VoidCallback onSwitchToOtp;

  const _PasswordCard({
    required this.emailCtrl,
    required this.passwordCtrl,
    required this.loading,
    this.error,
    required this.onSignIn,
    required this.onSwitchToOtp,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            app.t('تسجيل الدخول', 'Sign in'),
            textAlign: TextAlign.center,
            style: GoogleFonts.cairo(fontSize: 20, fontWeight: FontWeight.w800, color: kNavy),
          ),
          const SizedBox(height: 6),
          Text(
            app.t('استخدم بريدك الإلكتروني وكلمة المرور', 'Use your email and password'),
            textAlign: TextAlign.center,
            style: GoogleFonts.cairo(fontSize: 13, color: const Color(0xFF9CA3AF)),
          ),
          const SizedBox(height: 22),
          Text(
            app.t('البريد الإلكتروني', 'EMAIL').toUpperCase(),
            style: GoogleFonts.cairo(fontSize: 11, fontWeight: FontWeight.w700, color: const Color(0xFF6B7280)),
          ),
          const SizedBox(height: 6),
          _LightField(
            controller: emailCtrl,
            hint: app.t('أدخل بريدك الإلكتروني', 'Enter your email'),
            icon: Icons.email_outlined,
            keyboard: TextInputType.emailAddress,
          ),
          const SizedBox(height: 16),
          Text(
            app.t('كلمة المرور', 'PASSWORD').toUpperCase(),
            style: GoogleFonts.cairo(fontSize: 11, fontWeight: FontWeight.w700, color: const Color(0xFF6B7280)),
          ),
          const SizedBox(height: 6),
          _LightField(
            controller: passwordCtrl,
            hint: app.t('أدخل كلمة المرور', 'Enter your password'),
            icon: Icons.lock_outline_rounded,
            keyboard: TextInputType.visiblePassword,
            obscure: true,
          ),
          if (error != null) ...[
            const SizedBox(height: 12),
            AppErrorBanner(message: error!),
          ],
          const SizedBox(height: 22),
          SizedBox(
            height: 52,
            child: ElevatedButton(
              onPressed: loading ? null : onSignIn,
              style: ElevatedButton.styleFrom(
                backgroundColor: kNavy,
                disabledBackgroundColor: kNavy.withValues(alpha: 0.5),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              child: loading
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                    )
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          app.t('تسجيل الدخول', 'Sign In'),
                          style: GoogleFonts.cairo(fontSize: 16, fontWeight: FontWeight.w800, color: Colors.white),
                        ),
                        const SizedBox(width: 8),
                        const Icon(Icons.arrow_forward_rounded, color: Colors.white, size: 20),
                      ],
                    ),
            ),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
            decoration: BoxDecoration(
              color: kNavy.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: kNavy.withValues(alpha: 0.2)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  app.t('ليس لديك حساب؟', 'Don\'t have an account?'),
                  style: GoogleFonts.cairo(fontSize: 13, fontWeight: FontWeight.w600, color: const Color(0xFF6B7280)),
                ),
                const SizedBox(width: 4),
                GestureDetector(
                  onTap: onSwitchToOtp,
                  child: Text(
                    app.t('سجّل بكود التحقق', 'Use verification code'),
                    style: GoogleFonts.cairo(fontSize: 13, fontWeight: FontWeight.w700, color: kNavy),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HelpSection extends StatelessWidget {
  final VoidCallback onContact;
  final VoidCallback onWebsite;

  const _HelpSection({required this.onContact, required this.onWebsite});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            const Expanded(child: Divider(color: Color(0xFFD1D5DB))),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text(
                app.t('محتاج مساعدة؟', 'Need help?'),
                style: GoogleFonts.cairo(fontSize: 13, color: const Color(0xFF6B7280), fontWeight: FontWeight.w600),
              ),
            ),
            const Expanded(child: Divider(color: Color(0xFFD1D5DB))),
          ],
        ),
        const SizedBox(height: 16),
        Material(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          child: InkWell(
            onTap: onContact,
            borderRadius: BorderRadius.circular(24),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: kNavy, width: 1.5),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.support_agent_rounded, color: kNavy),
                  const SizedBox(width: 10),
                  Flexible(
                    child: Text(
                      '${app.t('خدمة العملاء', 'Contact us')}\n${AppLinks.supportPhone1} · ${AppLinks.supportPhone2}',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.cairo(fontWeight: FontWeight.w700, color: kNavy, fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _FooterAction(
                icon: Icons.language_rounded,
                label: app.t('الموقع', 'Website'),
                filled: true,
                onTap: onWebsite,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _FooterAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool filled;
  final VoidCallback onTap;

  const _FooterAction({
    required this.icon,
    required this.label,
    this.filled = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: filled ? kNavy.withValues(alpha: 0.08) : Colors.white,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFE5E7EB)),
          ),
          child: Column(
            children: [
              Icon(icon, color: kNavy, size: 26),
              const SizedBox(height: 6),
              Text(
                label,
                style: GoogleFonts.cairo(fontSize: 12, fontWeight: FontWeight.w700, color: kNavy),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PhoneTile extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final IconData icon;

  const _PhoneTile({
    required this.label,
    required this.onTap,
    this.icon = Icons.phone_in_talk_rounded,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: const BorderSide(color: Color(0xFFE5E7EB))),
      leading: Icon(icon, color: kNavy),
      title: Text(label, style: GoogleFonts.cairo(fontWeight: FontWeight.w800, color: kNavy, fontSize: 16)),
      trailing: const Icon(Icons.call_rounded, color: kGreen),
      onTap: onTap,
    );
  }
}
