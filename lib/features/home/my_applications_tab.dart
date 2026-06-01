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
import '../../shared/widgets/urgent_request_card.dart';
import '../../shared/widgets/help_button.dart';
import 'application_detail_screen.dart';

class MyApplicationsTab extends StatelessWidget {
  final Map<String, dynamic> userData;

  const MyApplicationsTab({super.key, required this.userData});

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    final studentName = userData['name']?.toString() ?? '';

    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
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
        if (!snap.hasData || snap.data!.docs.isEmpty) {
          return AppEmptyState(
            icon: Icons.school_outlined,
            title: app.t('لم تقدّم على جامعة بعد', 'You have not applied yet'),
            subtitle: app.t(
              'ابحث في دليل الجامعات عن التخصص المناسب وقدّم',
              'Search the university guide and apply',
            ),
          );
        }

        final apps = ApplicationLink.sortApplications(snap.data!.docs);
        final primaryApp = apps.isNotEmpty ? apps.last.data() : null;

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    app.t('تقديماتي', 'My applications'),
                    style: GoogleFonts.cairo(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: kTextPrimary,
                    ),
                  ),
                ),
                const HelpButton(),
              ],
            ),
            const SizedBox(height: 12),
            if (primaryApp != null) ...[
              Text(
                app.t('أحدث تقديم', 'Latest application'),
                style: GoogleFonts.cairo(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: kTextSecondary,
                ),
              ),
              const SizedBox(height: 8),
              UrgentRequestCard(
                application: primaryApp,
                studentName: studentName,
                prominent: true,
              ),
              const SizedBox(height: 20),
            ],
            Text(
              app.t('كل التقديمات', 'All applications'),
              style: GoogleFonts.cairo(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: kTextSecondary,
              ),
            ),
            const SizedBox(height: 10),
            ...apps.reversed.map((doc) {
              final data = doc.data();
              final completion =
                  (data['completion'] as num?)?.toInt() ?? 0;
              final status = data['status']?.toString() ?? 'pending';
              final statusColor = _getStatusColor(status);
              final statusMessage = _getStatusMessage(status);
              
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
                      borderColor: statusColor.withValues(alpha: 0.5),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment:
                              MainAxisAlignment.spaceBetween,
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
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          statusMessage,
                          style: GoogleFonts.cairo(
                            fontSize: 12,
                            color: statusColor,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 10),
                        AppAnimatedProgress(
                          value: completion.clamp(0, 100) / 100,
                        ),
                        const SizedBox(height: 6),
                        Row(
                          mainAxisAlignment:
                              MainAxisAlignment.spaceBetween,
                          children: [
                            const Icon(Icons.chevron_left,
                                color: kTextSecondary),
                            Text(
                              '$completion%',
                              style: GoogleFonts.cairo(
                                color: statusColor,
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
                    'كل تقديم له أوراقه ومدفوعاته الخاصة — افتح التقديم للمتابعة',
                    'Each application has its own docs & payments — open to track',
                  ),
                  style: GoogleFonts.cairo(
                      fontSize: 11, color: kTextSecondary),
                ),
              ),
          ],
        );
      },
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'accepted':
        return kGreen;
      case 'rejected':
        return kRed;
      case 'reviewing':
        return kGold;
      case 'pending':
        return kOrange;
      default:
        return kTextSecondary;
    }
  }

  String _getStatusMessage(String status) {
    switch (status) {
      case 'accepted':
        return app.t('🎉 مبروك! تم قبول تقديمك', 'Congratulations! Your application was accepted');
      case 'rejected':
        return app.t('❌ تم رفض التقديم', 'Application was rejected');
      case 'reviewing':
        return app.t('⏳ التقديم قيد المراجعة', 'Application under review');
      case 'pending':
        return app.t('📝 التقديم قيد المعالجة', 'Application being processed');
      default:
        return app.t('⏳ قيد المعالجة', 'Being processed');
    }
  }
}
