import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/l10n/app_locale.dart';

/// أخبار المكتب، مواعيد، أسئلة شائعة.
class ContentService {
  ContentService._();
  static final ContentService instance = ContentService._();

  final _db = FirebaseFirestore.instance;

  /// بدون فلتر مركّب — يتجنب خطأ فهرس Firestore؛ الفلترة في الواجهة.
  Stream<QuerySnapshot<Map<String, dynamic>>> watchAnnouncements() {
    return _db
        .collection('announcements')
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  static bool isAnnouncementActive(Map<String, dynamic> data) {
    return data['active'] != false;
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> watchEvents() {
    return _db.collection('events').orderBy('eventDate', descending: false).snapshots();
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> watchFaq() {
    return _db.collection('faq_items').orderBy('order').snapshots();
  }

  List<Map<String, String>> defaultFaqItems() {
    return [
      {
        'q_ar': 'كيف أرفع أوراقي؟',
        'q_en': 'How do I upload documents?',
        'a_ar': 'من تبويب «أوراقي» اختر المستند واضغط «رفع صورة».',
        'a_en': 'Open My Documents, pick a item, tap Upload photo.',
      },
      {
        'q_ar': 'كيف أتابع حالة تقديمي؟',
        'q_en': 'How do I track my application?',
        'a_ar': 'من «مسار الملف» أو تفاصيل التقديم — ستظهر الخطوات مع التواريخ.',
        'a_en': 'Use Application track or application details for steps and dates.',
      },
      {
        'q_ar': 'كيف أتواصل مع المكتب؟',
        'q_en': 'How do I contact the office?',
        'a_ar': 'من تبويب «الشات» أرسل رسالتك وسيرد عليك فريق المكتب.',
        'a_en': 'Use Chat to message the office team.',
      },
      {
        'q_ar': 'كيف أدفع المصاريف؟',
        'q_en': 'How do I pay fees?',
        'a_ar': 'من «الدفع» اختر الدفعة واتبع التعليمات (تفعيل بوابة الدفع قريباً).',
        'a_en': 'Open Payments and follow instructions (online gateway coming soon).',
      },
    ];
  }

  String faqQuestion(Map<String, dynamic> data) =>
      app.isArabic ? (data['questionAr'] ?? data['q_ar'] ?? '').toString() : (data['questionEn'] ?? data['q_en'] ?? data['questionAr'] ?? '').toString();

  String faqAnswer(Map<String, dynamic> data) =>
      app.isArabic ? (data['answerAr'] ?? data['a_ar'] ?? '').toString() : (data['answerEn'] ?? data['a_en'] ?? data['answerAr'] ?? '').toString();

  String announcementTitle(Map<String, dynamic> data) =>
      app.isArabic
          ? (data['titleAr'] ?? '').toString()
          : (data['titleEn'] ?? data['titleAr'] ?? '').toString();

  String announcementBody(Map<String, dynamic> data) =>
      app.isArabic
          ? (data['bodyAr'] ?? '').toString()
          : (data['bodyEn'] ?? data['bodyAr'] ?? '').toString();

  String eventTitle(Map<String, dynamic> data) =>
      app.isArabic
          ? (data['titleAr'] ?? '').toString()
          : (data['titleEn'] ?? data['titleAr'] ?? '').toString();

  String eventDescription(Map<String, dynamic> data) =>
      app.isArabic
          ? (data['descriptionAr'] ?? '').toString()
          : (data['descriptionEn'] ?? data['descriptionAr'] ?? '').toString();
}
