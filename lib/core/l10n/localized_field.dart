import 'app_locale.dart';

/// Bilingual Firestore fields: `nameAr` / `nameEn` with fallback to legacy `name`.
class L10n {
  L10n._();

  static String field(
    Map<String, dynamic>? data, {
    required String arKey,
    required String enKey,
    String? legacyKey,
  }) {
    if (data == null) return '';
    final ar = data[arKey]?.toString().trim() ?? '';
    final en = data[enKey]?.toString().trim() ?? '';
    final legacy = legacyKey != null ? (data[legacyKey]?.toString().trim() ?? '') : '';
    if (app.isArabic) {
      return ar.isNotEmpty ? ar : (legacy.isNotEmpty ? legacy : en);
    }
    return en.isNotEmpty ? en : (legacy.isNotEmpty ? legacy : ar);
  }

  static String universityName(Map<String, dynamic>? data) =>
      field(data, arKey: 'nameAr', enKey: 'nameEn', legacyKey: 'name');

  static String universityCity(Map<String, dynamic>? data) =>
      field(data, arKey: 'cityAr', enKey: 'cityEn', legacyKey: 'city');

  static String universityDescription(Map<String, dynamic>? data) =>
      field(data, arKey: 'descriptionAr', enKey: 'descriptionEn', legacyKey: 'description');

  static String universityCountry(Map<String, dynamic>? data) =>
      field(data, arKey: 'countryAr', enKey: 'countryEn', legacyKey: 'country');

  static String majorName(Map<String, dynamic>? data) =>
      field(data, arKey: 'nameAr', enKey: 'nameEn', legacyKey: 'name');

  static String announcementTitle(Map<String, dynamic>? data) =>
      field(data, arKey: 'titleAr', enKey: 'titleEn');

  static String announcementBody(Map<String, dynamic>? data) =>
      field(data, arKey: 'bodyAr', enKey: 'bodyEn');

  static String eventTitle(Map<String, dynamic>? data) =>
      field(data, arKey: 'titleAr', enKey: 'titleEn');

  static String eventDescription(Map<String, dynamic>? data) =>
      field(data, arKey: 'descriptionAr', enKey: 'descriptionEn');

  static String applicationUniversity(Map<String, dynamic>? data) => field(
        data,
        arKey: 'universityNameAr',
        enKey: 'universityNameEn',
        legacyKey: 'universityName',
      );

  static String applicationMajor(Map<String, dynamic>? data) => field(
        data,
        arKey: 'majorAr',
        enKey: 'majorEn',
        legacyKey: 'major',
      );

  static String documentName(Map<String, dynamic>? data) =>
      field(data, arKey: 'nameAr', enKey: 'nameEn', legacyKey: 'name');

  /// Search across both languages.
  static String searchBlob(Map<String, dynamic>? data, List<String> keys) {
    if (data == null) return '';
    final parts = <String>[];
    for (final k in keys) {
      final v = data[k]?.toString();
      if (v != null && v.isNotEmpty) parts.add(v.toLowerCase());
    }
    return parts.join(' ');
  }

  static String universityTypeLabel(String? typeKey) {
    switch (typeKey) {
      case 'دولية':
      case 'international':
        return app.t('دولية', 'International');
      case 'أهلية':
      case 'national':
        return app.t('أهلية', 'National');
      case 'خاصة':
      case 'private':
      default:
        return app.t('خاصة', 'Private');
    }
  }
}
