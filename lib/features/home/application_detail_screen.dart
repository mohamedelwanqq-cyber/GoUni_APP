import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/application_fees.dart';
import '../../core/l10n/app_locale.dart';
import '../../core/l10n/localized_field.dart';
import '../../core/theme/app_design.dart';
import '../../core/utils/application_link.dart';
import '../../core/utils/document_dedup.dart';
import '../../features/documents/student_document_upload_tile.dart';
import '../../features/payments/payments_screen.dart';
import '../../services/document_service.dart';
import '../../core/navigation/app_page_route.dart';
import '../../features/rating/rating_screen.dart';
import '../../services/review_service.dart';
import '../../shared/widgets/application_timeline.dart';
import '../../shared/widgets/go_uni_app_bar.dart';
import '../../shared/widgets/urgent_request_card.dart';
import '../../shared/widgets/design_system.dart';

/// Student view: one application with track, documents, and payments tabs.
class ApplicationDetailScreen extends StatefulWidget {
  final String applicationId;
  final Map<String, dynamic> applicationData;
  final int initialTabIndex;

  const ApplicationDetailScreen({
    super.key,
    required this.applicationId,
    required this.applicationData,
    this.initialTabIndex = 0,
  });

  @override
  State<ApplicationDetailScreen> createState() => _ApplicationDetailScreenState();
}

class _ApplicationDetailScreenState extends State<ApplicationDetailScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;
  late final VoidCallback _onAppChanged;

  @override
  void initState() {
    super.initState();
    final tab = widget.initialTabIndex.clamp(0, 2);
    _tabCtrl = TabController(length: 3, vsync: this, initialIndex: tab);
    _onAppChanged = () {
      if (mounted) setState(() {});
    };
    app.addListener(_onAppChanged);
  }

  @override
  void dispose() {
    app.removeListener(_onAppChanged);
    _tabCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final studentId = widget.applicationData['studentId']?.toString() ?? '';
    final completion = (widget.applicationData['completion'] as num?)?.toInt() ?? 0;
    final status = widget.applicationData['status']?.toString() ?? 'pending';

    return Scaffold(
      backgroundColor: kDarkBg,
      body: NestedScrollView(
        headerSliverBuilder: (_, __) => [
          SliverAppBar(
            expandedHeight: 200,
            pinned: true,
            backgroundColor: kNavy,
            foregroundColor: kTextPrimary,
            leading: GoUniAppBar.backLeading(context, color: kTextPrimary),
            automaticallyImplyLeading: false,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(gradient: AppDesign.headerGradient),
                padding: const EdgeInsets.fromLTRB(16, 56, 16, 16),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      L10n.applicationUniversity(widget.applicationData).isNotEmpty
                          ? L10n.applicationUniversity(widget.applicationData)
                          :
                          app.t('جامعة', 'University'),
                      style: GoogleFonts.cairo(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: kTextPrimary,
                      ),
                      textAlign: TextAlign.start,
                    ),
                    Text(
                      L10n.applicationMajor(widget.applicationData).isNotEmpty
                          ? L10n.applicationMajor(widget.applicationData)
                          : (widget.applicationData['major']?.toString() ?? ''),
                      style: GoogleFonts.cairo(fontSize: 14, color: kTextSecondary),
                    ),
                    if ((widget.applicationData['serviceFee'] as num?)?.toInt() != null) ...[
                      const SizedBox(height: 6),
                      Text(
                        app.t(
                          'رسوم التقديم: ${ApplicationFees.formatAmount((widget.applicationData['serviceFee'] as num).toInt())}',
                          'Application fee: ${ApplicationFees.formatAmount((widget.applicationData['serviceFee'] as num).toInt())}',
                        ),
                        style: GoogleFonts.cairo(fontSize: 12, color: kGold, fontWeight: FontWeight.w700),
                      ),
                    ],
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '$completion%',
                          style: GoogleFonts.cairo(
                            color: kGold,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        AppStatusBadge.fromStatus(status),
                      ],
                    ),
                    const SizedBox(height: 6),
                    AppAnimatedProgress(value: completion.clamp(0, 100) / 100),
                  ],
                ),
              ),
            ),
          ),
          SliverPersistentHeader(
            pinned: true,
            delegate: _TabBarDelegate(
              TabBar(
                controller: _tabCtrl,
                labelColor: kGold,
                unselectedLabelColor: kTextSecondary,
                indicatorColor: kGold,
                tabs: [
                  Tab(text: app.t('مسار التقديم', 'Track')),
                  Tab(text: app.t('الأوراق', 'Documents')),
                  Tab(text: app.t('الدفع', 'Payments')),
                ],
              ),
            ),
          ),
        ],
        body: TabBarView(
          controller: _tabCtrl,
          children: [
            SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
                stream: FirebaseFirestore.instance
                    .collection('applications')
                    .doc(widget.applicationId)
                    .snapshots(),
                builder: (context, snap) {
                  final data = snap.data?.data() ?? widget.applicationData;
                  final status = data['status']?.toString() ?? 'pending';
                  return Column(
                    children: [
                      if (status == 'accepted')
                        _AcceptedRatingBanner(
                          userName: data['studentName']?.toString() ?? '',
                        ),
                      UrgentRequestCard(
                        application: data,
                        studentName: data['studentName']?.toString() ??
                            widget.applicationData['studentName']?.toString() ??
                            '',
                      ),
                      const SizedBox(height: 12),
                      ApplicationTimeline(applicationData: data),
                    ],
                  );
                },
              ),
            ),
            _DocumentsTab(
              studentId: studentId,
              applicationId: widget.applicationId,
            ),
            _PaymentsTab(
              studentId: studentId,
              applicationId: widget.applicationId,
            ),
          ],
        ),
      ),
    );
  }
}

