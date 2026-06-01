import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/constants/app_colors.dart';
import '../../core/l10n/app_locale.dart';
import '../../core/navigation/app_page_route.dart';
import '../../shared/widgets/cyber_ui.dart';
import '../marketing/blog_screen.dart';
import '../marketing/inquiry_form_screen.dart';
import '../marketing/services_screen.dart';
import '../office/eligibility_screen.dart';
import '../office/office_hub_screen.dart';
import '../packages/packages_screen.dart';
import 'settings_screen.dart';

class MoreScreen extends StatelessWidget {
  final Map<String, dynamic> userData;

  const MoreScreen({super.key, required this.userData});

  @override
  Widget build(BuildContext context) {
    final items = [
      _MoreItem(
        icon: Icons.workspace_premium_outlined,
        label: app.t('الباقات', 'Packages'),
        desc: app.t('اختر باقة الدعم المناسبة', 'Choose your support plan'),
        color: kGold,
        onTap: () => openPackagesScreen(
          context,
          studentName: userData['name']?.toString(),
          onOpenChat: () => Navigator.pop(context),
          onBrowseUniversities: () => Navigator.pop(context),
        ),
      ),
      _MoreItem(
        icon: Icons.grid_view_rounded,
        label: app.t('خدماتنا', 'Our Services'),
        desc: app.t('كل ما نقدمه للطالب', 'Everything we offer'),
        color: kHighlight,
        onTap: () => Navigator.push(
          context,
          appSlideRoute(const ServicesScreen()),
        ),
      ),
      _MoreItem(
        icon: Icons.edit_note_rounded,
        label: app.t('استفسار', 'Inquiry'),
        desc: app.t('استفسار مجاني عن الجامعات', 'Free university inquiry'),
        color: kAccentSilver,
        onTap: () => Navigator.push(
          context,
          appSlideRoute(
            InquiryFormScreen(userData: userData),
          ),
        ),
      ),
      _MoreItem(
        icon: Icons.menu_book_outlined,
        label: app.t('المدونة', 'Blog'),
        desc: app.t('أدلة ومقالات تعليمية', 'Educational guides & articles'),
        color: kNeonPurple,
        onTap: () => Navigator.push(
          context,
          appSlideRoute(const BlogScreen()),
        ),
      ),
      _MoreItem(
        icon: Icons.campaign_rounded,
        label: app.t('مركز المكتب', 'Office Center'),
        desc: app.t('الإعلانات والفعاليات', 'Announcements & events'),
        color: kOrange,
        onTap: () => Navigator.push(
          context,
          appSlideRoute(const OfficeHubScreen()),
        ),
      ),
      _MoreItem(
        icon: Icons.calculate_rounded,
        label: app.t('حاسبة الأهلية', 'Eligibility'),
        desc: app.t('اعرف الجامعات اللي تقبل مجموعك', 'Check your matching unis'),
        color: kGreen,
        onTap: () => Navigator.push(
          context,
          appSlideRoute(EligibilityScreen(userData: userData)),
        ),
      ),
      _MoreItem(
        icon: Icons.settings_rounded,
        label: app.t('الإعدادات', 'Settings'),
        desc: app.t('اللغة، المظهر، كلمة المرور', 'Language, theme, password'),
        color: kTextSecondary,
        onTap: () => Navigator.push(
          context,
          appSlideRoute(const SettingsScreen()),
        ),
      ),
    ];

    return Scaffold(
      backgroundColor: kDarkBg,
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: CyberSectionTitle(
                title: app.t('المزيد', 'More'),
                subtitle: app.t('كل خدمات GoUni في مكان واحد', 'All GoUni services in one place'),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 1.1,
              ),
              delegate: SliverChildBuilderDelegate(
                (context, index) => items[index],
                childCount: items.length,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MoreItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String desc;
  final Color color;
  final VoidCallback onTap;

  const _MoreItem({
    required this.icon,
    required this.label,
    required this.desc,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(height: 10),
            Text(
              label,
              style: GoogleFonts.cairo(
                fontSize: 14,
                fontWeight: FontWeight.w800,
                color: kTextPrimary,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 2),
            Text(
              desc,
              style: GoogleFonts.cairo(
                fontSize: 10,
                color: kTextSecondary,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
