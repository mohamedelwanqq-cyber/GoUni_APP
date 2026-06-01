import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/constants/app_colors.dart';
import '../../core/l10n/app_locale.dart';
import '../../core/theme/app_design.dart';
import '../../services/admin_student_service.dart';
import '../../services/auth_service.dart';
import '../../shared/widgets/design_system.dart';

/// بطاقة تعديل بيانات الطالب (اسم، إيميل، هاتف، …) من لوحة الأدمن.
class AdminEditStudentProfileCard extends StatefulWidget {
  final String studentId;

  const AdminEditStudentProfileCard({super.key, required this.studentId});

  @override
  State<AdminEditStudentProfileCard> createState() => _AdminEditStudentProfileCardState();
}

class _AdminEditStudentProfileCardState extends State<AdminEditStudentProfileCard> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _score = TextEditingController();
  final _nationalId = TextEditingController();
  final _password = TextEditingController();
  bool _loaded = false;
  bool _saving = false;
  bool _expanded = true;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    _score.dispose();
    _nationalId.dispose();
    _password.dispose();
    super.dispose();
  }

  void _fillFrom(Map<String, dynamic>? data) {
    if (data == null || _loaded) return;
    _name.text = data['name']?.toString() ?? '';
    _email.text = data['email']?.toString() ?? '';
    _phone.text = data['phone']?.toString() ?? data['phoneE164']?.toString() ?? '';
    _score.text = '${data['highSchoolScore'] ?? ''}';
    _nationalId.text = data['nationalId']?.toString() ?? '';
    _loaded = true;
  }

  Future<void> _save() async {
    if (_name.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(app.t('أدخل اسم الطالب', 'Enter student name'), style: GoogleFonts.cairo()),
          backgroundColor: kRed,
        ),
      );
      return;
    }
    setState(() => _saving = true);
    try {
      final score = int.tryParse(_score.text.trim());
      final profile = <String, dynamic>{
        'name': _name.text.trim(),
        if (_email.text.trim().isNotEmpty) 'email': _email.text.trim(),
        if (_phone.text.trim().isNotEmpty) 'phone': _phone.text.trim(),
        if (_nationalId.text.trim().isNotEmpty) 'nationalId': _nationalId.text.trim(),
        if (score != null) 'highSchoolScore': score,
      };
      await AdminStudentService.instance.updateStudent(
        studentId: widget.studentId,
        email: _email.text.trim(),
        password: _password.text.trim().isEmpty ? null : _password.text.trim(),
        profile: profile,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(app.t('تم حفظ بيانات الطالب', 'Student profile saved'), style: GoogleFonts.cairo()),
            backgroundColor: kGreen,
          ),
        );
        _password.clear();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AuthService.userMessage(e), style: GoogleFonts.cairo()),
            backgroundColor: kRed,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance.collection('users').doc(widget.studentId).snapshots(),
      builder: (context, snap) {
        if (snap.hasData) _fillFrom(snap.data?.data());
        return Container(
          margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          decoration: AppDesign.cardDecoration(),
          child: Theme(
            data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
            child: ExpansionTile(
              initiallyExpanded: _expanded,
              onExpansionChanged: (v) => setState(() => _expanded = v),
              tilePadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
              childrenPadding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
              title: Text(
                app.t('بيانات الطالب', 'Student profile'),
                style: GoogleFonts.cairo(fontWeight: FontWeight.w800, color: kTextPrimary, fontSize: 15),
                textAlign: TextAlign.start,
              ),
              subtitle: Text(
                app.t('الاسم · الإيميل · الهاتف · كلمة المرور', 'Name · email · phone · password'),
                style: GoogleFonts.cairo(fontSize: 11, color: kTextSecondary),
                textAlign: TextAlign.start,
              ),
              children: [
                _field(_name, app.t('الاسم الكامل', 'Full name')),
                _field(_email, app.t('الإيميل', 'Email'), type: TextInputType.emailAddress),
                _field(_phone, app.t('رقم الموبايل', 'Phone')),
                _field(_nationalId, app.t('الرقم القومي (اختياري)', 'National ID (optional)')),
                _field(_score, app.t('مجموع الثانوية %', 'High school %'), type: TextInputType.number),
                _field(
                  _password,
                  app.t('كلمة مرور جديدة (اختياري)', 'New password (optional)'),
                  obscure: true,
                ),
                Text(
                  app.t(
                    'تغيير الإيميل أو كلمة المرور يتطلب نشر دالة adminUpdateStudent على Firebase',
                    'Email/password changes require deploying adminUpdateStudent to Firebase',
                  ),
                  style: GoogleFonts.cairo(fontSize: 10, color: kTextSecondary),
                  textAlign: TextAlign.start,
                ),
                const SizedBox(height: 12),
                AppGoldButton(
                  label: app.t('حفظ بيانات الطالب', 'Save student profile'),
                  loading: _saving,
                  onPressed: _save,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _field(TextEditingController c, String hint, {TextInputType? type, bool obscure = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: TextField(
        controller: c,
        keyboardType: type,
        obscureText: obscure,
        textAlign: TextAlign.start,
        style: GoogleFonts.cairo(color: kTextPrimary),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: GoogleFonts.cairo(color: kTextSecondary, fontSize: 13),
          filled: true,
          fillColor: kDarkBg,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        ),
      ),
    );
  }
}
