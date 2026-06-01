import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import '../../firebase_options.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/constants/app_colors.dart';
import '../../core/l10n/app_locale.dart';
import '../../core/theme/app_design.dart';
import '../../shared/widgets/design_system.dart';

/// إدارة حسابات الأدمن (سوبر أدمن فقط).
class AdminTeamTab extends StatelessWidget {
  const AdminTeamTab({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('users')
          .where('role', isEqualTo: 'admin')
          .snapshots(),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: kGold, strokeWidth: 2));
        }
        final docs = snap.data?.docs ?? [];
        final uid = FirebaseAuth.instance.currentUser?.uid;

        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: AppGoldButton(
                label: app.t('إضافة أدمن', 'Add admin'),
                icon: Icons.person_add_alt_1_rounded,
                onPressed: () => _showAddAdminDialog(context),
              ),
            ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                itemCount: docs.length,
                itemBuilder: (_, i) {
                  final doc = docs[i];
                  final data = doc.data();
                  final name = data['name']?.toString() ?? data['email']?.toString() ?? '';
                  final email = data['email']?.toString() ?? '';
                  final level = data['adminRole']?.toString() ?? 'super';
                  final isSuper = level != 'staff';
                  final isSelf = doc.id == uid;

                  return Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: kDarkCard,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: kDarkBorder),
                    ),
                    child: Row(
                      children: [
                        if (!isSelf)
                          IconButton(
                            icon: const Icon(Icons.delete_outline, color: kRed, size: 22),
                            onPressed: () => _confirmRemove(context, doc.id, name),
                          ),
                        const Spacer(),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              name,
                              style: GoogleFonts.cairo(
                                fontWeight: FontWeight.w800,
                                color: kTextPrimary,
                              ),
                            ),
                            Text(
                              email,
                              style: GoogleFonts.cairo(fontSize: 11, color: kTextSecondary),
                            ),
                            const SizedBox(height: 4),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: isSuper
                                    ? kGold.withValues(alpha: 0.2)
                                    : kGreen.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                isSuper
                                    ? app.t('أدمن رئيسي', 'Super admin')
                                    : app.t('استقبال وأوراق', 'Reception & docs'),
                                style: GoogleFonts.cairo(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: isSuper ? kGold : kGreen,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(width: 10),
                        CircleAvatar(
                          backgroundColor: kGold.withValues(alpha: 0.2),
                          child: Icon(
                            isSuper ? Icons.shield_rounded : Icons.support_agent_rounded,
                            color: kGold,
                            size: 22,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _showAddAdminDialog(BuildContext context) async {
    final name = TextEditingController();
    final email = TextEditingController();
    final pass = TextEditingController();
    var role = 'staff';
    var loading = false;

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setS) => AlertDialog(
          backgroundColor: kDarkCard,
          title: Text(
            app.t('إضافة حساب أدمن', 'Add admin account'),
            style: GoogleFonts.cairo(fontWeight: FontWeight.w800, color: kTextPrimary),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _field(name, app.t('الاسم', 'Name')),
                _field(email, app.t('الإيميل', 'Email'), type: TextInputType.emailAddress),
                _field(pass, app.t('كلمة المرور', 'Password'), obscure: true),
                const SizedBox(height: 8),
                Text(
                  app.t('نوع الصلاحية', 'Permission level'),
                  style: GoogleFonts.cairo(fontSize: 12, color: kTextSecondary),
                  textAlign: TextAlign.start,
                ),
                DropdownButtonFormField<String>(
                  value: role,
                  dropdownColor: kDarkBg,
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: kDarkBg,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  items: [
                    DropdownMenuItem(
                      value: 'staff',
                      child: Text(
                        app.t('استقبال الطلاب والأوراق فقط', 'Reception & documents only'),
                        style: GoogleFonts.cairo(color: kTextPrimary, fontSize: 12),
                      ),
                    ),
                    DropdownMenuItem(
                      value: 'super',
                      child: Text(
                        app.t('أدمن رئيسي (كامل الصلاحيات)', 'Super admin (full access)'),
                        style: GoogleFonts.cairo(color: kTextPrimary, fontSize: 12),
                      ),
                    ),
                  ],
                  onChanged: loading ? null : (v) => setS(() => role = v ?? 'staff'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(app.t('إلغاء', 'Cancel'), style: GoogleFonts.cairo(color: kTextSecondary)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: kGold),
              onPressed: loading
                  ? null
                  : () async {
                      if (name.text.trim().isEmpty ||
                          email.text.trim().isEmpty ||
                          pass.text.length < 6) {
                        return;
                      }
                      setS(() => loading = true);
                      try {
                        final secondary = await Firebase.initializeApp(
                          name: 'admin_create_${DateTime.now().millisecondsSinceEpoch}',
                          options: DefaultFirebaseOptions.currentPlatform,
                        );
                        try {
                          final auth = FirebaseAuth.instanceFor(app: secondary);
                          final cred = await auth.createUserWithEmailAndPassword(
                            email: email.text.trim(),
                            password: pass.text.trim(),
                          );
                          await FirebaseFirestore.instance
                              .collection('users')
                              .doc(cred.user!.uid)
                              .set({
                            'name': name.text.trim(),
                            'email': email.text.trim(),
                            'role': 'admin',
                            'adminRole': role,
                            'createdAt': FieldValue.serverTimestamp(),
                          });
                          await auth.signOut();
                        } finally {
                          await secondary.delete();
                        }
                        if (ctx.mounted) {
                          Navigator.pop(ctx);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                app.t('تم إنشاء حساب الأدمن', 'Admin account created'),
                                style: GoogleFonts.cairo(),
                              ),
                              backgroundColor: kGreen,
                            ),
                          );
                        }
                      } catch (e) {
                        setS(() => loading = false);
                        if (ctx.mounted) {
                          ScaffoldMessenger.of(ctx).showSnackBar(
                            SnackBar(content: Text('$e'), backgroundColor: kRed),
                          );
                        }
                      }
                    },
              child: loading
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2, color: kNavy),
                    )
                  : Text(app.t('إنشاء', 'Create'), style: GoogleFonts.cairo(color: kNavy)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _field(
    TextEditingController c,
    String hint, {
    TextInputType? type,
    bool obscure = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: TextField(
        controller: c,
        obscureText: obscure,
        keyboardType: type,
        textAlign: TextAlign.start,
        style: GoogleFonts.cairo(color: kTextPrimary),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: GoogleFonts.cairo(fontSize: 13, color: kTextSecondary),
          filled: true,
          fillColor: kDarkBg,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppDesign.radiusButton)),
        ),
      ),
    );
  }

  Future<void> _confirmRemove(BuildContext context, String uid, String name) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: kDarkCard,
        title: Text(app.t('حذف الأدمن؟', 'Remove admin?'), style: GoogleFonts.cairo(color: kTextPrimary)),
        content: Text(name, style: GoogleFonts.cairo(color: kTextSecondary)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(app.t('إلغاء', 'Cancel'), style: GoogleFonts.cairo()),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(app.t('حذف', 'Delete'), style: GoogleFonts.cairo(color: kRed)),
          ),
        ],
      ),
    );
    if (ok == true) {
      await FirebaseFirestore.instance.collection('users').doc(uid).delete();
    }
  }
}
