import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/constants/app_colors.dart';
import '../../core/data/egypt_locations.dart';
import '../../core/l10n/app_locale.dart';
import '../../core/router/app_routes.dart';
import '../../services/auth_service.dart';
import '../../services/student_profile_service.dart';
import '../../services/student_registry_service.dart';

/// First-time student registration: quadruple name, score, phone, governorate, city.
class CompleteProfileScreen extends StatefulWidget {
  final String phoneE164;

  const CompleteProfileScreen({super.key, required this.phoneE164});

  @override
  State<CompleteProfileScreen> createState() => _CompleteProfileScreenState();
}

class _CompleteProfileScreenState extends State<CompleteProfileScreen> {
  final _first = TextEditingController();
  final _father = TextEditingController();
  final _grandfather = TextEditingController();
  final _family = TextEditingController();
  final _score = TextEditingController();
  final _phone = TextEditingController();
  final _nationalId = TextEditingController();
  final _pass = TextEditingController();
  final _passConfirm = TextEditingController();

  String? _governorate;
  bool _obscurePass = true;
  bool _obscureConfirm = true;
  String? _city;
  bool _loading = false;
  String? _error;

  /// false بعد التحميل = كلمة المرور اتحفظت في الشاشة السابقة
  bool _needsPassword = false;
  bool _authChecked = false;

  @override
  void initState() {
    super.initState();
    final p = widget.phoneE164;
    if (p.isNotEmpty) {
      final local = p.startsWith('+20') ? '0${p.substring(3)}' : p;
      _phone.text = local;
    }
    _loadPasswordStatus();
  }

