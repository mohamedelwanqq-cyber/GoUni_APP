import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';

import '../l10n/app_locale.dart';

bool _dateLocalesReady = false;

/// مطلوب قبل استخدام DateFormat بـ locale عربي/إنجليزي (يتجنب LocaleDataException).
Future<void> ensureDateLocales() async {
  if (_dateLocalesReady) return;
  await initializeDateFormatting('ar');
  await initializeDateFormatting('en');
  _dateLocalesReady = true;
}

String formatDateYMMMd(DateTime date) {
  final locale = app.isArabic ? 'ar' : 'en';
  try {
    return DateFormat.yMMMd(locale).format(date);
  } catch (_) {
    return DateFormat.yMMMd().format(date);
  }
}

String formatDateYMMMdJm(DateTime date) {
  final locale = app.isArabic ? 'ar' : 'en';
  try {
    return DateFormat.yMMMd(locale).add_jm().format(date);
  } catch (_) {
    return DateFormat.yMMMd().add_jm().format(date);
  }
}
