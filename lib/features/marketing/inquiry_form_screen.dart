import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/gouni_marketing_content.dart';
import '../../core/l10n/app_locale.dart';
import '../../core/theme/app_design.dart';
import '../../core/utils/external_links.dart';
import '../../services/lead_inquiry_service.dart';
import '../../shared/widgets/design_system.dart';
import '../../shared/widgets/go_uni_app_bar.dart';

/// Website-style inquiry form for logged-in students.
class InquiryFormScreen extends StatefulWidget {
  final Map<String, dynamic>? userData;

  const InquiryFormScreen({super.key, this.userData});

  @override
  State<InquiryFormScreen> createState() => _InquiryFormScreenState();
}

class _InquiryFormScreenState extends State<InquiryFormScreen> {
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _email = TextEditingController();
  final _score = TextEditingController();
  final _budget = TextEditingController();
  final _major = TextEditingController();
  final _notes = TextEditingController();
  String _certificate = GoUniMarketingContent.certificateTypes.first;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    final u = widget.userData ?? {};
    _name.text = u['name']?.toString() ?? '';
    _phone.text = u['phone']?.toString() ?? '';
    _email.text = u['email']?.toString() ?? FirebaseAuth.instance.currentUser?.email ?? '';
    final sc = u['highSchoolScore'];
    if (sc != null) _score.text = sc.toString();
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _email.dispose();
    _score.dispose();
    _budget.dispose();
    _major.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_name.text.trim().isEmpty) {
      _snack(app.t('أدخل الاسم', 'Enter your name'), kRed);
      return;
    }
    setState(() => _loading = true);
    try {
      await LeadInquiryService.instance.submit(
        fullName: _name.text.trim(),
        phone: _phone.text.trim(),
        email: _email.text.trim(),
        highSchoolScore: _score.text.trim(),
        certificateType: _certificate,
        annualBudget: _budget.text.trim(),
        desiredMajor: _major.text.trim(),
        notes: _notes.text,
      );
      if (!mounted) return;
      _snack(
        app.t('تم إرسال استفسارك — سيتواصل معك المكتب', 'Inquiry sent — the office will contact you'),
        kGreen,
      );
      Navigator.pop(context);
    } catch (e) {
      if (mounted) _snack(e.toString(), kRed);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _snack(String msg, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg, style: GoogleFonts.cairo()), backgroundColor: color),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kDarkBg,
      appBar: GoUniAppBar(title: app.t('ابدأ استفسارك', 'Start your inquiry')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            app.t(
              'تقييم مجاني أولي للملف — لا رسوم خفية',
              'Free initial profile review — no hidden fees',
            ),
            style: GoogleFonts.cairo(color: kTextSecondary, height: 1.4),
            textAlign: TextAlign.start,
          ),
          const SizedBox(height: 16),
          _field(_name, app.t('الاسم بالكامل', 'Full name')),
          _field(_phone, app.t('رقم الهاتف', 'Phone'), keyboard: TextInputType.phone),
          _field(_email, app.t('البريد الإلكتروني', 'Email'), keyboard: TextInputType.emailAddress),
          _field(_score, app.t('مجموعك (%)', 'Your score (%)'), keyboard: TextInputType.number),
          DropdownButtonFormField<String>(
            value: _certificate,
            dropdownColor: kDarkCard,
            decoration: _decoration(app.t('نوع الشهادة الثانوية', 'High school certificate type')),
            items: GoUniMarketingContent.certificateTypes
                .map((c) => DropdownMenuItem(value: c, child: Text(c, style: GoogleFonts.cairo(color: kTextPrimary))))
                .toList(),
            onChanged: (v) => setState(() => _certificate = v!),
          ),
          const SizedBox(height: 10),
          _field(_budget, app.t('الميزانية السنوية (ج.م)', 'Annual budget (EGP)'), keyboard: TextInputType.number),
          _field(_major, app.t('التخصص الدراسي المطلوب', 'Desired major')),
          _field(_notes, app.t('ملاحظات إضافية', 'Additional notes'), maxLines: 3),
          const SizedBox(height: 20),
          AppGoldButton(
            label: app.t('إرسال الطلب', 'Submit inquiry'),
            icon: Icons.send_rounded,
            loading: _loading,
            onPressed: _submit,
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: () => ExternalLinks.openWhatsApp(
              message: ExternalLinks.consultationWhatsAppMessage(),
            ),
            icon: const Icon(Icons.chat_rounded, color: kGold),
            label: Text(
              app.t('اسألنا عبر واتساب', 'Ask us on WhatsApp'),
              style: GoogleFonts.cairo(color: kGold, fontWeight: FontWeight.w700),
            ),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
              side: BorderSide(color: kGold.withValues(alpha: 0.5)),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  InputDecoration _decoration(String hint) => InputDecoration(
        hintText: hint,
        hintStyle: GoogleFonts.cairo(color: kTextSecondary),
        filled: true,
        fillColor: kDarkCard,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDesign.radiusButton),
          borderSide: const BorderSide(color: kDarkBorder),
        ),
      );

  Widget _field(
    TextEditingController c,
    String hint, {
    TextInputType? keyboard,
    int maxLines = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextField(
        controller: c,
        keyboardType: keyboard,
        maxLines: maxLines,
        textAlign: TextAlign.start,
        style: GoogleFonts.cairo(color: kTextPrimary),
        decoration: _decoration(hint),
      ),
    );
  }
}
