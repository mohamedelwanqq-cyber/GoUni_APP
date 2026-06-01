import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/constants/app_colors.dart';
import '../../core/l10n/app_locale.dart';

class AdminHeader extends StatelessWidget {
  final String userName;
  final VoidCallback? onLogout;
  final VoidCallback? onSettings;
  final VoidCallback? onNotification;
  final int notificationCount;
  final String? searchQuery;
  final ValueChanged<String>? onSearchChanged;

  const AdminHeader({
    super.key,
    required this.userName,
    this.onLogout,
    this.onSettings,
    this.onNotification,
    this.notificationCount = 0,
    this.searchQuery,
    this.onSearchChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      decoration: BoxDecoration(
        color: kSurface3D,
        border: Border(
          bottom: BorderSide(color: kBorder, width: 1),
        ),
      ),
      child: Row(
        children: [
          // Logo
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: kGold.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.school, color: kGold, size: 24),
          ),
          const SizedBox(width: 16),
          // App Name
          Text(
            'GoUni',
            style: GoogleFonts.cairo(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: kGold,
            ),
          ),
          const SizedBox(width: 32),
          // Welcome Message
          Expanded(
            child: Text(
              app.t('مرحباً،', 'Hi,') + ' $userName',
              style: GoogleFonts.cairo(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: kTextPrimary,
              ),
            ),
          ),
          const SizedBox(width: 16),
          // Search Bar
          if (onSearchChanged != null)
            Container(
              width: 300,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: kElevated,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: kBorder),
              ),
              child: Row(
                children: [
                  const Icon(Icons.search, color: kTextSecondary, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      onChanged: onSearchChanged,
                      decoration: InputDecoration(
                        hintText: app.t('بحث...', 'Search...'),
                        hintStyle: GoogleFonts.cairo(
                          fontSize: 14,
                          color: kTextSecondary,
                        ),
                        border: InputBorder.none,
                      ),
                      style: GoogleFonts.cairo(
                        fontSize: 14,
                        color: kTextPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(width: 16),
          // Notification Bell
          Stack(
            children: [
              IconButton(
                onPressed: onNotification,
                icon: const Icon(Icons.notifications_outlined, color: kTextPrimary, size: 24),
              ),
              if (notificationCount > 0)
                Positioned(
                  right: 8,
                  top: 8,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: kRed,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
                    child: Text(
                      notificationCount > 99 ? '99+' : '$notificationCount',
                      style: GoogleFonts.cairo(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(width: 8),
          // Settings
          IconButton(
            onPressed: onSettings,
            icon: const Icon(Icons.settings_outlined, color: kTextPrimary, size: 24),
          ),
          const SizedBox(width: 8),
          // Logout
          IconButton(
            onPressed: onLogout,
            icon: const Icon(Icons.logout, color: kRed, size: 24),
          ),
        ],
      ),
    );
  }
}
