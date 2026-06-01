import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/application_fees.dart';
import '../../core/l10n/app_locale.dart';
import '../../core/navigation/app_page_route.dart';
import '../../core/theme/app_design.dart';
import '../../core/l10n/localized_field.dart';
import '../../services/student_application_service.dart';
import '../../shared/widgets/design_system.dart';
import '../../shared/widgets/service_fee_panel.dart';
import '../home/application_detail_screen.dart';
import '../payments/payment_checkout_sheet.dart';

/// Bottom sheet: student applies to a university major + optional message to office.
Future<void> showApplyToMajorSheet({
  required BuildContext context,
  required String universityId,
  required Map<String, dynamic> universityData,
  required Map<String, dynamic> major,
  required String studentName,
}) {
  final universityName = L10n.universityName(universityData);
  final majorName = L10n.majorName(major);
  final serviceFee = ApplicationFees.resolveServiceFee(
    major: major,
    university: universityData,
  );

  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: kDarkCard,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (ctx) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.88,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (_, scrollCtrl) => Padding(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 12,
          bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
        ),
        child: _ApplyForm(
          scrollController: scrollCtrl,
          universityId: universityId,
          universityData: universityData,
          major: major,
          universityName: universityName,
          majorName: majorName,
          studentName: studentName,
          serviceFee: serviceFee,
        ),
      ),
    ),
  );
}

class _ApplyForm extends StatefulWidget {
  final ScrollController scrollController;
  final String universityId;
  final Map<String, dynamic> universityData;
  final Map<String, dynamic> major;
  final String universityName;
  final String majorName;
  final String studentName;
  final int serviceFee;

  const _ApplyForm({
    required this.scrollController,
    required this.universityId,
    required this.universityData,
    required this.major,
    required this.universityName,
    required this.majorName,
    required this.studentName,
    required this.serviceFee,
  });

  @override
  State<_ApplyForm> createState() => _ApplyFormState();
}

class _ApplyFormState extends State<_ApplyForm> {
  final _message = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _message.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _loading = true);
    try {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      var studentName = widget.studentName;
      if (uid != null) {
        final userSnap = await FirebaseFirestore.instance
            .collection('users')
            .doc(uid)
            .get();
        studentName = userSnap.data()?['name']?.toString() ?? studentName;
      }

      final result = await StudentApplicationService.instance.applyToUniversity(
        universityId: widget.universityId,
        universityNameAr:
            (widget.universityData['nameAr'] ??
                    widget.universityData['name'] ??
                    '')
                .toString()
                .trim(),
        universityNameEn:
            (widget.universityData['nameEn'] ??
                    widget.universityData['name'] ??
                    '')
                .toString()
                .trim(),
        majorAr: (widget.major['nameAr'] ?? widget.major['name'] ?? '')
            .toString()
            .trim(),
        majorEn: (widget.major['nameEn'] ?? widget.major['name'] ?? '')
            .toString()
            .trim(),
        studentName: studentName,
        serviceFee: widget.serviceFee,
        studentMessage: _message.text,
      );

      if (!mounted) return;
      Navigator.pop(context);

      final snap = await FirebaseFirestore.instance
          .collection('applications')
          .doc(result.applicationId)
          .get();
      final data = snap.data() ?? {};

      if (!context.mounted) return;
      await _showApplySuccessDialog(
        context,
        result: result,
        applicationData: data,
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              e.toString().replaceFirst('Bad state: ', ''),
              style: GoogleFonts.cairo(),
            ),
            backgroundColor: kRed,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _showApplySuccessDialog(
    BuildContext context, {
    required ApplyToUniversityResult result,
    required Map<String, dynamic> applicationData,
  }) async {
    // Direct payment without dialog
    if (!context.mounted) return;

    await showPaymentCheckout(
      context,
      paymentId: result.paymentId,
      paymentData: {
        'amount': result.serviceFee,
        'label': ApplicationFees.paymentLabel(
          majorName: widget.majorName,
          universityName: widget.universityName,
        ),
        'status': 'required',
      },
    );

    if (!context.mounted) return;
    await Navigator.push(
      context,
      appSlideRoute(
        ApplicationDetailScreen(
          applicationId: result.applicationId,
          applicationData: applicationData,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      controller: widget.scrollController,
      children: [
        Center(
          child: Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: kDarkBorder,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          app.t('تقديم على الكلية', 'Apply to college'),
          style: GoogleFonts.cairo(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            color: kTextPrimary,
          ),
          textAlign: TextAlign.start,
        ),
        const SizedBox(height: 8),
        Text(
          '${widget.universityName} — ${widget.majorName}',
          style: GoogleFonts.cairo(
            fontSize: 14,
            color: kGold,
            fontWeight: FontWeight.w700,
          ),
          textAlign: TextAlign.start,
        ),
        const SizedBox(height: 16),
        ServiceFeePanel(serviceFee: widget.serviceFee),
        const SizedBox(height: 16),
        TextField(
          controller: _message,
          maxLines: 3,
          textAlign: TextAlign.start,
          style: GoogleFonts.cairo(color: kTextPrimary),
          decoration: InputDecoration(
            hintText: app.t(
              'رسالة للمكتب (رقمك أو وقت مناسب للتواصل)...',
              'Message to the office (phone or best time to call)...',
            ),
            hintStyle: GoogleFonts.cairo(color: kTextSecondary, fontSize: 13),
            filled: true,
            fillColor: kDarkBg,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppDesign.radiusButton),
              borderSide: const BorderSide(color: kDarkBorder),
            ),
          ),
        ),
        const SizedBox(height: 20),
        AppGoldButton(
          label: app.t(
            'تأكيد التقديم (${ApplicationFees.formatAmount(widget.serviceFee)})',
            'Confirm application (${ApplicationFees.formatAmount(widget.serviceFee)})',
          ),
          loading: _loading,
          onPressed: _submit,
          icon: Icons.send_rounded,
        ),
      ],
    );
  }
}