class _TabBarDelegate extends SliverPersistentHeaderDelegate {
  final TabBar tabBar;
  _TabBarDelegate(this.tabBar);

  @override
  double get minExtent => tabBar.preferredSize.height;
  @override
  double get maxExtent => tabBar.preferredSize.height;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(color: kDarkCard, child: tabBar);
  }

  @override
  bool shouldRebuild(covariant _TabBarDelegate oldDelegate) => false;
}

class _DocumentsTab extends StatefulWidget {
  final String studentId;
  final String applicationId;

  const _DocumentsTab({required this.studentId, required this.applicationId});

  @override
  State<_DocumentsTab> createState() => _DocumentsTabState();
}

class _DocumentsTabState extends State<_DocumentsTab> {
  bool _ensureStarted = false;

  Future<void> _ensureSlotsIfNeeded(bool filteredEmpty) async {
    if (!filteredEmpty || _ensureStarted) return;
    _ensureStarted = true;
    await DocumentService.instance
        .ensureRequiredDocumentsForApplication(widget.applicationId);
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('applications')
          .where('studentId', isEqualTo: widget.studentId)
          .snapshots(),
      builder: (context, appSnap) {
        final legacyId = ApplicationLink.legacyApplicationId(appSnap.data?.docs ?? []);
        return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: FirebaseFirestore.instance
              .collection('documents')
              .where('studentId', isEqualTo: widget.studentId)
              .snapshots(),
          builder: (context, snap) {
            if (snap.connectionState == ConnectionState.waiting) {
              return const AppLoading();
            }
            final all = snap.data?.docs ?? [];
            final filtered = uniqueDocumentsByType(
              ApplicationLink.filterDocuments(
                all,
                widget.applicationId,
                legacyId,
              ),
            );

            if (filtered.isEmpty) {
              _ensureSlotsIfNeeded(true);
              return AppEmptyState(
                icon: Icons.folder_open_outlined,
                title: app.t('جاري تجهيز الأوراق المطلوبة...', 'Preparing required documents...'),
                subtitle: app.t(
                  'ستظهر هنا: شهادة الميلاد، الصورة الشخصية، البطاقة، بطاقة ولي الأمر، شهادة الثانوية',
                  'Birth cert, photo, ID, guardian ID, high school certificate',
                ),
              );
            }

            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: filtered.length,
              itemBuilder: (_, i) {
                final doc = filtered[i];
                return StudentDocumentUploadTile(
                  key: ValueKey(doc.id),
                  documentId: doc.id,
                  data: doc.data(),
                );
              },
            );
          },
        );
      },
    );
  }
}

