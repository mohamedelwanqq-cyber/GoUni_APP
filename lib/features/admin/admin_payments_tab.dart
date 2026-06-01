import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/constants/app_colors.dart';
import '../../core/l10n/app_locale.dart';
import '../../core/theme/app_design.dart';
import '../../services/payment_service.dart';
import '../../services/admin_service.dart';
import '../../shared/widgets/design_system.dart';

/// Admin inbox: approve or reject student payment submissions.
class AdminPaymentsTab extends StatefulWidget {
  const AdminPaymentsTab({super.key});

  @override
  State<AdminPaymentsTab> createState() => _AdminPaymentsTabState();
}

class _AdminPaymentsTabState extends State<AdminPaymentsTab> {
  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: AdminService.instance.getPayments(status: 'pending_verification'),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: kGold, strokeWidth: 2));
        }
        if (snap.hasError) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.error_outline, color: kRed, size: 48),
                const SizedBox(height: 16),
                Text(
                  app.t('فشل تحميل المدفوعات', 'Failed to load payments'),
                  style: GoogleFonts.cairo(color: kTextSecondary),
                ),
                const SizedBox(height: 8),
                Text(
                  snap.error.toString(),
                  style: GoogleFonts.cairo(fontSize: 12, color: kTextSecondary),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  onPressed: () => setState(() {}),
                  icon: const Icon(Icons.refresh, color: kNavy),
                  label: Text(
                    app.t('إعادة المحاولة', 'Retry'),
                    style: GoogleFonts.cairo(color: kNavy),
                  ),
                  style: ElevatedButton.styleFrom(backgroundColor: kGold),
                ),
              ],
            ),
          );
        }
        final docs = snap.data?.docs ?? [];
        if (docs.isEmpty) {
          return AppEmptyState(
            icon: Icons.payments_outlined,
            title: app.t('لا مدفوعات بانتظار المراجعة', 'No payments pending review'),
            subtitle: app.t(
              'ستظهر هنا عندما يرفع الطالب إيصالاً أو يُرسل دفعة',
              'Payments appear here when students submit receipts',
            ),
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: docs.length,
          itemBuilder: (_, i) => _PaymentReviewCard(doc: docs[i]),
        );
      },
    );
  }
}

class _PaymentReviewCard extends StatefulWidget {
  final QueryDocumentSnapshot<Map<String, dynamic>> doc;

  const _PaymentReviewCard({required this.doc});

  @override
  State<_PaymentReviewCard> createState() => _PaymentReviewCardState();
}

class _PaymentReviewCardState extends State<_PaymentReviewCard> {
  bool _busy = false;
  String? _studentName;

  Map<String, dynamic> get _data => widget.doc.data();

  @override
  void initState() {
    super.initState();
    _loadStudentName();
  }

  Future<void> _loadStudentName() async {
    final studentId = _data['studentId']?.toString() ?? '';
    if (studentId.isEmpty) return;

    try {
      final studentDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(studentId)
          .get();
      if (studentDoc.exists) {
        setState(() {
          _studentName = studentDoc.data()?['name']?.toString() ?? studentId;
        });
      }
    } catch (e) {
      print('Error loading student name: $e');
    }
  }

  Future<void> _verify(bool approved) async {
    setState(() => _busy = true);
    try {
      await PaymentService.instance.verifyPayment(widget.doc.id, approved: approved);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              approved
                  ? app.t('تم اعتماد الدفعة', 'Payment approved')
                  : app.t('تم رفض الدفعة', 'Payment rejected'),
              style: GoogleFonts.cairo(),
            ),
            backgroundColor: approved ? kGreen : kOrange,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('$e'), backgroundColor: kRed),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final label = _data['label']?.toString() ?? app.t('دفعة', 'Payment');
    final amount = (_data['amount'] as num?)?.toInt();
    final method = _data['paymentMethod']?.toString() ?? '';
    final ref = _data['paymentReference']?.toString() ?? '';
    final receiptUrl = _data['receiptUrl']?.toString();
    final studentId = _data['studentId']?.toString() ?? '';

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: AppDesign.cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(label, style: GoogleFonts.cairo(fontWeight: FontWeight.w800, color: kTextPrimary, fontSize: 16)),
          if (amount != null)
            Text(
              app.t('$amount جنيه', '$amount EGP'),
              style: GoogleFonts.cairo(color: kGold, fontWeight: FontWeight.w700),
            ),
          const SizedBox(height: 6),
          Text(
            '${app.t('الطالب', 'Student')}: ${_studentName ?? studentId}',
            style: GoogleFonts.cairo(fontSize: 11, color: kTextSecondary),
          ),
          if (method.isNotEmpty)
            Text(
              '${app.t('الطريقة', 'Method')}: $method',
              style: GoogleFonts.cairo(fontSize: 12, color: kTextSecondary),
            ),
          if (ref.isNotEmpty)
            Text(
              '${app.t('المرجع', 'Reference')}: $ref',
              style: GoogleFonts.cairo(fontSize: 12, color: kTextSecondary),
            ),
          if (receiptUrl != null && receiptUrl.isNotEmpty) ...[
            const SizedBox(height: 8),
            TextButton.icon(
              onPressed: () async {
                final uri = Uri.parse(receiptUrl);
                if (await canLaunchUrl(uri)) {
                  await launchUrl(uri, mode: LaunchMode.externalApplication);
                }
              },
              icon: const Icon(Icons.receipt_long, color: kGold, size: 18),
              label: Text(
                app.t('عرض الإيصال', 'View receipt'),
                style: GoogleFonts.cairo(color: kGold, fontWeight: FontWeight.w700),
              ),
            ),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: _busy ? null : () => _verify(false),
                  style: OutlinedButton.styleFrom(foregroundColor: kRed),
                  child: Text(app.t('رفض', 'Reject'), style: GoogleFonts.cairo(fontWeight: FontWeight.w700)),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ElevatedButton(
                  onPressed: _busy ? null : () => _verify(true),
                  style: ElevatedButton.styleFrom(backgroundColor: kGreen),
                  child: _busy
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : Text(
                          app.t('اعتماد', 'Approve'),
                          style: GoogleFonts.cairo(fontWeight: FontWeight.w700, color: Colors.white),
                        ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
