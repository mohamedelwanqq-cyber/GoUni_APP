import '../../core/l10n/app_locale.dart';

enum GoUniPackageId { basic, applicationSupport, vip }

class GoUniPackage {
  final GoUniPackageId id;
  final String nameAr;
  final String nameEn;
  final String? priceLabelAr;
  final String? priceLabelEn;
  final int? priceAmount;
  final bool featured;
  final List<String> featuresAr;
  final List<String> featuresEn;
  final String iconEmoji;
  final String? imageUrl;

  const GoUniPackage({
    required this.id,
    required this.nameAr,
    required this.nameEn,
    this.priceLabelAr,
    this.priceLabelEn,
    this.priceAmount,
    this.featured = false,
    required this.featuresAr,
    required this.featuresEn,
    this.iconEmoji = '🎓',
    this.imageUrl,
  });

  String get name => app.t(nameAr, nameEn);

  String get priceLabel {
    if (priceLabelAr != null || priceLabelEn != null) {
      return app.t(priceLabelAr ?? '', priceLabelEn ?? priceLabelAr ?? '');
    }
    if (priceAmount != null) {
      return app.t('$priceAmount ج.م', '$priceAmount EGP');
    }
    return '';
  }

  List<String> get features => app.isArabic ? featuresAr : featuresEn;

  Map<String, dynamic> toFirestoreMap({required int sortOrder}) => {
        'id': id.name,
        'nameAr': nameAr,
        'nameEn': nameEn,
        'priceLabelAr': priceLabelAr,
        'priceLabelEn': priceLabelEn,
        'priceAmount': priceAmount,
        'featured': featured,
        'featuresAr': featuresAr,
        'featuresEn': featuresEn,
        'iconEmoji': iconEmoji,
        'imageUrl': imageUrl,
        'sortOrder': sortOrder,
      };

  static GoUniPackage? fromFirestore(String docId, Map<String, dynamic> data) {
    GoUniPackageId? pid;
    for (final v in GoUniPackageId.values) {
      if (v.name == docId || v.name == data['id']?.toString()) {
        pid = v;
        break;
      }
    }
    if (pid == null) return null;
    return GoUniPackage(
      id: pid,
      nameAr: data['nameAr']?.toString() ?? '',
      nameEn: data['nameEn']?.toString() ?? '',
      priceLabelAr: data['priceLabelAr']?.toString(),
      priceLabelEn: data['priceLabelEn']?.toString(),
      priceAmount: (data['priceAmount'] as num?)?.toInt(),
      featured: data['featured'] == true,
      featuresAr: List<String>.from(data['featuresAr'] as List? ?? []),
      featuresEn: List<String>.from(data['featuresEn'] as List? ?? []),
      iconEmoji: data['iconEmoji']?.toString() ?? '🎓',
      imageUrl: data['imageUrl']?.toString(),
    );
  }
}

/// Official GoUni service packages — synced with gouni website pricing.
abstract final class GoUniPackages {
  static const freeInquiryNoteAr =
      'الرسائل والاستفسار المبدئي مجانًا. الاستشارة الكاملة والخدمات المتقدمة مدفوعة.';
  static const freeInquiryNoteEn =
      'Messaging and initial inquiry are free. Full consultation and premium services are paid.';

  static const List<GoUniPackage> all = [
    GoUniPackage(
      id: GoUniPackageId.basic,
      iconEmoji: '💬',
      nameAr: 'الاستشارة الأساسية',
      nameEn: 'Basic consultation',
      priceAmount: 499,
      featuresAr: [
        'توجيه جامعي أساسي',
        'توصيات جامعية',
        'استشارة عبر الواتساب',
      ],
      featuresEn: [
        'Essential university guidance',
        'University recommendations',
        'WhatsApp consultation',
      ],
    ),
    GoUniPackage(
      id: GoUniPackageId.applicationSupport,
      iconEmoji: '📋',
      nameAr: 'دعم التقديم',
      nameEn: 'Application support',
      priceAmount: 2499,
      featured: true,
      featuresAr: [
        'مساعدة في طلبات الالتحاق',
        'تجهيز المستندات والأوراق',
        'متابعة طلب الالتحاق',
        'التقديم في 7 جامعات',
      ],
      featuresEn: [
        'Application submission support',
        'Document preparation',
        'Application follow-up',
        'Apply to up to 7 universities',
      ],
    ),
    GoUniPackage(
      id: GoUniPackageId.vip,
      iconEmoji: '👑',
      nameAr: 'باقة الدعم VIP الكاملة',
      nameEn: 'Full VIP support',
      priceLabelAr: 'يبدأ من 7499 ج.م',
      priceLabelEn: 'From 7499 EGP',
      featuresAr: [
        'كل مميزات الباقات السابقة',
        'التقديم في عدد لا نهائي من الجامعات',
        'تولي التقديم بالكامل',
        'متابعة رسمية مع الجامعة',
        'المساعدة في السكن',
        'دعم طويل الأمد بعد الالتحاق',
      ],
      featuresEn: [
        'Everything in previous packages',
        'Unlimited university applications',
        'Full application handling',
        'Official follow-up with universities',
        'Housing assistance',
        'Long-term support after enrollment',
      ],
    ),
  ];

  static GoUniPackage? byId(GoUniPackageId id) {
    for (final p in all) {
      if (p.id == id) return p;
    }
    return null;
  }
}
