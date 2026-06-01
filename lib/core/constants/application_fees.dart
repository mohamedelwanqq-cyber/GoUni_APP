import '../l10n/app_locale.dart';
import '../../services/university_service.dart';

/// Default GoUni application service fee when not set on college/university.
const int kDefaultApplicationServiceFee = 1500;

/// Resolves the one-time application service fee for a college/major.
abstract final class ApplicationFees {
  static int resolveServiceFee({
    required Map<String, dynamic> major,
    Map<String, dynamic>? university,
  }) {
    final fromMajor = UniversityService.parseMoney(major['serviceFee']);
    if (fromMajor != null && fromMajor > 0) return fromMajor;

    if (university != null) {
      final fromUni = UniversityService.parseMoney(university['serviceFee']);
      if (fromUni != null && fromUni > 0) return fromUni;
    }

    return kDefaultApplicationServiceFee;
  }

  static String formatAmount(int amount) => '$amount ${app.t('ج.م', 'EGP')}';

  static String paymentLabel({
    required String majorName,
    required String universityName,
  }) =>
      app.t(
        'رسوم تقديم — $majorName ($universityName)',
        'Application fee — $majorName ($universityName)',
      );
}
