import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:pin_code_fields/pin_code_fields.dart';

import '../../core/constants/app_colors.dart';
import '../../core/l10n/app_locale.dart';
import '../../services/payment_service.dart';

/// Card entry + bank OTP step (UI ready for Paymob/Stripe gateway hook).
class VisaPaymentFlow {
  static Future<bool> start(
    BuildContext context, {
    required String paymentDocId,
    required int amount,
  }) async {
    final cardNumber = TextEditingController();
    final expiry = TextEditingController();
    final cvv = TextEditingController();
    final holder = TextEditingController();

    final cardOk = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: Text(
          app.t('الدفع بالفيزا / ماستركارد', 'Visa / Mastercard Payment'),
          style: GoogleFonts.cairo(fontWeight: FontWeight.w700, fontSize: 16),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                app.t('المبلغ: $amount جنيه', 'Amount: $amount EGP'),
                style: GoogleFonts.cairo(fontWeight: FontWeight.w700, color: kNavy),
              ),
              const SizedBox(height: 12),
              _cardField(
                cardNumber,
                app.t('رقم البطاقة', 'Card number'),
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(16),
                  _CardNumberFormatter(),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: _cardField(
                      expiry,
                      'MM/YY',
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(4),
                        _ExpiryFormatter(),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _cardField(
                      cvv,
                      'CVV',
                      keyboardType: TextInputType.number,
                      obscure: true,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(4),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              _cardField(holder, app.t('اسم حامل البطاقة', 'Cardholder name')),
              const SizedBox(height: 8),
              Text(
                app.t(
                  'سيتم إرسال OTP من البنك على هاتفك المسجّل',
                  'Bank OTP will be sent to your registered phone',
                ),
                style: GoogleFonts.cairo(fontSize: 11, color: app.subText),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(app.t('إلغاء', 'Cancel'), style: GoogleFonts.cairo()),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: kGold),
            onPressed: () {
              final digits = cardNumber.text.replaceAll(' ', '');
              print('=== Visa Payment Debug ===');
              print('Card number: ${cardNumber.text}');
              print('Digits: $digits (length: ${digits.length})');
              print('Expiry: ${expiry.text} (length: ${expiry.text.length})');
              print('CVV: ${cvv.text} (length: ${cvv.text.length})');
              print('=========================');
              
              if (digits.length < 15 || expiry.text.length < 5 || cvv.text.length < 3) {
                ScaffoldMessenger.of(ctx).showSnackBar(
                  SnackBar(content: Text(app.t('أكمل بيانات البطاقة', 'Complete card details'))),
                );
                return;
              }
              Navigator.pop(ctx, true);
            },
            child: Text(
              app.t('التالي — OTP', 'Next — OTP'),
              style: GoogleFonts.cairo(color: kNavy, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );

    if (cardOk != true || !context.mounted) {
      cardNumber.dispose();
      expiry.dispose();
      cvv.dispose();
      holder.dispose();
      return false;
    }

    final last4 = cardNumber.text.replaceAll(' ', '');
    final masked = last4.length >= 4 ? last4.substring(last4.length - 4) : '****';
    final holderName = holder.text.trim();

    String? otpCode;
    final otpOk = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: Text(
          app.t('رمز التحقق OTP', 'OTP Verification'),
          style: GoogleFonts.cairo(fontWeight: FontWeight.w700),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              app.t(
                'أدخل الرمز المرسل من البنك لتأكيد الدفع',
                'Enter the code sent by your bank',
              ),
              style: GoogleFonts.cairo(fontSize: 13, color: app.subText),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Directionality(
              textDirection: TextDirection.ltr,
              child: MaterialPinField(
                length: 6,
                onCompleted: (c) => otpCode = c,
                theme: const MaterialPinTheme(
                  shape: MaterialPinShape.outlined,
                  cellSize: Size(40, 48),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(app.t('إلغاء', 'Cancel'), style: GoogleFonts.cairo()),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: kGold),
            onPressed: () {
              if (otpCode == null || otpCode!.length < 6) {
                ScaffoldMessenger.of(ctx).showSnackBar(
                  SnackBar(content: Text(app.t('أدخل 6 أرقام', 'Enter 6 digits'))),
                );
                return;
              }
              Navigator.pop(ctx, true);
            },
            child: Text(
              app.t('تأكيد الدفع', 'Confirm payment'),
              style: GoogleFonts.cairo(color: kNavy, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );

    cardNumber.dispose();
    expiry.dispose();
    cvv.dispose();
    holder.dispose();

    if (otpOk != true || otpCode == null) return false;

    await PaymentService.instance.submitVisaPayment(
      paymentDocId: paymentDocId,
      cardLast4: masked,
      otpVerified: true,
      cardholderName: holderName,
    );

    return true;
  }

  static Widget _cardField(
    TextEditingController c,
    String hint, {
    TextInputType? keyboardType,
    bool obscure = false,
    List<TextInputFormatter>? inputFormatters,
  }) {
    return TextField(
      controller: c,
      keyboardType: keyboardType,
      obscureText: obscure,
      inputFormatters: inputFormatters,
      style: GoogleFonts.cairo(),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: GoogleFonts.cairo(fontSize: 13),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      ),
    );
  }
}

class _CardNumberFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    final digits = newValue.text.replaceAll(RegExp(r'\D'), '');
    final buf = StringBuffer();
    for (var i = 0; i < digits.length && i < 16; i++) {
      if (i > 0 && i % 4 == 0) buf.write(' ');
      buf.write(digits[i]);
    }
    return TextEditingValue(text: buf.toString(), selection: TextSelection.collapsed(offset: buf.length));
  }
}

class _ExpiryFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    final digits = newValue.text.replaceAll(RegExp(r'\D'), '');
    if (digits.length <= 2) {
      return TextEditingValue(text: digits, selection: TextSelection.collapsed(offset: digits.length));
    }
    final t = '${digits.substring(0, 2)}/${digits.substring(2, digits.length.clamp(0, 2))}';
    return TextEditingValue(text: t, selection: TextSelection.collapsed(offset: t.length));
  }
}
