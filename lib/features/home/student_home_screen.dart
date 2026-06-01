import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/constants/app_colors.dart';
import '../../core/utils/image_pick_util.dart';
import '../../core/l10n/app_locale.dart';
import '../../core/l10n/localized_field.dart';
import '../../services/content_service.dart';
import '../../core/navigation/app_page_route.dart';
import '../../shared/widgets/cyber_ui.dart';
import '../../shared/widgets/design_system.dart';
import '../../shared/widgets/student_avatar.dart';
import '../../shared/widgets/scene_3d.dart';
import '../../services/student_profile_service.dart';
import '../office/office_hub_screen.dart';
import '../marketing/services_screen.dart';
import '../../core/constants/gouni_packages.dart';
import 'application_detail_screen.dart';

/// Student dashboard — futuristic 3D cyber home.
class StudentHomeScreen extends StatefulWidget {
  final Map<String, dynamic> userData;
  final VoidCallback? onOpenDrawer;
  final VoidCallback? onBrowseUniversities;
  final VoidCallback? onOpenPackages;
  final VoidCallback? onOpenServices;
  final VoidCallback? onOpenInquiry;
  final VoidCallback? onOpenBlog;
  final VoidCallback? onOpenUniversityTypes;
  final VoidCallback? onOpenSettings;
  final void Function(String query)? onSearchUniversities;

  const StudentHomeScreen({
    super.key,
    required this.userData,
    this.onOpenDrawer,
    this.onBrowseUniversities,
    this.onOpenPackages,
    this.onOpenServices,
    this.onOpenInquiry,
    this.onOpenBlog,
    this.onOpenUniversityTypes,
    this.onOpenSettings,
    this.onSearchUniversities,
  });

  @override
  State<StudentHomeScreen> createState() => _StudentHomeScreenState();
}

class _StudentHomeScreenState extends State<StudentHomeScreen> {
  bool _photoLoading = false;

