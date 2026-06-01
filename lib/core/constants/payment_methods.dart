import '../l10n/app_locale.dart';
import 'app_links.dart';

/// Visa disabled until a real payment gateway is integrated.
const kEnableVisaPayment = false;

enum PaymentMethodId {
  vodafoneCash,
  instapay,
  fawry,
  visa,
}

class PaymentMethodInfo {
  final PaymentMethodId id;
  final String firestoreKey;
  /// Fallback emoji if [logoAsset] missing.
  final String icon;
  /// `assets/payments/...` — PNG or SVG brand logo.
  final String? logoAsset;
  final bool requiresReceipt;

  const PaymentMethodInfo({
    required this.id,
    required this.firestoreKey,
    required this.icon,
    this.logoAsset,
    this.requiresReceipt = true,
  });

  String get label {
    switch (id) {
      case PaymentMethodId.vodafoneCash:
        return app.t('فودافون كاش', 'Vodafone Cash');
      case PaymentMethodId.instapay:
        return app.t('إنستاباي', 'InstaPay');
      case PaymentMethodId.fawry:
        return app.t('فوري', 'Fawry');
      case PaymentMethodId.visa:
        return app.t('فيزا / ماستركارد', 'Visa / Mastercard');
    }
  }

  String get instructions {
    switch (id) {
      case PaymentMethodId.vodafoneCash:
        return app.t(
          'حوّل المبلغ إلى رقم فودافون كاش:\n${AppLinks.vodafoneCashNumber}\nثم أدخل رقم العملية وارفع صورة الإيصال.',
          'Transfer to Vodafone Cash:\n${AppLinks.vodafoneCashNumber}\nThen enter reference and upload receipt.',
        );
      case PaymentMethodId.instapay:
        return app.t(
          'حوّل عبر إنستاباي إلى الرقم:\n${AppLinks.instaPayNumber}\nثم أدخل رقم المرجع وارفع الإيصال.',
          'Pay via InstaPay to:\n${AppLinks.instaPayNumber}\nThen enter reference and upload receipt.',
        );
      case PaymentMethodId.fawry:
        return app.t(
          'ادفع من أي ماكينة فوري أو تطبيق فوري باستخدام كود الخدمة: GOUNI\nثم أدخل رقم العملية.',
          'Pay at Fawry with service code: GOUNI\nThen enter transaction reference.',
        );
      case PaymentMethodId.visa:
        return app.t(
          'أدخل رقم البطاقة والـ CVV ثم أكّد برمز OTP من البنك.',
          'Enter card number and CVV, then confirm with bank OTP.',
        );
    }
  }
}

const kPaymentMethods = [
  PaymentMethodInfo(
    id: PaymentMethodId.vodafoneCash,
    firestoreKey: 'vodafone_cash',
    icon: '📱',
    logoAsset: 'assets/payments/vodafone_cash.svg',
  ),
  PaymentMethodInfo(
    id: PaymentMethodId.instapay,
    firestoreKey: 'instapay',
    icon: '⚡',
    logoAsset: 'assets/payments/instapay.png',
  ),
  PaymentMethodInfo(
    id: PaymentMethodId.fawry,
    firestoreKey: 'fawry',
    icon: '🏪',
    logoAsset: 'assets/payments/fawry.svg',
  ),
  if (kEnableVisaPayment)
    PaymentMethodInfo(
      id: PaymentMethodId.visa,
      firestoreKey: 'visa',
      icon: '💳',
      requiresReceipt: false,
    ),
];
