import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/constants/app_colors.dart';
import '../../core/l10n/app_locale.dart';
import '../../core/router/app_routes.dart';
import '../../core/utils/image_pick_util.dart';
import '../../services/auth_service.dart';
import '../../services/cloudinary_service.dart';
import '../../shared/widgets/go_uni_app_bar.dart';
import '../../shared/widgets/student_avatar.dart';

/// شاشة إعدادات الأدمن - نفس خصائص إعدادات الطالب
class AdminSettingsScreen extends StatefulWidget {
  const AdminSettingsScreen({super.key});

  @override
  State<AdminSettingsScreen> createState() => _AdminSettingsScreenState();
}

class _AdminSettingsScreenState extends State<AdminSettingsScreen> {
  final _oldPass = TextEditingController();
  final _newPass = TextEditingController();
  final _confirmPass = TextEditingController();
  bool _loading = false;
  bool _photoLoading = false;
  String? _msg;
  bool _isSuccess = false;
  Map<String, dynamic> _userData = {};

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  Future<void> _loadUser() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    final doc = await FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .get();
    if (mounted && doc.exists) setState(() => _userData = doc.data() ?? {});
  }

  Future<void> _changeProfilePhoto() async {
    setState(() => _photoLoading = true);
    try {
      final picked = await ImagePickUtil.pickImage(context);
      if (picked == null) {
        setState(() => _photoLoading = false);
        return;
      }

      // رفع الصورة باستخدام Cloudinary (نفس طريقة الطالب)
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid == null) return;

      final ext = picked.contentType.contains('png')
          ? 'png'
          : picked.contentType.contains('webp')
          ? 'webp'
          : 'jpg';

      final uploaded = await CloudinaryService.instance.upload(
        bytes: picked.bytes,
        fileName: 'avatar.$ext',
        folder: 'gouni/admin_profiles/${uid}',
        contentType: picked.contentType,
      );

      await FirebaseFirestore.instance.collection('users').doc(uid).update({
        'photoUrl': uploaded.secureUrl,
        'photoPublicId': uploaded.publicId,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      await _loadUser();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              app.t('تم تحديث صورة البروفيل', 'Profile photo updated'),
              style: GoogleFonts.cairo(),
            ),
            backgroundColor: kGreen,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('$e', style: GoogleFonts.cairo())),
        );
      }
    } finally {
      if (mounted) setState(() => _photoLoading = false);
    }
  }

  @override
  void dispose() {
    _oldPass.dispose();
    _newPass.dispose();
    _confirmPass.dispose();
    super.dispose();
  }

  Future<void> _changePassword() async {
    if (_newPass.text != _confirmPass.text) {
      setState(() {
        _msg = app.t('كلمتا المرور غير متطابقتان', 'Passwords do not match');
        _isSuccess = false;
      });
      return;
    }
    if (_newPass.text.length < 6) {
      setState(() {
        _msg = app.t('6 أحرف على الأقل', 'At least 6 characters');
        _isSuccess = false;
      });
      return;
    }
    setState(() {
      _loading = true;
      _msg = null;
    });
    try {
      final user = FirebaseAuth.instance.currentUser!;
      final cred = EmailAuthProvider.credential(
        email: user.email!,
        password: _oldPass.text,
      );
      await user.reauthenticateWithCredential(cred);
      await user.updatePassword(_newPass.text);
      setState(() {
        _msg = app.t('تم التغيير بنجاح ✓', 'Changed successfully ✓');
        _isSuccess = true;
        _loading = false;
      });
      _oldPass.clear();
      _newPass.clear();
      _confirmPass.clear();

      // تحديث حقل hasPassword
      final uid = user.uid;
      await FirebaseFirestore.instance.collection('users').doc(uid).update({
        'hasPassword': true,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } on FirebaseAuthException {
      setState(() {
        _msg = app.t('كلمة المرور الحالية غلط', 'Current password incorrect');
        _isSuccess = false;
        _loading = false;
      });
    }
  }

  Future<void> _confirmLogout() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: kDarkCard,
        title: Text(
          app.t('تسجيل الخروج', 'Sign out'),
          style: GoogleFonts.cairo(
            color: kTextPrimary,
            fontWeight: FontWeight.w800,
          ),
        ),
        content: Text(
          app.t('هل تريد تسجيل الخروج؟', 'Do you want to sign out?'),
          style: GoogleFonts.cairo(color: kTextSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(
              app.t('إلغاء', 'Cancel'),
              style: GoogleFonts.cairo(color: kTextSecondary),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(
              app.t('خروج', 'Sign out'),
              style: GoogleFonts.cairo(color: kRed),
            ),
          ),
        ],
      ),
    );
    if (ok == true) {
      await FirebaseAuth.instance.signOut();
      if (mounted) context.go(AppRoutes.login);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kDarkBg,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 120,
            pinned: true,
            backgroundColor: kNavy,
            foregroundColor: kTextPrimary,
            leading: GoUniAppBar.backLeading(context, color: kTextPrimary),
            automaticallyImplyLeading: false,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                app.t('إعدادات الأدمن', 'Admin Settings'),
                style: GoogleFonts.cairo(fontWeight: FontWeight.w800),
              ),
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [kNavy, kNavyLight],
                    begin: Alignment.topRight,
                    end: Alignment.bottomLeft,
                  ),
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                Center(
                  child: Column(
                    children: [
                      StudentAvatar(
                        userData: _userData,
                        size: 96,
                        onTap: _photoLoading ? null : _changeProfilePhoto,
                      ),
                      const SizedBox(height: 10),
                      TextButton.icon(
                        onPressed: _photoLoading ? null : _changeProfilePhoto,
                        icon: _photoLoading
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: kHighlight,
                                ),
                              )
                            : const Icon(
                                Icons.camera_alt_outlined,
                                color: kHighlight,
                              ),
                        label: Text(
                          app.t('تغيير صورة البروفيل', 'Change profile photo'),
                          style: GoogleFonts.cairo(
                            color: kHighlight,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                _sectionCard([
                  _switchTile(
                    app.isDark ? Icons.dark_mode : Icons.light_mode,
                    app.t('المظهر', 'Appearance'),
                    app.isDark
                        ? app.t('الوضع الداكن', 'Dark mode')
                        : app.t('الوضع الفاتح', 'Light mode'),
                    app.isDark,
                    (_) => setState(() => app.toggleTheme()),
                  ),
                  Divider(height: 1, color: kDarkBorder),
                  _switchTile(
                    Icons.flag_rounded,
                    app.isArabic
                        ? app.t('العربية', 'Arabic')
                        : app.t('English', 'English'),
                    app.t('تبديل اللغة', 'Switch language'),
                    !app.isArabic,
                    (_) => setState(() => app.toggleLang()),
                  ),
                ]),
                const SizedBox(height: 16),
                if (AuthService.hasPasswordSet(_userData))
                  _sectionCard([
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            app.t('تغيير كلمة المرور', 'Change Password'),
                            style: GoogleFonts.cairo(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: app.text,
                            ),
                          ),
                          const SizedBox(height: 14),
                          _passField(
                            _oldPass,
                            app.t('كلمة المرور الحالية', 'Current Password'),
                          ),
                          const SizedBox(height: 10),
                          _passField(
                            _newPass,
                            app.t('كلمة المرور الجديدة', 'New Password'),
                          ),
                          const SizedBox(height: 10),
                          _passField(
                            _confirmPass,
                            app.t('تأكيد كلمة المرور', 'Confirm Password'),
                          ),
                          if (_msg != null) ...[
                            const SizedBox(height: 12),
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: _isSuccess
                                    ? kGreen.withOpacity(0.1)
                                    : kRed.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    _isSuccess
                                        ? Icons.check_circle_outline
                                        : Icons.error_outline,
                                    color: _isSuccess ? kGreen : kRed,
                                    size: 16,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    _msg!,
                                    style: GoogleFonts.cairo(
                                      color: _isSuccess ? kGreen : kRed,
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                          const SizedBox(height: 16),
                          SizedBox(
                            width: double.infinity,
                            height: 48,
                            child: ElevatedButton(
                              onPressed: _loading ? null : _changePassword,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: kGold,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                elevation: 0,
                              ),
                              child: _loading
                                  ? const SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        color: kNavy,
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : Text(
                                      app.t(
                                        'تغيير كلمة المرور',
                                        'Change Password',
                                      ),
                                      style: GoogleFonts.cairo(
                                        fontWeight: FontWeight.w700,
                                        color: kNavy,
                                      ),
                                    ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ])
                else
                  _sectionCard([
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(
                        app.t(
                          'دخلت بكود الإيميل — لتعيين كلمة مرور استخدم «نسيت كلمة المرور» من شاشة الدخول',
                          'You signed in with email code — use Forgot password on the login screen to set a password',
                        ),
                        style: GoogleFonts.cairo(
                          fontSize: 13,
                          color: app.subText,
                        ),
                        textAlign: TextAlign.start,
                      ),
                    ),
                  ]),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: OutlinedButton.icon(
                    onPressed: _confirmLogout,
                    icon: const Icon(
                      Icons.logout_rounded,
                      color: kRed,
                      size: 18,
                    ),
                    label: Text(
                      app.t('تسجيل الخروج', 'Sign Out'),
                      style: GoogleFonts.cairo(
                        color: kRed,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: kRed.withValues(alpha: 0.4)),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionCard(List<Widget> children) => Container(
    decoration: BoxDecoration(
      color: kDarkCard,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: kDarkBorder),
    ),
    child: Column(children: children),
  );

  Widget _switchTile(
    IconData icon,
    String title,
    String sub,
    bool value,
    Function(bool) onChanged,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Switch(value: value, onChanged: onChanged, activeColor: kGold),
          const Spacer(),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: GoogleFonts.cairo(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: app.text,
                ),
              ),
              Text(
                sub,
                style: GoogleFonts.cairo(fontSize: 11, color: app.subText),
              ),
            ],
          ),
          const SizedBox(width: 12),
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: kNavy.withOpacity(0.08),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: kNavy, size: 18),
          ),
        ],
      ),
    );
  }

  Widget _passField(TextEditingController ctrl, String hint) => TextField(
    controller: ctrl,
    obscureText: true,
    textAlign: TextAlign.start,
    style: GoogleFonts.cairo(color: app.text),
    decoration: InputDecoration(
      hintText: hint,
      hintStyle: GoogleFonts.cairo(color: app.subText),
      filled: true,
      fillColor: app.bg,
      prefixIcon: const Icon(Icons.lock_outline, color: kGold, size: 18),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide.none,
      ),
      contentPadding: const EdgeInsets.all(14),
    ),
  );
}