class _PaymentsTab extends StatelessWidget {
  final String studentId;
  final String applicationId;

  const _PaymentsTab({required this.studentId, required this.applicationId});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('applications')
          .where('studentId', isEqualTo: studentId)
          .snapshots(),
      builder: (context, appSnap) {
        final legacyId = ApplicationLink.legacyApplicationId(appSnap.data?.docs ?? []);
        return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: FirebaseFirestore.instance
              .collection('payments')
              .where('studentId', isEqualTo: studentId)
              .snapshots(),
          builder: (context, snap) {
            if (snap.connectionState == ConnectionState.waiting) {
              return const AppLoading();
            }
            final all = snap.data?.docs ?? [];
            final filtered = ApplicationLink.filterPayments(
              all,
              applicationId,
              legacyId,
            );

            if (filtered.isEmpty) {
              return AppEmptyState(
                icon: Icons.account_balance_wallet_outlined,
                title: app.t('لا توجد مدفوعات لهذا التقديم', 'No payments for this application'),
              );
            }

            final total = filtered.fold<int>(
              0,
              (s, d) => s + ((d.data()['amount'] as num?)?.toInt() ?? 0),
            );
            final paid = filtered
                .where((d) => d.data()['status'] == 'paid')
                .fold<int>(0, (s, d) => s + ((d.data()['amount'] as num?)?.toInt() ?? 0));

            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                  child: _miniPaymentSummary(total, paid, total - paid),
                ),
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: filtered.length,
                    itemBuilder: (_, i) {
                      final doc = filtered[i];
                      return StaggerItem(
                        index: i,
                        child: PaymentTile(
                          paymentId: doc.id,
                          data: doc.data(),
                        ),
                      );
                    },
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _miniPaymentSummary(int total, int paid, int remaining) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: AppDesign.headerGradient,
        borderRadius: BorderRadius.circular(AppDesign.radiusCard),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$total ${app.t('ج.م', 'EGP')}',
            style: GoogleFonts.cairo(
              color: kTextPrimary,
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          AppAnimatedProgress(value: total > 0 ? paid / total : 0),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${app.t('متبقي', 'Remaining')}: $remaining',
                style: GoogleFonts.cairo(color: kOrange, fontSize: 12),
              ),
              Text(
                '${app.t('مدفوع', 'Paid')}: $paid',
                style: GoogleFonts.cairo(color: kGreen, fontSize: 12),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AcceptedRatingBanner extends StatelessWidget {
  final String userName;

  const _AcceptedRatingBanner({required this.userName});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<bool>(
      future: ReviewService.instance.hasUserReviewed(),
      builder: (context, snap) {
        if (snap.data == true) return const SizedBox.shrink();
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: kGreen.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: kGreen.withValues(alpha: 0.4)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                app.t('🎉 مبروك القبول!', 'Congratulations on acceptance!'),
                style: GoogleFonts.cairo(fontWeight: FontWeight.w800, color: kGreen, fontSize: 16),
                textAlign: TextAlign.start,
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () => Navigator.push(
                  context,
                  appSlideRoute(RatingScreen(userData: {'name': userName})),
                ),
                child: Text(
                  app.t('قيّم خدمة GoUni', 'Rate GoUni service'),
                  style: GoogleFonts.cairo(color: kGold, fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
