/// روابط واتصال GoUni الظاهرة في شاشة الدخول.
class AppLinks {
  AppLinks._();

  static const String website = 'https://gouni-1081457044028.europe-west2.run.app/';

  static const String supportPhone1 = '01028241002';
  static const String supportPhone2 = '01004564067';

  /// فودافون كاش — استلام المدفوعات
  static const String vodafoneCashNumber = supportPhone1;

  /// إنستاباي — استلام المدفوعات
  static const String instaPayNumber = supportPhone2;

  static const String poweredBy = 'GoUni Team';

  /// واتساب المكتب (Egypt +20)
  static String get whatsAppE164 => '20${supportPhone1.replaceFirst(RegExp(r'^0'), '')}';

  static String whatsAppUrl({String? message}) {
    final base = 'https://wa.me/$whatsAppE164';
    if (message == null || message.trim().isEmpty) return base;
    return '$base?text=${Uri.encodeComponent(message.trim())}';
  }

  /// قسم المدونة على الموقع
  static String get blogUrl => website;
}
