import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/application_fees.dart';
import '../../core/constants/payment_methods.dart';
import 'payment_method_logo.dart';
import '../../core/l10n/app_locale.dart';
import '../../core/theme/app_design.dart';

/// Shows application service fee + how to pay (before or after applying).
class ServiceFeePanel extends StatelessWidget {
  final int serviceFee;
  final bool compact;
  final bool showSteps;

  const ServiceFeePanel({
    super.key,
    required this.serviceFee,
    this.compact = false,
    this.showSteps = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(compact ? 14 : 16),
      decoration: BoxDecoration(
        color: kGold.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppDesign.radiusCard),
        border: Border.all(color: kGold.withValues(alpha: 0.45)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: kGold.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.receipt_long_rounded, color: kGold, size: 26),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      app.t('رسوم خدمة التقديم', 'Application service fee'),
                      style: GoogleFonts.cairo(
                        fontSize: compact ? 13 : 14,
                        fontWeight: FontWeight.w800,
                        color: kTextPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      ApplicationFees.formatAmount(serviceFee),
                      style: GoogleFonts.cairo(
                        fontSize: compact ? 22 : 26,
                        fontWeight: FontWeight.w900,
                        color: kGold,
                      ),
                    ),
                    Text(
                      app.t(
                        'دفعة واحدة لمكتب GoUni — ليست مصاريف الجامعة السنوية',
                        'One-time GoUni office fee — not annual university tuition',
                      ),
                      style: GoogleFonts.cairo(fontSize: 11, color: kTextSecondary, height: 1.35),
                      textAlign: TextAlign.start,
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (showSteps) ...[
            const SizedBox(height: 14),
            _stepRow(
              '1',
              app.t('أكّد التقديم على الكلية', 'Confirm your college application'),
            ),
            _stepRow(
              '2',
              app.t('ادفع رسوم الخدمة من تبويب «الدفع»', 'Pay the service fee from the Payments tab'),
            ),
            _stepRow(
              '3',
              app.t('ارفع الإيصال — المكتب يراجع ويكمل ملفك', 'Upload receipt — the office reviews and completes your file'),
            ),
          ],
          const SizedBox(height: 12),
          Text(
            app.t('طرق الدفع المتاحة', 'Available payment methods'),
            style: GoogleFonts.cairo(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: kTextPrimary,
            ),
            textAlign: TextAlign.start,
          ),
          const SizedBox(height: 8),
          ...kPaymentMethods.take(2).map(
            (m) => Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  PaymentMethodLogo(method: m, size: 28),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '${m.label}: ${m.instructions.split('\n').first}',
                      style: GoogleFonts.cairo(fontSize: 11, color: kTextSecondary, height: 1.35),
                      textAlign: TextAlign.start,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _stepRow(String n, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 11,
            backgroundColor: kGold.withValues(alpha: 0.25),
            child: Text(
              n,
              style: GoogleFonts.cairo(fontSize: 11, fontWeight: FontWeight.w800, color: kGold),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: GoogleFonts.cairo(fontSize: 12, color: kTextPrimary, height: 1.35),
              textAlign: TextAlign.start,
            ),
          ),
        ],
      ),
    );
  }
}
