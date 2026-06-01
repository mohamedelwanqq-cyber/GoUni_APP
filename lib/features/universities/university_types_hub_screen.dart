import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/constants/app_colors.dart';
import '../../core/l10n/app_locale.dart';
import '../../core/navigation/app_page_route.dart';
import '../../core/theme/app_design.dart';
import '../../shared/widgets/go_uni_app_bar.dart';
import 'universities_screen.dart';

/// Landing hub matching website: private / national / international.
class UniversityTypesHubScreen extends StatelessWidget {
  final Map<String, dynamic>? userData;

  const UniversityTypesHubScreen({super.key, this.userData});

  static const _types = [
    (
      key: 'خاصة',
      countHint: 39,
      titleAr: 'الجامعات الخاصة',
      titleEn: 'Private universities',
      descAr: 'تغطية كاملة للجامعات الخاصة في مصر مع المميزات والتكاليف.',
      descEn: 'Full coverage of private universities in Egypt with fees and highlights.',
      icon: Icons.apartment_rounded,
      color: kGold,
    ),
    (
      key: 'أهلية',
      countHint: 34,
      titleAr: 'الجامعات الأهلية',
      titleEn: 'National universities',
      descAr: 'دليل الجامعات الأهلية والتخصصات بأسعار تنافسية.',
      descEn: 'National universities and majors at competitive costs.',
      icon: Icons.account_balance_rounded,
      color: kGreen,
    ),
    (
      key: 'دولية',
      countHint: 7,
      titleAr: 'أفرع الجامعات الدولية',
      titleEn: 'International branches',
      descAr: 'أفرع الجامعات الدولية في مصر والمناهج العالمية.',
      descEn: 'International university branches and global curricula in Egypt.',
      icon: Icons.public_rounded,
      color: Colors.lightBlueAccent,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kDarkBg,
      appBar: GoUniAppBar(title: app.t('مسارات الجامعات', 'University paths')),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance
            .collection('universities')
            .where('active', isEqualTo: true)
            .snapshots(),
        builder: (context, snap) {
          final docs = snap.data?.docs ?? [];
          int countFor(String type) =>
              docs.where((d) => d.data()['type']?.toString() == type).length;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                app.t(
                  'اختر نوع المؤسسة لاستعراض الجامعات المناسبة',
                  'Choose an institution type to browse matching universities',
                ),
                style: GoogleFonts.cairo(color: kTextSecondary, height: 1.4),
                textAlign: TextAlign.start,
              ),
              const SizedBox(height: 16),
              ..._types.map((t) {
                final live = countFor(t.key);
                final count = live > 0 ? live : t.countHint;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _TypeCard(
                    title: app.t(t.titleAr, t.titleEn),
                    description: app.t(t.descAr, t.descEn),
                    count: count,
                    icon: t.icon,
                    color: t.color,
                    onTap: () {
                      Navigator.push(
                        context,
                        appSlideRoute(
                          UniversitiesScreen(
                            userData: userData,
                            initialFilter: t.key,
                          ),
                        ),
                      );
                    },
                  ),
                );
              }),
            ],
          );
        },
      ),
    );
  }
}

class _TypeCard extends StatelessWidget {
  final String title;
  final String description;
  final int count;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _TypeCard({
    required this.title,
    required this.description,
    required this.count,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: kDarkCard,
      borderRadius: BorderRadius.circular(AppDesign.radiusCard),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppDesign.radiusCard),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppDesign.radiusCard),
            border: Border.all(color: color.withValues(alpha: 0.35)),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 28),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: GoogleFonts.cairo(
                        fontWeight: FontWeight.w800,
                        color: kTextPrimary,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      description,
                      style: GoogleFonts.cairo(fontSize: 12, color: kTextSecondary, height: 1.35),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      app.t('$count مؤسسة', '$count institutions'),
                      style: GoogleFonts.cairo(
                        fontSize: 12,
                        color: color,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: color),
            ],
          ),
        ),
      ),
    );
  }
}
