import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/constants/app_colors.dart';
import '../../core/l10n/app_locale.dart';
import '../../core/navigation/app_page_route.dart';
import '../../core/theme/app_design.dart';
import '../../core/utils/application_link.dart';
import '../../shared/widgets/design_system.dart';
import '../../shared/widgets/go_uni_app_bar.dart';
import '../../shared/widgets/urgent_request_card.dart';
import 'application_detail_screen.dart';

/// مسار الملف: استعجال + قائمة التقديمات.
class ApplicationTrackScreen extends StatelessWidget {
  final Map<String, dynamic> userData;

  const ApplicationTrackScreen({super.key, required this.userData});

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    final studentName = userData['name']?.toString() ?? '';

    return Scaffold(
      backgroundColor: kDarkBg,
      appBar: GoUniAppBar(title: app.t('مسار الملف', 'Application track')),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: uid == null
            ? null
            : FirebaseFirestore.instance
                .collection('applications')
                .where('studentId', isEqualTo: uid)
                .snapshots(),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const AppLoading();
          }
          final apps = ApplicationLink.sortApplications(snap.data?.docs ?? []);
          if (apps.isEmpty) {
            return AppEmptyState(
              icon: Icons.school_outlined,
              title: app.t(
                'لا يوجد تقديمات حتى الآن',
                'No applications yet',
              ),
              subtitle: app.t(
                'قدّم من دليل الجامعات أولاً',
                'Apply from the universities guide first',
              ),
            );
          }

          final primaryApp = apps.last.data();

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              UrgentRequestCard(
                application: primaryApp,
                studentName: studentName,
                prominent: true,
              ),
              Text(
                app.t('تقديماتك', 'Your applications'),
                style: GoogleFonts.cairo(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: kTextPrimary,
                ),
                textAlign: TextAlign.start,
              ),
              const SizedBox(height: 10),
              ...apps.map((doc) {
                final data = doc.data();
                final completion = (data['completion'] as num?)?.toInt() ?? 0;
                final status = data['status']?.toString() ?? 'pending';
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: GestureDetector(
                    onTap: () => Navigator.push(
                      context,
                      appSlideRoute(
                        ApplicationDetailScreen(
                          applicationId: doc.id,
                          applicationData: data,
                        ),
                      ),
                    ),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: AppDesign.cardDecoration(
                        borderColor: kGold.withValues(alpha: 0.35),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              AppStatusBadge.fromStatus(status),
                              Expanded(
                                child: Text(
                                  ApplicationLink.applicationLabel(data),
                                  style: GoogleFonts.cairo(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                    color: kTextPrimary,
                                  ),
                                  textAlign: TextAlign.start,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          AppAnimatedProgress(value: completion.clamp(0, 100) / 100),
                          const SizedBox(height: 6),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Icon(Icons.chevron_left, color: kTextSecondary),
                              Text(
                                '$completion%',
                                style: GoogleFonts.cairo(
                                  color: kGold,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
              if (apps.length > 1)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    app.t(
                      'الاستعجال يخص أحدث تقديم — افتح التقديم للاستعجال على تقديم آخر',
                      'Urgent applies to your latest application — open another application for its track tab',
                    ),
                    style: GoogleFonts.cairo(fontSize: 11, color: kTextSecondary),
                    textAlign: TextAlign.start,
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
