import 'package:flutter/material.dart' show IconData, Icons;

import '../l10n/app_locale.dart';

class GoUniServiceItem {
  final IconData icon;
  final String titleAr;
  final String titleEn;
  final String descAr;
  final String descEn;

  const GoUniServiceItem({
    required this.icon,
    required this.titleAr,
    required this.titleEn,
    required this.descAr,
    required this.descEn,
  });

  String get title => app.t(titleAr, titleEn);
  String get description => app.t(descAr, descEn);
}

class GoUniTestimonial {
  final String quoteAr;
  final String quoteEn;
  final String nameAr;
  final String nameEn;
  final String subtitleAr;
  final String subtitleEn;

  const GoUniTestimonial({
    required this.quoteAr,
    required this.quoteEn,
    required this.nameAr,
    required this.nameEn,
    required this.subtitleAr,
    required this.subtitleEn,
  });

  String get quote => app.t(quoteAr, quoteEn);
  String get name => app.t(nameAr, nameEn);
  String get subtitle => app.t(subtitleAr, subtitleEn);
}

abstract final class GoUniMarketingContent {
  static const stats = [
    (value: '4000+', labelAr: 'طالب تم توجيههم', labelEn: 'Students guided'),
    (value: '1500+', labelAr: 'كلية وتخصص', labelEn: 'Colleges & majors'),
    (value: '100+', labelAr: 'جامعة مشمولة', labelEn: 'Universities covered'),
    (value: '300+', labelAr: 'تخصص أكاديمي', labelEn: 'Academic majors'),
  ];

  static const certificateTypesAr = [
    'ثانوية عامة',
    'أمريكان دبلومة',
    'IGCSE',
    'IB',
    'STEM',
    'أزهر',
    'أخرى',
  ];

  static const certificateTypesEn = [
    'Thanaweya Amma',
    'American Diploma',
    'IGCSE',
    'IB',
    'STEM',
    'Azhar',
    'Other',
  ];

  static List<String> get certificateTypes =>
      app.isArabic ? certificateTypesAr : certificateTypesEn;

  static const services = [
    GoUniServiceItem(
      icon: Icons.school_outlined,
      titleAr: 'الاستشارات الجامعية',
      titleEn: 'University consulting',
      descAr: 'نصائح خبيرة حول اختيار المسار الأكاديمي المناسب.',
      descEn: 'Expert advice on choosing the right academic path.',
    ),
    GoUniServiceItem(
      icon: Icons.search_rounded,
      titleAr: 'المساعدة في الاختيار',
      titleEn: 'Selection support',
      descAr: 'مساعدتك في اختيار الجامعة التي تناسب ملفك.',
      descEn: 'Help choosing the university that fits your profile.',
    ),
    GoUniServiceItem(
      icon: Icons.menu_book_outlined,
      titleAr: 'دليل الجامعات المصرية',
      titleEn: 'Egypt universities guide',
      descAr: 'رؤى مفصلة حول الجامعات الخاصة والأهلية والدولية.',
      descEn: 'Detailed insights on private, national & international unis.',
    ),
    GoUniServiceItem(
      icon: Icons.assignment_turned_in_outlined,
      titleAr: 'دعم طلبات الالتحاق',
      titleEn: 'Application support',
      descAr: 'مساعدة خطوة بخطوة في عملية التقديم بالكامل.',
      descEn: 'Step-by-step help through the full application process.',
    ),
    GoUniServiceItem(
      icon: Icons.folder_copy_outlined,
      titleAr: 'تجهيز المستندات',
      titleEn: 'Document preparation',
      descAr: 'التأكد من أن جميع أوراقك مثالية وجاهزة.',
      descEn: 'Ensuring all your documents are perfect and ready.',
    ),
    GoUniServiceItem(
      icon: Icons.workspace_premium_outlined,
      titleAr: 'باقة الدعم VIP',
      titleEn: 'Full VIP support',
      descAr: 'باقة تتولى رحلتك الجامعية من البداية إلى النهاية.',
      descEn: 'Premium end-to-end university journey handling.',
    ),
    GoUniServiceItem(
      icon: Icons.home_work_outlined,
      titleAr: 'المساعدة في السكن',
      titleEn: 'Housing assistance',
      descAr: 'إيجاد ترتيبات معيشية آمنة ومريحة للطلاب.',
      descEn: 'Finding safe, comfortable student housing.',
    ),
    GoUniServiceItem(
      icon: Icons.support_agent_outlined,
      titleAr: 'دعم ما بعد الالتحاق',
      titleEn: 'Post-enrollment support',
      descAr: 'توجيه مستمر حتى بعد بدء دراستك.',
      descEn: 'Ongoing guidance after you start studying.',
    ),
  ];

