import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/constants/app_colors.dart';
import '../../core/l10n/app_locale.dart';

enum AdminSidebarItem {
  dashboard,
  students,
  requests,
  payments,
  universities,
  reports,
  settings,
}

class AdminSidebar extends StatefulWidget {
  final AdminSidebarItem selectedItem;
  final Function(AdminSidebarItem) onItemSelected;
  final VoidCallback? onLogout;
  final String? userName;
  final String? userEmail;

  const AdminSidebar({
    super.key,
    required this.selectedItem,
    required this.onItemSelected,
    this.onLogout,
    this.userName,
    this.userEmail,
  });

  @override
  State<AdminSidebar> createState() => _AdminSidebarState();
}

class _AdminSidebarState extends State<AdminSidebar> {
  bool _isCollapsed = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: _isCollapsed ? 80 : 280,
      decoration: BoxDecoration(
        color: kSurface3D,
        border: Border(
          right: BorderSide(color: kBorder, width: 1),
        ),
      ),
      child: Column(
        children: [
          // Collapse Button
          Padding(
            padding: const EdgeInsets.all(16),
            child: Align(
              alignment: Alignment.centerRight,
              child: IconButton(
                onPressed: () {
                  setState(() {
                    _isCollapsed = !_isCollapsed;
                  });
                },
                icon: Icon(
                  _isCollapsed ? Icons.chevron_right : Icons.chevron_left,
                  color: kTextSecondary,
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          // Navigation Items
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              children: [
                _buildNavItem(
                  item: AdminSidebarItem.dashboard,
                  icon: Icons.dashboard_outlined,
                  label: app.t('لوحة التحكم', 'Dashboard'),
                ),
                _buildNavItem(
                  item: AdminSidebarItem.students,
                  icon: Icons.people_outline,
                  label: app.t('الطلاب', 'Students'),
                ),
                _buildNavItem(
                  item: AdminSidebarItem.requests,
                  icon: Icons.description_outlined,
                  label: app.t('الطلبات', 'Requests'),
                ),
                _buildNavItem(
                  item: AdminSidebarItem.payments,
                  icon: Icons.payments_outlined,
                  label: app.t('المدفوعات', 'Payments'),
                ),
                _buildNavItem(
                  item: AdminSidebarItem.universities,
                  icon: Icons.school_outlined,
                  label: app.t('الجامعات', 'Universities'),
                ),
                _buildNavItem(
                  item: AdminSidebarItem.reports,
                  icon: Icons.bar_chart_outlined,
                  label: app.t('التقارير', 'Reports'),
                ),
                _buildNavItem(
                  item: AdminSidebarItem.settings,
                  icon: Icons.settings_outlined,
                  label: app.t('الإعدادات', 'Settings'),
                ),
              ],
            ),
          ),
          // User Info & Logout
          if (!_isCollapsed) ...[
            const Divider(color: kBorder),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (widget.userName != null)
                    Text(
                      widget.userName!,
                      style: GoogleFonts.cairo(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: kTextPrimary,
                      ),
                    ),
                  if (widget.userEmail != null)
                    Text(
                      widget.userEmail!,
                      style: GoogleFonts.cairo(
                        fontSize: 12,
                        color: kTextSecondary,
                      ),
                    ),
                  const SizedBox(height: 12),
                  if (widget.onLogout != null)
                    InkWell(
                      onTap: widget.onLogout,
                      child: Row(
                        children: [
                          const Icon(Icons.logout, color: kRed, size: 20),
                          const SizedBox(width: 8),
                          Text(
                            app.t('تسجيل الخروج', 'Logout'),
                            style: GoogleFonts.cairo(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: kRed,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ] else ...[
            const Divider(color: kBorder),
            Padding(
              padding: const EdgeInsets.all(16),
              child: IconButton(
                onPressed: widget.onLogout,
                icon: const Icon(Icons.logout, color: kRed, size: 24),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildNavItem({
    required AdminSidebarItem item,
    required IconData icon,
    required String label,
  }) {
    final isSelected = widget.selectedItem == item;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: InkWell(
        onTap: () => widget.onItemSelected(item),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: _isCollapsed ? 12 : 16,
            vertical: 12,
          ),
          decoration: BoxDecoration(
            color: isSelected ? kGold.withValues(alpha: 0.15) : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Icon(
                icon,
                color: isSelected ? kGold : kTextSecondary,
                size: 24,
              ),
              if (!_isCollapsed) ...[
                const SizedBox(width: 12),
                Text(
                  label,
                  style: GoogleFonts.cairo(
                    fontSize: 14,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                    color: isSelected ? kGold : kTextPrimary,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