  Future<void> _changeProfilePhoto() async {
    setState(() => _photoLoading = true);
    try {
      final picked = await ImagePickUtil.pickImage(context);
      if (picked == null) return;
      await StudentProfileService.instance.uploadProfilePhoto(
        bytes: picked.bytes,
        contentType: picked.contentType,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              app.t('تم تحديث صورة البروفيل', 'Profile photo updated'),
              style: GoogleFonts.cairo(),
            ),
            backgroundColor: kGreen,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              app.t('فشل رفع الصورة: $e', 'Upload failed: $e'),
              style: GoogleFonts.cairo(),
            ),
            backgroundColor: kRed,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _photoLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    final name = widget.userData['name']?.toString() ?? '';

    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: StudentProfileService.instance.watchCurrentUser(),
      builder: (context, userSnap) {
        final liveUser = {
          ...widget.userData,
          ...?userSnap.data?.data(),
        };
        final displayName = liveUser['name']?.toString() ?? name;

        return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: uid == null
          ? null
          : FirebaseFirestore.instance
              .collection('applications')
              .where('studentId', isEqualTo: uid)
              .snapshots(),
      builder: (context, snap) {
        if (snap.hasError) {
          return AppEmptyState(
            icon: Icons.error_outline,
            title: app.t('تعذّر تحميل البيانات', 'Failed to load data'),
          );
        }

        final apps = snap.data?.docs ?? [];
        final avgCompletion = apps.isEmpty
            ? 0
            : (apps
                        .map((d) => (d.data()['completion'] as num?)?.toInt() ?? 0)
                        .fold<int>(0, (a, b) => a + b) /
                    apps.length)
                .round();

        return CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _header(liveUser, displayName, apps.length, avgCompletion, apps),
                  const GoUniStatsStrip(),
                ],
              ),
            ),
            SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (widget.onSearchUniversities != null)
                    _HomeSearchBar(onSearch: widget.onSearchUniversities!),
                  if (widget.onOpenUniversityTypes != null)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
                      child: OutlinedButton.icon(
                        onPressed: widget.onOpenUniversityTypes,
                        icon: const Icon(Icons.hub_outlined, color: kGold),
                        label: Text(
                          app.t('استكشف مسارات الجامعات (خاصة · أهلية · دولية)', 'Explore university paths'),
                          style: GoogleFonts.cairo(color: kGold, fontWeight: FontWeight.w700, fontSize: 12),
                        ),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
                          side: BorderSide(color: kGold.withValues(alpha: 0.45)),
                        ),
                      ),
                    ),
                  _QuickExploreRow(
                    onPackages: widget.onOpenPackages,
                    onServices: widget.onOpenServices,
                    onInquiry: widget.onOpenInquiry,
                    onBlog: widget.onOpenBlog,
                    onSettings: widget.onOpenSettings,
                  ),
                ],
              ),
            ),
            SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const _LatestAnnouncementBanner(),
                  _PackagesPromoBanner(onTap: widget.onOpenPackages),
                ],
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    CyberSectionTitle(
                      title: app.t('تقديماتي', 'My applications'),
                      subtitle: app.t(
                        'اختر تقديماً لمتابعة الأوراق والمدفوعات',
                        'Open an application to track docs & payments',
                      ),
                    ),
                    const SizedBox(height: 16),
                    if (apps.isEmpty)
                      GlassCard(
                        child: AppEmptyState(
                          icon: Icons.school_outlined,
                          title: app.t(
                            'لم تقدّم على جامعة بعد',
                            'You have not applied yet',
                          ),
                          subtitle: app.t(
                            'اختر الجامعة والتخصص من دليل الجامعات',
                            'Pick university and major from the guide',
                          ),
                          actionLabel: app.t('استكشف الجامعات', 'Browse universities'),
                          onAction: widget.onBrowseUniversities,
                        ),
                      )
                    else
                      SizedBox(
                        height: 210,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: apps.length,
                          separatorBuilder: (_, __) => const SizedBox(width: 14),
                          itemBuilder: (_, i) {
                            final doc = apps[i];
                            final data = doc.data();
                            return StaggerItem(
                              index: i,
                              child: _ApplicationCard(
                                applicationId: doc.id,
                                data: data,
                                onTap: () => Navigator.push(
                                  context,
                                  appSlideRoute(
                                    ApplicationDetailScreen(
                                      applicationId: doc.id,
                                      applicationData: data,
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
      },
    );
  }

  Widget _header(
    Map<String, dynamic> userData,
    String name,
    int appCount,
    int avgCompletion,
    List<QueryDocumentSnapshot<Map<String, dynamic>>> apps,
  ) {
    final accepted = apps.where((d) => d.data()['status'] == 'accepted').length;

    return Padding(
      padding: EdgeInsets.fromLTRB(16, MediaQuery.paddingOf(context).top + 8, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              if (widget.onOpenDrawer != null)
                IconButton(
                  icon: const Icon(Icons.menu_rounded, color: kTextPrimary),
                  onPressed: widget.onOpenDrawer,
                )
              else
                const SizedBox(width: 48),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Stack(
                      alignment: Alignment.center,
                      children: [
                        StudentAvatar(
                          userData: userData,
                          size: 72,
                          onTap: _photoLoading ? null : _changeProfilePhoto,
                        ),
                        if (_photoLoading)
                          const SizedBox(
                            width: 72,
                            height: 72,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: kHighlight,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      '${app.t('أهلاً،', 'Hello,')} $name',
                      style: GoogleFonts.cairo(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: kTextPrimary,
                        height: 1.25,
                      ),
                      textAlign: TextAlign.start,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      app.t('تابع تقديماتك وأوراقك', 'Track your applications & documents'),
                      style: GoogleFonts.cairo(fontSize: 13, color: kTextSecondary),
                      textAlign: TextAlign.start,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: CyberStatChip(
                  icon: Icons.layers_rounded,
                  value: '$appCount',
                  label: app.t('تقديمات', 'Apps'),
                  glow: kHighlight,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: CyberStatChip(
                  icon: Icons.auto_graph_rounded,
                  value: '$avgCompletion%',
                  label: app.t('اكتمال', 'Progress'),
                  glow: kAccentSilver,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: CyberStatChip(
                  icon: Icons.verified_rounded,
                  value: '$accepted',
                  label: app.t('مقبول', 'Accepted'),
                  glow: kGreen,
                ),
              ),
            ],
          ),
          if (appCount > 0) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [kGold.withValues(alpha: 0.15), kNavy.withValues(alpha: 0.15)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: kGold.withValues(alpha: 0.3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        app.t('حالة تقديماتك', 'Your application status'),
                        style: GoogleFonts.cairo(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: kTextPrimary,
                        ),
                      ),
                      Text(
                        '$avgCompletion%',
                        style: GoogleFonts.cairo(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: kGold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: avgCompletion / 100,
                      backgroundColor: kElevated,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        avgCompletion >= 80 ? kGreen : avgCompletion >= 50 ? kGold : kOrange,
                      ),
                      minHeight: 8,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _getNextStep(avgCompletion, appCount, accepted),
                    style: GoogleFonts.cairo(
                      fontSize: 12,
                      color: kTextSecondary,
                    ),
                    textAlign: TextAlign.start,
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  String _getNextStep(int completion, int appCount, int accepted) {
    if (accepted > 0) {
      return app.t('🎉 مبروك! تم قبول تقديمك', 'Congratulations! Your application was accepted');
    }
    if (completion < 20) {
      return app.t('📄 الخطوة التالية: ارفع المستندات المطلوبة', 'Next step: Upload required documents');
    } else if (completion < 50) {
      return app.t('💳 الخطوة التالية: ادفع رسوم الخدمة', 'Next step: Pay service fee');
    } else if (completion < 80) {
      return app.t('⏳ الخطوة التالية: انتظر مراجعة المكتب', 'Next step: Wait for office review');
    } else {
      return app.t('✅ تقديمك قيد المراجعة النهائية', 'Your application is under final review');
    }
  }
}

class _ApplicationCard extends StatelessWidget {
  final String applicationId;
  final Map<String, dynamic> data;
  final VoidCallback onTap;

  const _ApplicationCard({
    required this.applicationId,
    required this.data,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final completion = (data['completion'] as num?)?.toInt() ?? 0;
    final status = data['status']?.toString() ?? 'pending';
    const cardWidth = 290.0;

    return SizedBox(
      width: cardWidth,
      child: Card3D(
        onTap: onTap,
        child: SizedBox(
          height: 170,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  AppStatusBadge.fromStatus(status),
                  Expanded(
                    child: Text(
                      L10n.applicationUniversity(data).isNotEmpty
                          ? L10n.applicationUniversity(data)
                          : app.t('جامعة', 'University'),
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
              const SizedBox(height: 6),
              Text(
                L10n.applicationMajor(data).isNotEmpty
                    ? L10n.applicationMajor(data)
                    : (data['major']?.toString() ?? ''),
                style: GoogleFonts.cairo(fontSize: 13, color: kTextSecondary),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const Spacer(),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '$completion%',
                    style: GoogleFonts.cairo(
                      color: kHighlight,
                      fontWeight: FontWeight.w800,
                      fontSize: 18,
                    ),
                  ),
                  Text(
                    app.t('اكتمال الملف', 'Completion'),
                    style: GoogleFonts.cairo(fontSize: 11, color: kTextSecondary),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              AppAnimatedProgress(value: completion.clamp(0, 100) / 100),
            ],
          ),
        ),
      ),
    );
  }
}

class _LatestAnnouncementBanner extends StatelessWidget {
  const _LatestAnnouncementBanner();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: ContentService.instance.watchAnnouncements(),
      builder: (context, snap) {
        final active = (snap.data?.docs ?? [])
            .where((d) => ContentService.isAnnouncementActive(d.data()))
            .toList();
        final doc = active.isNotEmpty ? active.first : null;
        if (doc == null) return const SizedBox.shrink();
        final d = doc.data();
        final title = ContentService.instance.announcementTitle(d);
        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: GestureDetector(
            onTap: () => Navigator.push(
              context,
              appSlideRoute(const OfficeHubScreen()),
            ),
            child: GlassCard(
              child: Row(
                children: [
                  const Icon(Icons.campaign_rounded, color: kGold),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      title?.toString() ?? '',
                      style: GoogleFonts.cairo(
                        fontWeight: FontWeight.w700,
                        color: kTextPrimary,
                        fontSize: 13,
                      ),
                      textAlign: TextAlign.start,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _QuickExploreRow extends StatelessWidget {
  final VoidCallback? onPackages;
  final VoidCallback? onServices;
  final VoidCallback? onInquiry;
  final VoidCallback? onBlog;
  final VoidCallback? onSettings;

  const _QuickExploreRow({
    this.onPackages,
    this.onServices,
    this.onInquiry,
    this.onBlog,
    this.onSettings,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      child: Row(
        children: [
          _chip(Icons.workspace_premium_outlined, app.t('باقات', 'Packages'), onPackages),
          _chip(Icons.grid_view_rounded, app.t('خدمات', 'Services'), onServices),
          _chip(Icons.edit_note_rounded, app.t('استفسار', 'Inquiry'), onInquiry),
          _chip(Icons.menu_book_outlined, app.t('مدونة', 'Blog'), onBlog),
          _chip(Icons.settings_outlined, app.t('إعدادات', 'Settings'), onSettings),
        ],
      ),
    );
  }

  Widget _chip(IconData icon, String label, VoidCallback? onTap) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Material(
          color: kDarkCard,
          borderRadius: BorderRadius.circular(12),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(12),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: kDarkBorder),
              ),
              child: Column(
                children: [
                  Icon(icon, color: kGold, size: 20),
                  const SizedBox(height: 4),
                  Text(
                    label,
                    style: GoogleFonts.cairo(fontSize: 10, color: kTextSecondary, fontWeight: FontWeight.w700),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PackagesPromoBanner extends StatelessWidget {
  final VoidCallback? onTap;

  const _PackagesPromoBanner({this.onTap});

  @override
  Widget build(BuildContext context) {
    if (onTap == null) return const SizedBox.shrink();
    final featured = GoUniPackages.all.firstWhere((p) => p.featured);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                kGold.withValues(alpha: 0.22),
                kNavy.withValues(alpha: 0.9),
              ],
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
            ),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: kGold.withValues(alpha: 0.45)),
          ),
          child: Row(
            children: [
              const Text('👑', style: TextStyle(fontSize: 32)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      app.t('باقات GoUni', 'GoUni packages'),
                      style: GoogleFonts.cairo(
                        fontWeight: FontWeight.w900,
                        color: kGold,
                        fontSize: 16,
                      ),
                    ),
                    Text(
                      app.t(
                        '${featured.name} — ${featured.priceLabel}',
                        '${featured.name} — ${featured.priceLabel}',
                      ),
                      style: GoogleFonts.cairo(
                        fontSize: 12,
                        color: kTextPrimary,
                        height: 1.35,
                      ),
                      textAlign: TextAlign.start,
                    ),
                    Text(
                      app.t('اضغط لعرض كل الباقات', 'Tap to view all plans'),
                      style: GoogleFonts.cairo(fontSize: 11, color: kTextSecondary),
                    ),
                  ],
                ),
              ),
              Icon(
                Directionality.of(context) == TextDirection.rtl
                    ? Icons.chevron_left
                    : Icons.chevron_right,
                color: kGold,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HomeSearchBar extends StatefulWidget {
  final void Function(String query) onSearch;

  const _HomeSearchBar({required this.onSearch});

  @override
  State<_HomeSearchBar> createState() => _HomeSearchBarState();
}

class _HomeSearchBarState extends State<_HomeSearchBar> {
  final _ctrl = TextEditingController();

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _submit() => widget.onSearch(_ctrl.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      child: Material(
        color: Colors.transparent,
        child: TextField(
          controller: _ctrl,
          textInputAction: TextInputAction.search,
          onSubmitted: (_) => _submit(),
          style: GoogleFonts.cairo(color: kTextPrimary),
          decoration: InputDecoration(
            hintText: app.t('ابحث عن جامعة أو مدينة...', 'Search university or city...'),
            hintStyle: GoogleFonts.cairo(color: kTextSecondary, fontSize: 13),
            prefixIcon: const Icon(Icons.search_rounded, color: kGold),
            suffixIcon: IconButton(
              icon: const Icon(Icons.arrow_forward_rounded, color: kGold),
              onPressed: _submit,
            ),
            filled: true,
            fillColor: kDarkCard,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: kDarkBorder),
            ),
          ),
        ),
      ),
    );
  }
}
