import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/application_fees.dart';
import '../../core/l10n/app_locale.dart';
import '../../core/l10n/localized_field.dart';
import '../../core/theme/app_design.dart';
import '../../services/university_service.dart';
import '../../shared/widgets/design_system.dart';
import '../../shared/widgets/service_fee_panel.dart';
import '../../shared/widgets/go_uni_app_bar.dart';
import '../payments/payment_checkout_sheet.dart';
import 'apply_to_major_sheet.dart';

/// Fees and requirements for one college/major + student apply action.
class MajorDetailScreen extends StatefulWidget {
  final String universityId;
  final Map<String, dynamic> universityData;
  final Map<String, dynamic> major;
  final String? studentName;

  const MajorDetailScreen({
    super.key,
    required this.universityId,
    required this.universityData,
    required this.major,
    this.studentName,
  });

  @override
  State<MajorDetailScreen> createState() => _MajorDetailScreenState();
}

class _MajorDetailScreenState extends State<MajorDetailScreen> {
  @override
  Widget build(BuildContext context) {
    final name = L10n.majorName(widget.major);
    final fees = UniversityService.parseMoney(widget.major['fees'] ?? widget.major['tuition']);
    final serviceFee = ApplicationFees.resolveServiceFee(
      major: widget.major,
      university: widget.universityData,
    );
    final min = UniversityService.parsePercent(widget.major['minScore']);
    final note = widget.major['note']?.toString() ?? widget.major['description']?.toString() ?? '';
    final displayStudent = widget.studentName ?? FirebaseAuth.instance.currentUser?.displayName ?? '';

    return Scaffold(
      backgroundColor: kDarkBg,
      appBar: GoUniAppBar(title: name),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    L10n.universityName(widget.universityData),
                    style: GoogleFonts.cairo(fontSize: 14, color: kTextSecondary),
                    textAlign: TextAlign.start,
                  ),
                  const SizedBox(height: 16),
                  ServiceFeePanel(serviceFee: serviceFee),
                  const SizedBox(height: 14),
                  _heroCard(
                    icon: Icons.payments_rounded,
                    color: kGold,
                    title: app.t('مصاريف الجامعة السنوية', 'Annual university tuition'),
                    value: fees != null ? ApplicationFees.formatAmount(fees) : '—',
                    subtitle: app.t('للسنة الدراسية — تدفع للجامعة', 'Per academic year — paid to the university'),
                  ),
                  const SizedBox(height: 14),
                  _heroCard(
                    icon: Icons.grade_rounded,
                    color: kGreen,
                    title: app.t('الحد الأدنى للمجموع', 'Minimum score required'),
                    value: min != null ? '$min%' : app.t('غير محدد', 'Not specified'),
                    subtitle: app.t('للثانوية العامة', 'High school certificate'),
                  ),
                  if (note.isNotEmpty) ...[
                    const SizedBox(height: 20),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: kDarkCard,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: kDarkBorder),
                      ),
                      child: Text(
                        note,
                        style: GoogleFonts.cairo(fontSize: 14, color: kTextSecondary, height: 1.5),
                        textAlign: TextAlign.start,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    app.t(
                      'بالتقديم توافق على دفع ${ApplicationFees.formatAmount(serviceFee)} لخدمة المكتب',
                      'By applying you agree to pay ${ApplicationFees.formatAmount(serviceFee)} for office service',
                    ),
                    style: GoogleFonts.cairo(fontSize: 11, color: kTextSecondary, height: 1.35),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  AppGoldButton(
                    label: app.t('قدّم على هذه الكلية', 'Apply to this college'),
                    icon: Icons.school_rounded,
                    onPressed: () => showApplyToMajorSheet(
                      context: context,
                      universityId: widget.universityId,
                      universityData: widget.universityData,
                      major: widget.major,
                      studentName: displayStudent.isNotEmpty
                          ? displayStudent
                          : app.t('طالب', 'Student'),
                    ),
                  ),
                  const SizedBox(height: 8),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: kGold,
                      foregroundColor: kNavy,
                      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 24),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppDesign.radiusButton),
                      ),
                    ),
                    icon: const Icon(Icons.payment_rounded, size: 20),
                    label: Text(
                      app.t('ادفع الآن', 'Pay now'),
                      style: GoogleFonts.cairo(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    onPressed: () {
                      print('=== Pay Now Button Pressed ===');
                      // Direct payment checkout
                      showPaymentCheckout(
                        context,
                        paymentId: 'temp_payment',
                        paymentData: {
                          'amount': serviceFee,
                          'label': ApplicationFees.paymentLabel(
                            majorName: L10n.majorName(widget.major),
                            universityName: L10n.universityName(widget.universityData),
                          ),
                          'status': 'required',
                        },
                      );
                      print('=== Payment Checkout called ===');
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _heroCard({
    required IconData icon,
    required Color color,
    required String title,
    required String value,
    required String subtitle,
  }) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: kDarkCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: kDarkBorder),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 28),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: GoogleFonts.cairo(fontSize: 12, color: kTextSecondary)),
                Text(
                  value,
                  style: GoogleFonts.cairo(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: kTextPrimary,
                  ),
                ),
                Text(subtitle, style: GoogleFonts.cairo(fontSize: 11, color: kTextSecondary)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
