import 'package:url_launcher/url_launcher.dart';

import '../constants/app_links.dart';
import '../l10n/app_locale.dart';

abstract final class ExternalLinks {
  static Future<void> openPhone(String phone) async {
    final uri = Uri.parse('tel:$phone');
    if (await canLaunchUrl(uri)) await launchUrl(uri);
  }

  static Future<void> openWebsite([String? url]) async {
    final uri = Uri.parse(url ?? AppLinks.website);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  static Future<void> openWhatsApp({String? message}) async {
    final uri = Uri.parse(AppLinks.whatsAppUrl(message: message));
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  static String consultationWhatsAppMessage({String? packageName}) {
    if (packageName != null && packageName.isNotEmpty) {
      return app.t(
        'مرحباً GoUni، أريد الاستفسار عن باقة: $packageName',
        'Hello GoUni, I would like to inquire about the package: $packageName',
      );
    }
    return app.t(
      'مرحباً GoUni، أريد حجز استشارة جامعية',
      'Hello GoUni, I would like to book a university consultation',
    );
  }
}
