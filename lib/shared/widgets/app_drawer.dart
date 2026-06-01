import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/constants/app_colors.dart';
import '../../services/admin_request_service.dart';
import '../../core/l10n/app_locale.dart';
import '../../core/router/app_routes.dart';
import '../../core/theme/app_design.dart';
import '../../shared/widgets/gouni_logo.dart';
import '../../shared/widgets/student_avatar.dart';

/// Side drawer — student (7 items) or admin (3 items).
class AppDrawer extends StatelessWidget {
  final bool isAdmin;
  final int selectedIndex;
  final ValueChanged<int> onSelect;
  final VoidCallback onOpenSettings;
  final String? userName;
  final String? userEmail;
  final Map<String, dynamic>? userData;
  final List<({IconData icon, String label})>? adminItems;

  const AppDrawer({
    super.key,
    required this.isAdmin,
    required this.selectedIndex,
    required this.onSelect,
    required this.onOpenSettings,
    this.userName,
    this.userEmail,
    this.userData,
    this.adminItems,
  });

  List<({IconData icon, String label})> get _items {
    if (isAdmin) {
      return adminItems ??
          [
            (icon: Icons.people_rounded, label: app.t('الطلاب', 'Students')),
            (icon: Icons.school_rounded, label: app.t('الجامعات', 'Universities')),
            (icon: Icons.chat_rounded, label: app.t('الشات', 'Chat')),
          ];
    }
    // Simplified drawer with 7 essential options
    return [
      (icon: Icons.home_rounded, label: app.t('الرئيسية', 'Home')),
      (icon: Icons.school_rounded, label: app.t('دليل الجامعات', 'Universities')),
      (icon: Icons.assignment_rounded, label: app.t('تقديماتي', 'My Applications')),
      (icon: Icons.folder_rounded, label: app.t('الأوراق', 'Documents')),
      (icon: Icons.account_balance_wallet_rounded, label: app.t('المدفوعات', 'Payments')),
      (icon: Icons.chat_bubble_rounded, label: app.t('الشات', 'Chat')),
      (icon: Icons.grid_view_rounded, label: app.t('المزيد', 'More')),
    ];
  }

  Widget _divider() => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
    child: Divider(color: kHighlight.withValues(alpha: 0.12), height: 1),
  );

  Widget _item(BuildContext ctx, int i, List<({IconData icon, String label})> items, int sel, bool admin, {bool isSettings = false}) {
    final selected = !isSettings && sel == i;
    if (admin && i == 0) {
      return StreamBuilder<int>(
        stream: AdminRequestService.instance.watchNewCount(),
        builder: (context, snap) {
          final n = snap.data ?? 0;
          return _DrawerNavItem(
            icon: items[i].icon,
            label: items[i].label,
            selected: selected,
            badgeCount: n > 0 ? n : null,
            onTap: () { Navigator.pop(ctx); onSelect(i); },
          );
        },
      );
    }
    return _DrawerNavItem(
      icon: items[i].icon,
      label: items[i].label,
      selected: selected,
      onTap: () {
        Navigator.pop(ctx);
        if (isSettings) { onOpenSettings(); } else { onSelect(i); }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final items = _items;
    final email = userEmail ?? FirebaseAuth.instance.currentUser?.email ?? '';

    return Drawer(
      width: 300,
      backgroundColor: kDeepBlack,
      elevation: 16,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
              decoration: BoxDecoration(
                color: kElevated,
                border: Border(
                  bottom: BorderSide(color: kHighlight.withValues(alpha: 0.1)),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: StudentAvatar(
                      userData: userData ?? {'name': userName, 'email': email},
                      size: 64,
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (userName != null && userName!.isNotEmpty)
                    Text(
                      userName!,
                      style: GoogleFonts.cairo(
                        color: kTextPrimary,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                      textAlign: TextAlign.start,
                    ),
                  if (email.isNotEmpty)
                    Text(
                      email,
                      style: GoogleFonts.cairo(fontSize: 12, color: kTextSecondary),
                      textAlign: TextAlign.start,
                    ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                children: [
                  if (!isAdmin) ...[
                    _item(context, 0, items, selectedIndex, isAdmin),
                    _item(context, 1, items, selectedIndex, isAdmin),
                    _item(context, 2, items, selectedIndex, isAdmin),
                    _item(context, 3, items, selectedIndex, isAdmin),
                    _item(context, 4, items, selectedIndex, isAdmin),
                    _item(context, 5, items, selectedIndex, isAdmin),
                    _divider(),
                    _item(context, 6, items, selectedIndex, isAdmin, isSettings: true),
                  ] else
                    ...List.generate(items.length, (i) => _item(context, i, items, selectedIndex, isAdmin)),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () async {
                    Navigator.pop(context);
                    await FirebaseAuth.instance.signOut();
                    if (context.mounted) context.go(AppRoutes.login);
                  },
                  borderRadius: BorderRadius.circular(AppDesign.radiusButton),
                  child: Ink(
                    decoration: BoxDecoration(
                      color: kRed.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(AppDesign.radiusButton),
                      border: Border.all(color: kRed.withValues(alpha: 0.45)),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.logout_rounded, color: kRed, size: 20),
                          const SizedBox(width: 8),
                          Text(
                            app.t('تسجيل الخروج', 'Sign out'),
                            style: GoogleFonts.cairo(
                              color: kRed,
                              fontWeight: FontWeight.w800,
                              fontSize: 15,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DrawerNavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final int? badgeCount;

  const _DrawerNavItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
    this.badgeCount,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppDesign.radiusButton),
          child: AnimatedContainer(
            duration: AppDesign.duration,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: selected ? kHighlight : Colors.transparent,
              borderRadius: BorderRadius.circular(AppDesign.radiusButton),
              boxShadow: selected ? AppDesign.depthShadow(lift: 6) : null,
            ),
            child: Row(
              children: [
                if (badgeCount != null) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: kRed,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '$badgeCount',
                      style: GoogleFonts.cairo(
                        fontSize: 10,
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
                Icon(icon, color: selected ? kVoidBlack : kTextSecondary, size: 22),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    label,
                    textAlign: TextAlign.start,
                    style: GoogleFonts.cairo(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: selected ? kVoidBlack : kTextPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class GouniMenuIcon extends StatelessWidget {
  final Color color;
  final double size;

  const GouniMenuIcon({super.key, this.color = kTextPrimary, this.size = 26});

  @override
  Widget build(BuildContext context) {
    return Icon(Icons.menu_rounded, color: color, size: size);
  }
}

class DrawerMenuButton extends StatelessWidget {
  final Color? iconColor;

  const DrawerMenuButton({super.key, this.iconColor});

  @override
  Widget build(BuildContext context) {
    return Builder(
      builder: (ctx) => IconButton(
        icon: GouniMenuIcon(color: iconColor ?? kTextPrimary),
        onPressed: () => Scaffold.of(ctx).openDrawer(),
        tooltip: app.t('القائمة', 'Menu'),
      ),
    );
  }
}
