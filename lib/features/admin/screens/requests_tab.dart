import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/constants/app_colors.dart';
import '../../core/l10n/app_locale.dart';
import '../../services/admin_service.dart';
import '../widgets/request_card.dart';

class RequestsTab extends StatefulWidget {
  const RequestsTab({super.key});

  @override
  State<RequestsTab> createState() => _RequestsTabState();
}

class _RequestsTabState extends State<RequestsTab> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Tab Bar
        Container(
          decoration: BoxDecoration(
            color: kSurface3D,
            border: Border(
              bottom: BorderSide(color: kBorder, width: 1),
            ),
          ),
          child: TabBar(
            controller: _tabController,
            indicatorColor: kGold,
            labelColor: kGold,
            unselectedLabelColor: kTextSecondary,
            labelStyle: GoogleFonts.cairo(fontWeight: FontWeight.w700, fontSize: 14),
            tabs: [
              Tab(text: app.t('غير معين', 'Unassigned')),
              Tab(text: app.t('طلباتي', 'My Requests')),
              Tab(text: app.t('تمت المعاينة', 'Reviewed')),
            ],
          ),
        ),
        // Tab Content
        Expanded(
          child: TabBarView(
            controller: _tabController,
            children: [
              _UnassignedRequestsList(),
              _MyRequestsList(),
              _ReviewedRequestsList(),
            ],
          ),
        ),
      ],
    );
  }
}

class _UnassignedRequestsList extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: AdminService.instance.getUnassignedRequests(),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: kGold));
        }
        if (snap.hasError) {
          return Center(
            child: Text(
              app.t('فشل تحميل الطلبات', 'Failed to load requests'),
              style: GoogleFonts.cairo(color: kTextSecondary),
            ),
          );
        }
        final docs = snap.data?.docs ?? [];
        if (docs.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.inbox_outlined, color: kTextSecondary, size: 64),
                const SizedBox(height: 16),
                Text(
                  app.t('لا توجد طلبات غير معينة', 'No unassigned requests'),
                  style: GoogleFonts.cairo(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: kTextSecondary,
                  ),
                ),
              ],
            ),
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: docs.length,
          itemBuilder: (context, index) {
            return RequestCard(
              doc: docs[index],
              onApprove: () {
                // Handle approve
              },
              onReject: () {
                // Handle reject
              },
              onViewDetails: () {
                // Handle view details
              },
              onDownloadDocs: () {
                // Handle download docs
              },
            );
          },
        );
      },
    );
  }
}

class _MyRequestsList extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final adminId = FirebaseAuth.instance.currentUser?.uid ?? '';
    
    if (adminId.isEmpty) {
      return Center(
        child: Text(
          app.t('يجب تسجيل الدخول', 'You must be logged in'),
          style: GoogleFonts.cairo(color: kTextSecondary),
        ),
      );
    }
    
    return StreamBuilder(
      stream: AdminService.instance.getAssignedRequests(adminId: adminId),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: kGold));
        }
        if (snap.hasError) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.error_outline, color: kRed, size: 64),
                const SizedBox(height: 16),
                Text(
                  app.t('فشل تحميل الطلبات', 'Failed to load requests'),
                  style: GoogleFonts.cairo(color: kTextSecondary),
                ),
                const SizedBox(height: 8),
                Text(
                  '${snap.error}',
                  style: GoogleFonts.cairo(fontSize: 12, color: kTextSecondary),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          );
        }
        final docs = snap.data?.docs ?? [];
        if (docs.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.inbox_outlined, color: kTextSecondary, size: 64),
                const SizedBox(height: 16),
                Text(
                  app.t('لا توجد طلبات معينة لك', 'No requests assigned to you'),
                  style: GoogleFonts.cairo(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: kTextSecondary,
                  ),
                ),
              ],
            ),
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: docs.length,
          itemBuilder: (context, index) {
            return RequestCard(
              doc: docs[index],
              onApprove: () {
                // Handle approve
              },
              onReject: () {
                // Handle reject
              },
              onViewDetails: () {
                // Handle view details
              },
              onDownloadDocs: () {
                // Handle download docs
              },
            );
          },
        );
      },
    );
  }
}

class _ReviewedRequestsList extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: AdminService.instance.getApplicationRequests(status: 'completed'),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: kGold));
        }
        if (snap.hasError) {
          return Center(
            child: Text(
              app.t('فشل تحميل الطلبات', 'Failed to load requests'),
              style: GoogleFonts.cairo(color: kTextSecondary),
            ),
          );
        }
        final docs = snap.data?.docs ?? [];
        if (docs.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.inbox_outlined, color: kTextSecondary, size: 64),
                const SizedBox(height: 16),
                Text(
                  app.t('لا توجد طلبات تمت معاينتها', 'No reviewed requests'),
                  style: GoogleFonts.cairo(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: kTextSecondary,
                  ),
                ),
              ],
            ),
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: docs.length,
          itemBuilder: (context, index) {
            return RequestCard(
              doc: docs[index],
              onViewDetails: () {
                // Handle view details
              },
              onDownloadDocs: () {
                // Handle download docs
              },
            );
          },
        );
      },
    );
  }
}
