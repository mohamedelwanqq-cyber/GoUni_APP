import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/constants/app_colors.dart';
import '../../core/l10n/app_locale.dart';
import '../../services/admin_analytics_service.dart';
import '../widgets/admin_header.dart';
import '../widgets/admin_sidebar.dart';
import '../widgets/stats_card.dart';
import '../admin_settings_screen.dart';
import 'students_tab.dart';
import 'requests_tab.dart';
import 'universities_tab.dart';
import 'reports_tab.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  AdminSidebarItem _selectedItem = AdminSidebarItem.dashboard;
  Map<String, dynamic>? _stats;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    try {
      final stats = await AdminAnalyticsService.instance.getDashboardStats();
      if (mounted) {
        setState(() {
          _stats = stats;
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kDarkBg,
      body: Row(
        children: [
          // Sidebar
          AdminSidebar(
            selectedItem: _selectedItem,
            onItemSelected: (item) {
              setState(() => _selectedItem = item);
            },
            userName: 'Admin',
            userEmail: 'admin@gouni.com',
          ),
          // Main Content
          Expanded(
            child: Column(
              children: [
                // Header
                AdminHeader(
                  userName: 'Admin',
                  onLogout: () {
                    // Handle logout
                  },
                  onSettings: () {
                    setState(() => _selectedItem = AdminSidebarItem.settings);
                  },
                  onNotification: () {
                    // Handle notifications
                  },
                  notificationCount: 5,
                  searchQuery: '',
                  onSearchChanged: (value) {
                    // Handle search
                  },
                ),
                // Content
                Expanded(child: _buildContent()),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent() {
    if (_selectedItem == AdminSidebarItem.dashboard) {
      return _buildDashboard();
    } else if (_selectedItem == AdminSidebarItem.students) {
      return const StudentsTab();
    } else if (_selectedItem == AdminSidebarItem.requests) {
      return const RequestsTab();
    } else if (_selectedItem == AdminSidebarItem.payments) {
      return _buildPlaceholder(app.t('المدفوعات', 'Payments'));
    } else if (_selectedItem == AdminSidebarItem.universities) {
      return const UniversitiesTab();
    } else if (_selectedItem == AdminSidebarItem.reports) {
      return const ReportsTab();
    } else if (_selectedItem == AdminSidebarItem.settings) {
      return const AdminSettingsScreen();
    }
    return _buildDashboard();
  }

  Widget _buildDashboard() {
    if (_loading) {
      return const Center(child: CircularProgressIndicator(color: kGold));
    }

    if (_stats == null) {
      return Center(
        child: Text(
          app.t('فشل تحميل البيانات', 'Failed to load data'),
          style: GoogleFonts.cairo(color: kTextSecondary),
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Title
          Text(
            app.t('لوحة التحكم', 'Dashboard'),
            style: GoogleFonts.cairo(
              fontSize: 32,
              fontWeight: FontWeight.w800,
              color: kTextPrimary,
            ),
          ),
          const SizedBox(height: 24),
          // Stats Cards
          GridView.count(
            crossAxisCount: 4,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 16,
            crossAxisSpacing: 16,
            childAspectRatio: 1.5,
            children: [
              StatsCard(
                icon: Icons.people_outline,
                title: app.t('إجمالي الطلاب', 'Total Students'),
                value: '${_stats!['totalStudents'] ?? 0}',
                percentage: '+12%',
                color: kBlue,
                onTap: () {
                  setState(() => _selectedItem = AdminSidebarItem.students);
                },
              ),
              StatsCard(
                icon: Icons.check_circle_outline,
                title: app.t('مقبول', 'Accepted'),
                value: '${_stats!['acceptedRequests'] ?? 0}',
                percentage: '+8%',
                color: kGreen,
                onTap: () {
                  setState(() => _selectedItem = AdminSidebarItem.requests);
                },
              ),
              StatsCard(
                icon: Icons.pending_outlined,
                title: app.t('قيد المراجعة', 'Pending'),
                value: '${_stats!['pendingRequests'] ?? 0}',
                percentage: '-3%',
                color: kOrange,
                onTap: () {
                  setState(() => _selectedItem = AdminSidebarItem.requests);
                },
              ),
              StatsCard(
                icon: Icons.error_outline,
                title: app.t('ناقص المستندات', 'Missing Documents'),
                value: '${_stats!['missingDocsRequests'] ?? 0}',
                percentage: '+5%',
                color: kRed,
                onTap: () {
                  setState(() => _selectedItem = AdminSidebarItem.requests);
                },
              ),
              StatsCard(
                icon: Icons.payments_outlined,
                title: app.t('المدفوعات', 'Payments'),
                value: '${_stats!['totalPayments'] ?? 0}',
                percentage: '+15%',
                color: kPurple,
                onTap: () {
                  setState(() => _selectedItem = AdminSidebarItem.payments);
                },
              ),
              StatsCard(
                icon: Icons.school_outlined,
                title: app.t('الجامعات', 'Universities'),
                value: '${_stats!['totalUniversities'] ?? 0}',
                percentage: '+2%',
                color: kGold,
                onTap: () {
                  setState(() => _selectedItem = AdminSidebarItem.universities);
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPlaceholder(String title) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.construction, color: kTextSecondary, size: 64),
          const SizedBox(height: 16),
          Text(
            app.t('قيد التطوير', 'Under Development'),
            style: GoogleFonts.cairo(
              fontSize: 24,
              fontWeight: FontWeight.w700,
              color: kTextPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            title,
            style: GoogleFonts.cairo(fontSize: 16, color: kTextSecondary),
          ),
        ],
      ),
    );
  }
}
