import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:pin_code_fields/pin_code_fields.dart';

import '../../core/constants/app_colors.dart';
import '../../core/l10n/app_locale.dart';
import '../../core/auth/auth_navigation.dart';
import '../../core/router/app_routes.dart';
import '../../services/auth_service.dart';
import '../../services/email_otp_service.dart';
import '../../shared/widgets/design_system.dart';

class VerificationCodeScreen extends StatefulWidget {
  final String email;

  const VerificationCodeScreen({super.key, required this.email});

  @override
  State<VerificationCodeScreen> createState() => _VerificationCodeScreenState();
}

class _VerificationCodeScreenState extends State<VerificationCodeScreen>
    with SingleTickerProviderStateMixin {
  final _pinCtrl = PinInputController();
  bool _loading = false;
  bool _verifying = false;
  String? _error;
  late AnimationController _animCtrl;
  late Animation<Offset> _slide;

  Timer? _timer;
  int _remaining = 600;
  bool _canResend = false;

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 500));
    _slide = Tween<Offset>(begin: const Offset(0, 0.06), end: Offset.zero).animate(
      CurvedAnimation(parent: _animCtrl, curve: Curves.easeOutCubic),
    );
    _animCtrl.forward();
    _startTimer();
  }

  void _startTimer() {
    _remaining = 600;
    _canResend = false;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) { t.cancel(); return; }
      setState(() {
        _remaining--;
        if (_remaining <= 0) {
          t.cancel();
          _canResend = true;
          _remaining = 0;
        }
      });
    });
    Future.delayed(const Duration(seconds: 60), () {
      if (mounted) setState(() => _canResend = true);
    });
  }

  @override
  void dispose() {
    _pinCtrl.dispose();
    _animCtrl.dispose();
    _timer?.cancel();
    super.dispose();
  }

  String get _formattedTime {
    final m = (_remaining ~/ 60).toString().padLeft(2, '0');
    final s = (_remaining % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  String get _maskedEmail {
    final parts = widget.email.split('@');
    if (parts.length != 2) return widget.email;
    final name = parts[0];
    final domain = parts[1];
    if (name.length <= 2) return '${name[0]}***@$domain';
    return '${name[0]}${name[1]}***@$domain';
  }

  Future<void> _verifyCode() async {
    final code = _pinCtrl.text.trim();
    if (code.length < 6) {
      setState(() => _error = app.t('أدخل الكود كاملاً (6 أرقام)', 'Enter the complete 6-digit code'));
      return;
    }
    setState(() { _verifying = true; _error = null; });
    try {
      final result = await EmailOtpService.instance.verifyAndSignIn(
        email: widget.email,
        code: code,
      );
      if (!mounted) return;
      final profile = result.profile;
      profile['email'] = widget.email;
      _timer?.cancel();
      navigateAfterAuth(context, profile);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = AuthService.userMessage(e);
        _verifying = false;
      });
    }
  }

  Future<void> _resendCode() async {
    if (!_canResend || _loading) return;
    setState(() { _loading = true; _error = null; });
    try {
      await EmailOtpService.instance.sendOtp(widget.email);
      if (!mounted) return;
      _pinCtrl.clear();
      _startTimer();
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            app.t('تم إرسال كود جديد — راجع بريدك', 'New code sent — check your email'),
            style: GoogleFonts.cairo(),
          ),
          backgroundColor: kNavy,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = AuthService.userMessage(e);
        _loading = false;
      });
    }
  }

  void _editEmail() {
    _timer?.cancel();
    context.go(AppRoutes.login);
  }

  @override
  Widget build(BuildContext context) {
    final devCode = EmailOtpService.instance.devCode;

    return Scaffold(
      backgroundColor: const Color(0xFFF0F2F5),
      body: SafeArea(
        child: SlideTransition(
          position: _slide,
          child: Column(
            children: [
              _VerificationHeader(email: _maskedEmail, onEditEmail: _editEmail),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (devCode != null) ...[
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          decoration: BoxDecoration(
                            color: kGold.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: kGold),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.developer_mode, color: kNavy, size: 20),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  app.t(
                                    '⚠ وضع التطوير — كود التحقق: $devCode',
                                    '⚠ Dev mode — verification code: $devCode',
                                  ),
                                  style: GoogleFonts.cairo(fontSize: 14, color: kNavy, fontWeight: FontWeight.w700),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],
                      _CodeCard(
                        pinCtrl: _pinCtrl,
                        verifying: _verifying,
                        loading: _loading,
                        error: _error,
                        canResend: _canResend,
                        formattedTime: _formattedTime,
                        onVerify: _verifyCode,
                        onResend: _resendCode,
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
}

class _VerificationHeader extends StatelessWidget {
  final String email;
  final VoidCallback onEditEmail;

  const _VerificationHeader({required this.email, required this.onEditEmail});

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
          const Icon(Icons.email_rounded, color: Colors.white, size: 48),
          const SizedBox(height: 12),
          Text(
            app.t('تحقق من بريدك', 'Check your email'),
            style: GoogleFonts.cairo(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            app.t(
              'أرسلنا كود التحقق إلى',
              'We sent a verification code to',
            ),
            style: GoogleFonts.cairo(fontSize: 14, color: Colors.white70),
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                email,
                style: GoogleFonts.cairo(fontSize: 15, color: Colors.white, fontWeight: FontWeight.w700),
              ),
              const SizedBox(width: 6),
              GestureDetector(
                onTap: onEditEmail,
                child: const Icon(Icons.edit_rounded, color: Colors.white60, size: 18),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CodeCard extends StatelessWidget {
  final PinInputController pinCtrl;
  final bool verifying;
  final bool loading;
  final String? error;
  final bool canResend;
  final String formattedTime;
  final VoidCallback onVerify;
  final VoidCallback onResend;

  const _CodeCard({
    required this.pinCtrl,
    required this.verifying,
    required this.loading,
    this.error,
    required this.canResend,
    required this.formattedTime,
    required this.onVerify,
    required this.onResend,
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
            app.t('أدخل كود التحقق', 'Enter verification code'),
            textAlign: TextAlign.center,
            style: GoogleFonts.cairo(fontSize: 18, fontWeight: FontWeight.w800, color: kNavy),
          ),
          const SizedBox(height: 6),
          Text(
            app.t('أدخل الكود المكون من 6 أرقام الذي أرسلناه إلى بريدك', 'Enter the 6-digit code we sent to your email'),
            textAlign: TextAlign.center,
            style: GoogleFonts.cairo(fontSize: 13, color: const Color(0xFF9CA3AF)),
          ),
          const SizedBox(height: 24),
          Directionality(
            textDirection: TextDirection.ltr,
            child: MaterialPinField(
              pinController: pinCtrl,
              length: 6,
              autoFocus: true,
              keyboardType: TextInputType.number,
              onCompleted: (_) => onVerify(),
              theme: MaterialPinTheme(
                shape: MaterialPinShape.outlined,
                cellSize: const Size(46, 52),
                borderRadius: BorderRadius.circular(12),
                borderWidth: 1.5,
                focusedBorderWidth: 2.0,
                borderColor: const Color(0xFFD1D5DB),
                focusedBorderColor: kNavy,
                filledBorderColor: kNavy,
                fillColor: const Color(0xFFF3F4F6),
                focusedFillColor: Colors.white,
                filledFillColor: const Color(0xFFF3F4F6),
                textStyle: GoogleFonts.cairo(fontSize: 22, fontWeight: FontWeight.w800, color: kNavy),
                entryAnimation: MaterialPinAnimation.none,
              ),
            ),
          ),
          if (error != null) ...[
            const SizedBox(height: 12),
            AppErrorBanner(message: error!),
          ],
          const SizedBox(height: 20),
          SizedBox(
            height: 52,
            child: ElevatedButton(
              onPressed: verifying ? null : onVerify,
              style: ElevatedButton.styleFrom(
                backgroundColor: kNavy,
                disabledBackgroundColor: kNavy.withValues(alpha: 0.5),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              child: verifying
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                    )
                  : Text(
                      app.t('تحقق من الكود', 'Verify Code'),
                      style: GoogleFonts.cairo(fontSize: 16, fontWeight: FontWeight.w800, color: Colors.white),
                    ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                app.t('لم يصلك الكود؟', 'Didn\'t get the code?'),
                style: GoogleFonts.cairo(fontSize: 13, color: const Color(0xFF6B7280)),
              ),
              const SizedBox(width: 4),
              GestureDetector(
                onTap: loading || !canResend ? null : onResend,
                child: Text(
                  app.t('إعادة الإرسال', 'Resend'),
                  style: GoogleFonts.cairo(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: canResend ? kNavy : const Color(0xFFB0B8C4),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.timer_outlined, color: Color(0xFF9CA3AF), size: 16),
              const SizedBox(width: 4),
              Text(
                app.t(
                  'الكود صالح لمدة $formattedTime',
                  'Code expires in $formattedTime',
                ),
                style: GoogleFonts.cairo(fontSize: 12, color: const Color(0xFF9CA3AF)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
