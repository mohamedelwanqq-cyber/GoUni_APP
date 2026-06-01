import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/payment_methods.dart';
import '../../shared/widgets/payment_method_logo.dart';
import '../../core/l10n/app_locale.dart';
import '../../core/theme/app_design.dart';
import '../../services/payment_service.dart';
import '../../shared/widgets/design_system.dart';
import 'visa_payment_flow.dart';

/// Opens payment method picker and completes checkout for one payment row.
Future<void> showPaymentCheckout(
  BuildContext context, {
  required String paymentId,
  required Map<String, dynamic> paymentData,
}) {
  print('=== showPaymentCheckout called ===');
  print('Payment ID: $paymentId');
  print('Payment Data: $paymentData');
  final amount = (paymentData['amount'] as num?)?.toInt() ?? 0;
  final label = paymentData['label']?.toString() ?? app.t('دفعة', 'Payment');
  print('Amount: $amount');
  print('Label: $label');

  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => _PaymentMethodSheet(
      paymentId: paymentId,
      amount: amount,
      label: label,
    ),
  );
}

class _PaymentMethodSheet extends StatelessWidget {
  final String paymentId;
  final int amount;
  final String label;

  const _PaymentMethodSheet({
    required this.paymentId,
    required this.amount,
    required this.label,
  });

  Future<void> _onMethod(BuildContext context, PaymentMethodInfo method) async {
    Navigator.pop(context);

    if (method.id == PaymentMethodId.visa) {
      final ok = await VisaPaymentFlow.start(
        context,
        paymentDocId: paymentId,
        amount: amount,
      );
      if (ok && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              app.t('تم إرسال الدفع للمراجعة', 'Payment submitted for review'),
              style: GoogleFonts.cairo(),
            ),
            backgroundColor: kGreen,
          ),
        );
      }
      return;
    }

    if (!context.mounted) return;
    await _manualPaymentDialog(context, method);
  }

  Future<void> _manualPaymentDialog(BuildContext context, PaymentMethodInfo method) async {
    final reference = TextEditingController();
    var loading = false;
    Uint8List? receiptBytes;
    String? receiptName;

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          backgroundColor: kSurface3D,
          title: Text(
            method.label,
            style: GoogleFonts.cairo(color: kTextPrimary, fontWeight: FontWeight.w800),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  method.instructions,
                  style: GoogleFonts.cairo(fontSize: 13, color: kTextSecondary, height: 1.4),
                  textAlign: TextAlign.start,
                ),
                const SizedBox(height: 12),
                Text(
                  '${app.t('المبلغ', 'Amount')}: $amount ${app.t('ج.م', 'EGP')}',
                  style: GoogleFonts.cairo(fontWeight: FontWeight.w700, color: kHighlight),
                  textAlign: TextAlign.start,
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: reference,
                  textAlign: TextAlign.start,
                  style: GoogleFonts.cairo(color: kTextPrimary),
                  decoration: InputDecoration(
                    hintText: app.t('رقم العملية / المرجع', 'Transaction reference'),
                    hintStyle: GoogleFonts.cairo(color: kTextSecondary),
                    filled: true,
                    fillColor: kElevated,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: loading
                      ? null
                      : () async {
                          final result = await FilePicker.platform.pickFiles(
                            type: FileType.custom,
                            allowedExtensions: ['jpg', 'jpeg', 'png', 'pdf'],
                            withData: true,
                          );
                          if (result == null || result.files.isEmpty) return;
                          final file = result.files.first;
                          setS(() {
                            receiptBytes = file.bytes;
                            receiptName = file.name;
                          });
                        },
                  icon: const Icon(Icons.upload_file, color: kHighlight),
                  label: Text(
                    receiptName ?? app.t('رفع إيصال الدفع', 'Upload payment receipt'),
                    style: GoogleFonts.cairo(color: kTextPrimary),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: loading ? null : () => Navigator.pop(ctx),
              child: Text(app.t('إلغاء', 'Cancel'), style: GoogleFonts.cairo(color: kTextSecondary)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: kHighlight, foregroundColor: kVoidBlack),
              onPressed: loading
                  ? null
                  : () async {
                      if (reference.text.trim().isEmpty) {
                        ScaffoldMessenger.of(ctx).showSnackBar(
                          SnackBar(
                            content: Text(
                              app.t('أدخل رقم العملية', 'Enter transaction reference'),
                              style: GoogleFonts.cairo(),
                            ),
                          ),
                        );
                        return;
                      }
                      if (method.requiresReceipt && receiptBytes == null) {
                        ScaffoldMessenger.of(ctx).showSnackBar(
                          SnackBar(
                            content: Text(
                              app.t('ارفع صورة الإيصال', 'Upload receipt image'),
                              style: GoogleFonts.cairo(),
                            ),
                          ),
                        );
                        return;
                      }
                      setS(() => loading = true);
                      try {
                        await PaymentService.instance.submitPayment(
                          paymentDocId: paymentId,
                          paymentMethod: method.firestoreKey,
                          paymentReference: reference.text.trim(),
                          receiptBytes: receiptBytes,
                          receiptFileName: receiptName,
                          receiptContentType: receiptName?.toLowerCase().endsWith('.pdf') == true
                              ? 'application/pdf'
                              : 'image/jpeg',
                        );
                        if (ctx.mounted) Navigator.pop(ctx);
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                app.t('تم إرسال الدفع للمراجعة', 'Payment submitted for review'),
                                style: GoogleFonts.cairo(),
                              ),
                              backgroundColor: kGreen,
                            ),
                          );
                        }
                      } catch (e) {
                        if (ctx.mounted) {
                          ScaffoldMessenger.of(ctx).showSnackBar(
                            SnackBar(content: Text('$e', style: GoogleFonts.cairo())),
                          );
                          setS(() => loading = false);
                        }
                      }
                    },
              child: loading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2, color: kVoidBlack),
                    )
                  : Text(
                      app.t('تأكيد', 'Confirm'),
                      style: GoogleFonts.cairo(fontWeight: FontWeight.w800),
                    ),
            ),
          ],
        ),
      ),
    );
    reference.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Container(
        margin: const EdgeInsets.fromLTRB(12, 0, 12, 20),
        decoration: BoxDecoration(
          color: kSurface3D,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: kHighlight.withValues(alpha: 0.12)),
          boxShadow: AppDesign.depthShadow(lift: 24),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 10),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: kTextSecondary.withValues(alpha: 0.4),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    app.t('اختر طريقة الدفع', 'Choose payment method'),
                    style: GoogleFonts.cairo(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: kTextPrimary,
                    ),
                    textAlign: TextAlign.start,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '$label — $amount ${app.t('ج.م', 'EGP')}',
                    style: GoogleFonts.cairo(fontSize: 13, color: kTextSecondary),
                    textAlign: TextAlign.start,
                  ),
                ],
              ),
            ),
            ...kPaymentMethods.map(
              (m) => Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () => _onMethod(context, m),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(
                        color: kElevated,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: kHighlight.withValues(alpha: 0.1)),
                      ),
                      child: Row(
                        textDirection: TextDirection.rtl,
                        children: [
                          PaymentMethodLogo(method: m, size: 44),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              m.label,
                              style: GoogleFonts.cairo(
                                fontWeight: FontWeight.w700,
                                color: kTextPrimary,
                                fontSize: 15,
                              ),
                              textAlign: TextAlign.start,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Icon(
                            Icons.chevron_left,
                            color: kTextSecondary,
                            size: 24,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }
}