  Future<void> _loadPasswordStatus() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) {
      if (mounted) {
        setState(() {
          _needsPassword = true;
          _authChecked = true;
        });
      }
      return;
    }
    final data = await AuthService.instance.getUserProfile(uid);
    if (!mounted) return;
    setState(() {
      _needsPassword = !AuthService.hasPasswordSet(data);
      _authChecked = true;
    });
  }

  @override
  void dispose() {
    _first.dispose();
    _father.dispose();
    _grandfather.dispose();
    _family.dispose();
    _score.dispose();
    _phone.dispose();
    _nationalId.dispose();
    _pass.dispose();
    _passConfirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    print('🔵 [STEP 1] Save button pressed');
    print('   First name: ${_first.text}');
    print('   Loading state: $_loading');

    if (_first.text.trim().isEmpty ||
        _father.text.trim().isEmpty ||
        _grandfather.text.trim().isEmpty ||
        _family.text.trim().isEmpty) {
      print('❌ [VALIDATION] Empty name fields');
      setState(
        () => _error = app.t(
          'أدخل الاسم الرباعي كاملاً',
          'Enter your full quadruple name',
        ),
      );
      return;
    }
    final score = int.tryParse(_score.text.trim());
    if (score == null || score < 0 || score > 100) {
      print('❌ [VALIDATION] Invalid score: ${_score.text}');
      setState(
        () => _error = app.t(
          'أدخل مجموع الثانوية من 0 إلى 100',
          'Enter score 0–100',
        ),
      );
      return;
    }
    if (_phone.text.trim().isEmpty) {
      print('❌ [VALIDATION] Empty phone');
      setState(() => _error = app.t('أدخل رقم الموبايل', 'Enter phone number'));
      return;
    }
    final nid = StudentRegistryService.normalizeNationalId(_nationalId.text);
    if (!StudentRegistryService.isValidEgyptNationalId(nid)) {
      print('❌ [VALIDATION] Invalid national ID: ${_nationalId.text}');
      setState(
        () => _error = app.t(
          'أدخل الرقم القومي 14 رقماً',
          'Enter 14-digit national ID',
        ),
      );
      return;
    }
    if (_governorate == null || _city == null) {
      print('❌ [VALIDATION] Missing governorate or city');
      setState(
        () => _error = app.t(
          'اختر المحافظة والمدينة',
          'Select governorate and city',
        ),
      );
      return;
    }

    print('✅ [VALIDATION] All validations passed');

    final uid = FirebaseAuth.instance.currentUser?.uid;
    print('🔵 [AUTH] Current UID: $uid');

    final existingProfile = uid != null
        ? await AuthService.instance.getUserProfile(uid)
        : null;
    final alreadyHasPassword = AuthService.hasPasswordSet(existingProfile);

    if (_needsPassword && !alreadyHasPassword) {
      if (_pass.text.length < 6) {
        print('❌ [PASSWORD] Too short');
        setState(
          () => _error = app.t(
            'كلمة المرور 6 أحرف على الأقل',
            'Password must be at least 6 characters',
          ),
        );
        return;
      }
      if (_pass.text != _passConfirm.text) {
        print('❌ [PASSWORD] Mismatch');
        setState(
          () => _error = app.t(
            'كلمتا المرور غير متطابقتين',
            'Passwords do not match',
          ),
        );
        return;
      }
    }

    setState(() {
      _loading = true;
      _error = null;
    });
    print('🔵 [STEP 2] Set loading = true, error = null');

    try {
      if (_needsPassword && !alreadyHasPassword) {
        print('🔵 [PASSWORD] Setting account password...');
        await AuthService.instance.setAccountPassword(_pass.text);
        print('✅ [PASSWORD] Password set successfully');
      }

      print('🔵 [STEP 3] Calling saveStudentProfile...');
      print('   - firstName: ${_first.text}');
      print('   - nationalId: $nid');
      print('   - governorate: $_governorate');
      print('   - city: $_city');

      final data = await StudentProfileService.instance.saveStudentProfile(
        firstName: _first.text,
        fatherName: _father.text,
        grandfatherName: _grandfather.text,
        familyName: _family.text,
        highSchoolScore: score,
        phoneE164: AuthService.normalizeEgyptPhone(_phone.text),
        nationalId: nid,
        governorate: _governorate!,
        city: _city!,
      );

      print('✅ [STEP 4] saveStudentProfile completed successfully');
      print('   data: ${data.toString().substring(0, 100)}...');

      if (!mounted) {
        print('❌ [NAVIGATION] Widget unmounted, returning');
        return;
      }

      print('🔵 [STEP 5] Navigating to student route...');
      context.go(AppRoutes.student, extra: data);
      print('✅ [STEP 6] Navigation completed');
    } on EmailAlreadyRegisteredException {
      print('❌ [ERROR] Email already registered');
      if (mounted) {
        setState(() {
          _error = app.t(
            'هذا الإيميل مسجّل مسبقاً — سجّل دخول بنفس الإيميل',
            'This email is already registered — sign in with the same email',
          );
          _loading = false;
        });
      }
    } on PhoneAlreadyRegisteredException {
      print('❌ [ERROR] Phone already registered');
      if (mounted) {
        setState(() {
          _error = app.t(
            'رقم الموبايل مسجّل مسبقاً — سجّل دخول بنفس الرقم',
            'Phone already registered — sign in with this number',
          );
          _loading = false;
        });
      }
    } on NationalIdAlreadyRegisteredException {
      print('❌ [ERROR] National ID already registered');
      if (mounted) {
        setState(() {
          _error = app.t(
            'الرقم القومي مسجّل مسبقاً — لا يمكن استخدامه مرتين',
            'National ID already registered — cannot be used twice',
          );
          _loading = false;
        });
      }
    } on FirebaseAuthException catch (e) {
      print('❌ [ERROR] FirebaseAuthException: ${e.code}');
      print('   Message: ${e.message}');
      if (mounted) {
        setState(() {
          _error = AuthService.friendlyAuthError(e);
          _loading = false;
        });
      }
    } catch (e) {
      print('❌ [ERROR] Generic exception in _submit');
      print('   Type: ${e.runtimeType}');
      print('   Error: $e');
      print('   Stack: ${StackTrace.current}');
      if (mounted) {
        setState(() {
          _error = AuthService.userMessage(e);
          _loading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final cities = _governorate != null
        ? citiesForGovernorate(_governorate!)
        : <String>[];

    return Scaffold(
      backgroundColor: app.bg,
      appBar: AppBar(
        backgroundColor: kNavy,
        foregroundColor: Colors.white,
        title: Text(
          app.t('تسجيل بيانات الطالب', 'Student registration'),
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
                  _needsPassword
                      ? 'أول مرة تدخل؟ أكمل بياناتك مرة واحدة فقط. لا يمكن تسجيل نفس الإيميل أو الموبايل أو الرقم القومي مرتين.'
                      : 'كلمة المرور محفوظة. أكمل بياناتك للتقديم — الإيميل والموبايل والرقم القومي مرة واحدة فقط.',
                  _needsPassword
                      ? 'First time? Complete your profile once. Email, phone, and national ID can each be used only once.'
                      : 'Password saved. Complete your profile to apply — email, phone, and national ID are each used once only.',
                ),
                style: GoogleFonts.cairo(
                  fontSize: 13,
                  color: kNavy,
                  height: 1.5,
                ),
                textAlign: TextAlign.start,
              ),
            ),
            if (_authChecked && _needsPassword) ...[
              const SizedBox(height: 20),
              _sectionTitle(
                app.t('كلمة المرور للدخول لاحقاً', 'Password for next sign-in'),
              ),
              _passField(
                _pass,
                app.t('كلمة المرور', 'Password'),
                obscure: _obscurePass,
                onToggle: () => setState(() => _obscurePass = !_obscurePass),
              ),
              _passField(
                _passConfirm,
                app.t('تأكيد كلمة المرور', 'Confirm password'),
                obscure: _obscureConfirm,
                onToggle: () =>
                    setState(() => _obscureConfirm = !_obscureConfirm),
              ),
            ] else ...[
              const SizedBox(height: 20),
            ],
            const SizedBox(height: 16),
            _sectionTitle(app.t('الاسم الرباعي', 'Quadruple name')),
            _field(_first, app.t('الاسم الأول', 'First name')),
            _field(_father, app.t('اسم الأب', 'Father name')),
            _field(_grandfather, app.t('اسم الجد', 'Grandfather name')),
            _field(_family, app.t('اسم العائلة', 'Family name')),
            const SizedBox(height: 16),
            _sectionTitle(app.t('الثانوية العامة', 'High school')),
            _field(
              _score,
              app.t('المجموع % (من 100)', 'Score % (out of 100)'),
              keyboard: TextInputType.number,
              formatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(3),
              ],
            ),
            const SizedBox(height: 16),
            _sectionTitle(app.t('رقم الموبايل', 'Mobile number')),
            _field(
              _phone,
              '01XXXXXXXXX',
              keyboard: TextInputType.phone,
              readOnly: widget.phoneE164.isNotEmpty,
            ),
            const SizedBox(height: 16),
            _sectionTitle(app.t('الرقم القومي', 'National ID')),
            _field(
              _nationalId,
              app.t('الرقم القومي — 14 رقماً', 'National ID — 14 digits'),
              keyboard: TextInputType.number,
              formatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(14),
              ],
            ),
            const SizedBox(height: 16),
            _sectionTitle(app.t('المحافظة والمدينة', 'Governorate & city')),
            _dropdown(
              value: _governorate,
              hint: app.t('اختر المحافظة', 'Select governorate'),
              items: egyptGovernorateNames,
              onChanged: (v) => setState(() {
                _governorate = v;
                _city = null;
              }),
            ),
            const SizedBox(height: 10),
            _dropdown(
              value: _city,
              hint: app.t('اختر المدينة', 'Select city'),
              items: cities,
              onChanged: _governorate == null
                  ? null
                  : (v) => setState(() => _city = v),
            ),
            if (_error != null) ...[
              const SizedBox(height: 16),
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
                onPressed: _loading ? null : _submit,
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
                        app.t('حفظ والدخول للتطبيق', 'Save & continue'),
                        style: GoogleFonts.cairo(
                          fontWeight: FontWeight.w800,
                          color: kNavy,
                          fontSize: 16,
                        ),
                      ),
              ),
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: () async {
                await FirebaseAuth.instance.signOut();
                if (context.mounted) context.go(AppRoutes.login);
              },
              child: Text(
                app.t('تسجيل خروج', 'Sign out'),
                style: GoogleFonts.cairo(color: app.subText),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(String t) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        t,
        style: GoogleFonts.cairo(
          fontSize: 15,
          fontWeight: FontWeight.w800,
          color: kNavy,
        ),
        textAlign: TextAlign.start,
      ),
    );
  }

  Widget _passField(
    TextEditingController c,
    String hint, {
    required bool obscure,
    required VoidCallback onToggle,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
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

  Widget _field(
    TextEditingController c,
    String hint, {
    TextInputType? keyboard,
    List<TextInputFormatter>? formatters,
    bool readOnly = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: TextField(
        controller: c,
        readOnly: readOnly,
        keyboardType: keyboard,
        inputFormatters: formatters,
        textAlign: TextAlign.start,
        style: GoogleFonts.cairo(),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: GoogleFonts.cairo(color: app.subText),
          filled: true,
          fillColor: app.card,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: app.border),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: app.border),
          ),
        ),
      ),
    );
  }

  Widget _dropdown({
    required String? value,
    required String hint,
    required List<String> items,
    required ValueChanged<String?>? onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: app.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: app.border),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isExpanded: true,
          hint: Text(hint, style: GoogleFonts.cairo(color: app.subText)),
          items: items
              .map(
                (e) => DropdownMenuItem(
                  value: e,
                  child: Text(
                    e,
                    style: GoogleFonts.cairo(),
                    textAlign: TextAlign.start,
                  ),
                ),
              )
              .toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }
}