  static List<Map<String, String>> marketingFaq() => [
        {
          'q_ar': 'ما هي GoUni وما الهدف منها؟',
          'q_en': 'What is GoUni and what is its purpose?',
          'a_ar':
              'GoUni منصة استشارات للقبول في الجامعات الخاصة والأهلية والدولية في مصر — نساعدك تختار وتقدّم بثقة.',
          'a_en':
              'GoUni is a consulting platform for admission to private, national and international universities in Egypt.',
        },
        {
          'q_ar': 'هل الاستشارة مجانية؟',
          'q_en': 'Is consultation free?',
          'a_ar':
              'الرسائل والاستفسار المبدئي مجاناً. الاستشارة الكاملة والخدمات المتقدمة مدفوعة حسب الباقة.',
          'a_en':
              'Initial messaging and inquiry are free. Full consultation and premium services are paid per package.',
        },
        {
          'q_ar': 'هل تساعدون في التقديم للجامعات؟',
          'q_en': 'Do you help with university applications?',
          'a_ar': 'نعم — من التقديم على كلية واحدة حتى باقة VIP للتقديم الكامل.',
          'a_en': 'Yes — from a single college application to full VIP application handling.',
        },
        {
          'q_ar': 'هل تساعدون في السكن الجامعي؟',
          'q_en': 'Do you help with student housing?',
          'a_ar': 'نعم، ضمن باقة VIP الكاملة وخدمات الدعم المتقدمة.',
          'a_en': 'Yes, within the full VIP package and advanced support services.',
        },
        {
          'q_ar': 'كيف يمكنني التواصل مع GoUni؟',
          'q_en': 'How can I contact GoUni?',
          'a_ar': 'عبر الشات في التطبيق، واتساب، أو الاتصال على أرقام خدمة العملاء.',
          'a_en': 'Via in-app chat, WhatsApp, or our customer service phone numbers.',
        },
        {
          'q_ar': 'هل تقدمون مساعدة في اختيار التخصص المناسب؟',
          'q_en': 'Do you help choose the right major?',
          'a_ar': 'نعم — نراجع ملفك ومجموعك وميزانيتك ونقترح تخصصات وجامعات مناسبة.',
          'a_en': 'Yes — we review your profile, score and budget and recommend suitable majors and universities.',
        },
        {
          'q_ar': 'هل تقدمون خدمات للجامعات الخاصة والأهلية والدولية؟',
          'q_en': 'Do you cover private, national and international universities?',
          'a_ar': 'نعم — دليل شامل لكل الأنواع في مصر مع مقارنة المصاريف والتخصصات.',
          'a_en': 'Yes — full coverage of all types in Egypt with fee and major comparisons.',
        },
        {
          'q_ar': 'هل يمكنني معرفة المصروفات والتفاصيل الخاصة بالجامعات؟',
          'q_en': 'Can I see university fees and details?',
          'a_ar': 'نعم — من دليل الجامعات في التطبيق والاستشارة مع المكتب.',
          'a_en': 'Yes — via the in-app university guide and consultation with our office.',
        },
      ];

  static const testimonials = [
    GoUniTestimonial(
      quoteAr:
          'GoUni ساعدتني ألاقي تخصص يناسب ميزانيتي وأهدافي المهنية. حسيت بالأمان طول الرحلة.',
      quoteEn:
          'GoUni helped me find a major that fit my budget and career goals. I felt safe throughout.',
      nameAr: 'Ahmed Mahmoud',
      nameEn: 'Ahmed Mahmoud',
      subtitleAr: 'BUE • هندسة',
      subtitleEn: 'BUE • Engineering',
    ),
    GoUniTestimonial(
      quoteAr:
          'دعمهم الـ VIP يتولى كل شيء من الأوراق إلى السكن. أنصح بهم لأي ولي أمر.',
      quoteEn: 'Their VIP support handles everything from papers to housing. Highly recommended.',
      nameAr: 'د. منى إبراهيم',
      nameEn: 'Dr. Mona Ibrahim',
      subtitleAr: 'ولي أمر',
      subtitleEn: 'Parent',
    ),
    GoUniTestimonial(
      quoteAr:
          'ساعدني في كل خطوة خاصة بالجامعة وحتى بعد التقديم كان بيتابع معايا. شكراً يا مهندس عمر.',
      quoteEn:
          'Helped me every step and followed up even after enrollment. Thank you Eng. Omar.',
      nameAr: 'Youssef Amin Abbas',
      nameEn: 'Youssef Amin Abbas',
      subtitleAr: 'GU University • طالب',
      subtitleEn: 'GU University • Student',
    ),
    GoUniTestimonial(
      quoteAr:
          'صفحة ناجحة للتقديم على الجامعات في مصر وقطر. شكراً مهندس عمر علوان.',
      quoteEn:
          'A successful page for university applications in Egypt and Qatar. Thank you Eng. Omar Elwan.',
      nameAr: 'د. محمد نصر',
      nameEn: 'Dr. Mohamed Nasr',
      subtitleAr: 'UH NAC • علاج طبيعي',
      subtitleEn: 'UH NAC • Physical Therapy',
    ),
    GoUniTestimonial(
      quoteAr:
          'من أحسن الناس في موضوع التقديمات — رشّحلي الجامعة اللي كنت عايزها واتقبلت في الكلية.',
      quoteEn:
          'One of the best people for applications — got me into the college I wanted.',
      nameAr: 'محمد مصطفى',
      nameEn: 'Mohamed Mostafa',
      subtitleAr: 'جامعة خاصة • طالب',
      subtitleEn: 'Private university • Student',
    ),
  ];
}
