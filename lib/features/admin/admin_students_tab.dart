import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/constants/app_colors.dart';
import '../../core/l10n/app_locale.dart';
import '../../core/l10n/localized_field.dart';
import '../../core/navigation/app_page_route.dart';
import '../../services/admin_permissions_service.dart';
import '../../services/admin_request_service.dart';
import '../../services/admin_service.dart';
import 'admin_student_detail_screen.dart';

/// تبويب الطلاب: طلبات جديدة + تكليف + تمت المعاينة.
class AdminStudentsTab extends StatefulWidget {
  final AdminPermissions permissions;

  const AdminStudentsTab({super.key, required this.permissions});

  @override
  State<AdminStudentsTab> createState() => _AdminStudentsTabState();
}

class _AdminStudentsTabState extends State<AdminStudentsTab>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final canTake = widget.permissions.canTakeRequests;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: TabBar(
            controller: _tabs,
            indicatorColor: kGold,
            labelColor: kGold,
            unselectedLabelColor: kTextSecondary,
            labelStyle: GoogleFonts.cairo(fontWeight: FontWeight.w800, fontSize: 13),
            tabs: [
              Tab(text: app.t('غير معين', 'Unassigned')),
              if (canTake)
                Tab(
                  child: StreamBuilder<int>(
                    stream: AdminRequestService.instance.watchMyRequestsCount(),
                    builder: (context, snap) {
                      final n = snap.data ?? 0;
                      return Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(app.t('طلباتي', 'My requests')),
                          if (n > 0) ...[
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: kGold,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                '$n',
                                style: GoogleFonts.cairo(
                                  fontSize: 10,
                                  color: kNavy,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ],
                        ],
                      );
                    },
                  ),
                ),
              Tab(text: app.t('تمت المعاينة', 'Reviewed')),
            ],
          ),
        ),
        Expanded(
          child: TabBarView(
            controller: _tabs,
            children: [
              _UnassignedList(canAddApplications: widget.permissions.canAddApplications, canTake: canTake),
              if (canTake) _MyRequestsList(canAddApplications: widget.permissions.canAddApplications),
              const _SeenRequestsList(),
            ],
          ),
        ),
      ],
    );
  }
}

/// طلبات جديدة غير مُعيَّنة لأحد.
class _UnassignedList extends StatelessWidget {
  final bool canAddApplications;
  final bool canTake;

  const _UnassignedList({required this.canAddApplications, required this.canTake});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: AdminService.instance.getUnassignedRequests(),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: kGold, strokeWidth: 2));
        }
        final docs = snap.data?.docs ?? [];
        if (docs.isEmpty) {
          return Center(
            child: Text(
              app.t('لا توجد طلبات غير معينة', 'No unassigned requests'),
              style: GoogleFonts.cairo(color: kTextSecondary),
            ),
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: docs.length,
          itemBuilder: (_, i) => _RequestTile(
                doc: docs[i],
                isNew: true,
                canAddApplications: canAddApplications,
                canTake: canTake,
              ),
        );
      },
    );
  }
}

/// طلبات مُعيَّنة للمسجل الحالي.
class _MyRequestsList extends StatefulWidget {
  final bool canAddApplications;

  const _MyRequestsList({required this.canAddApplications});

  @override
  State<_MyRequestsList> createState() => _MyRequestsListState();
}

class _MyRequestsListState extends State<_MyRequestsList> {
  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid ?? '';
    
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: AdminRequestService.instance.watchMyRequests(uid),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: kGold, strokeWidth: 2));
        }
        if (snap.hasError) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.error_outline, color: kRed, size: 48),
                const SizedBox(height: 16),
                Text(
                  app.t('فشل تحميل الطلبات', 'Failed to load requests'),
                  style: GoogleFonts.cairo(color: kTextSecondary),
                ),
                const SizedBox(height: 8),
                Text(
                  snap.error.toString(),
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
            child: Text(
              app.t('لا توجد طلبات مسندة إليك', 'No requests assigned to you'),
              style: GoogleFonts.cairo(color: kTextSecondary),
            ),
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: docs.length,
          itemBuilder: (_, i) => _RequestTile(
                doc: docs[i],
                isNew: docs[i].data()['status'] == 'new',
                canAddApplications: widget.canAddApplications,
                canTake: false,
              ),
        );
      },
    );
  }
}

class _SeenRequestsList extends StatelessWidget {
  const _SeenRequestsList();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: AdminRequestService.instance.watchSeenRequests(),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: kGold, strokeWidth: 2));
        }
        final docs = snap.data?.docs ?? [];
        if (docs.isEmpty) {
          return Center(
            child: Text(
              app.t('لم تُعاين أي طلب بعد', 'No reviewed requests yet'),
              style: GoogleFonts.cairo(color: kTextSecondary),
            ),
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: docs.length,
          itemBuilder: (_, i) => _RequestTile(doc: docs[i], isNew: false, canAddApplications: false, canTake: false),
        );
      },
    );
  }
}

class _RequestTile extends StatelessWidget {
  final QueryDocumentSnapshot<Map<String, dynamic>> doc;
  final bool isNew;
  final bool canAddApplications;
  final bool canTake;

  const _RequestTile({
    required this.doc,
    required this.isNew,
    this.canAddApplications = false,
    this.canTake = false,
  });

  Future<void> _open(BuildContext context) async {
    final data = doc.data();
    final studentId = data['studentId']?.toString() ?? '';
    final studentName = data['studentName']?.toString() ?? '';
    final appId = data['applicationId']?.toString();

    if (isNew) {
      await AdminRequestService.instance.markSeen(doc.id);
    }

    if (!context.mounted) return;
    await Navigator.push(
      context,
      appSlideRoute(
        AdminStudentDetailScreen(
          studentId: studentId,
          studentName: studentName,
          initialApplicationId: appId,
          canAddApplications: canAddApplications,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final data = doc.data();
    final name = data['studentName']?.toString() ?? '';
    final type = data['requestType']?.toString() ?? 'university';
    final typeLabel = type == 'package'
        ? app.t('باقة', 'Package')
        : type == 'lead'
            ? app.t('استفسار', 'Inquiry')
            : app.t('تقديم', 'Application');
    final typeColor = type == 'package'
        ? kGold
        : type == 'lead'
            ? Colors.lightBlueAccent
            : kGreen;
    final uni = type == 'package'
        ? '${app.t('باقة', 'Package')}: ${data['packageName'] ?? ''}'
        : type == 'lead'
            ? '${app.t('استفسار', 'Inquiry')}: ${data['desiredMajor'] ?? ''}'
            : L10n.applicationUniversity(data);
    final major = type == 'university' ? L10n.applicationMajor(data) : '';
    final msg = data['message']?.toString() ?? '';
    final assignedToName = data['assignedToName']?.toString() ?? '';
    final isAssignedToMe = data['assignedTo']?.toString() == FirebaseAuth.instance.currentUser?.uid;

    return GestureDetector(
      onTap: () => _open(context),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isNew ? kGold.withValues(alpha: 0.1) : kDarkCard,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isNew ? kGold.withValues(alpha: 0.5) : kDarkBorder,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              isNew ? Icons.fiber_new_rounded : Icons.check_circle_outline,
              color: isNew ? kGold : kGreen,
              size: 28,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: typeColor.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: typeColor.withValues(alpha: 0.5)),
                        ),
                        child: Text(
                          typeLabel,
                          style: GoogleFonts.cairo(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            color: typeColor,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          name,
                          style: GoogleFonts.cairo(
                            fontWeight: FontWeight.w800,
                            color: kTextPrimary,
                            fontSize: 15,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  Text(
                    major.isNotEmpty ? '$uni — $major' : uni,
                    style: GoogleFonts.cairo(fontSize: 12, color: kGold),
                  ),
                  if (msg.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        msg,
                        style: GoogleFonts.cairo(fontSize: 11, color: kTextSecondary),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.start,
                      ),
                    ),
                  if (assignedToName.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Row(
                        children: [
                          Icon(isAssignedToMe ? Icons.person : Icons.person_outline, size: 13, color: kGold),
                          const SizedBox(width: 4),
                          Text(
                            isAssignedToMe
                                ? app.t('مسند إليك', 'Assigned to you')
                                : '${app.t('مسند إلى', 'Assigned to')} $assignedToName',
                            style: GoogleFonts.cairo(fontSize: 10, color: kGold, fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                    ),
                  if (isNew && canTake && assignedToName.isEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Row(
                        children: [
                          Text(
                            app.t('اضغط للمعاينة', 'Tap to review'),
                            style: GoogleFonts.cairo(fontSize: 10, color: kGold),
                          ),
                          const Spacer(),
                          SizedBox(
                            height: 28,
                            child: ElevatedButton.icon(
                              onPressed: () => AdminRequestService.instance.assignToMe(doc.id),
                              icon: const Icon(Icons.person_add_alt_1, size: 14),
                              label: Text(
                                app.t('تكليف', 'Assign to me'),
                                style: GoogleFonts.cairo(fontSize: 11, fontWeight: FontWeight.w700),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: kGold,
                                foregroundColor: kNavy,
                                padding: const EdgeInsets.symmetric(horizontal: 10),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  if (isNew && assignedToName.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        app.t('اضغط للمعاينة', 'Tap to review'),
                        style: GoogleFonts.cairo(fontSize: 10, color: kGold),
                      ),
                    ),
                ],
              ),
            ),
            const Icon(Icons.chevron_left, color: kTextSecondary),
          ],
        ),
      ),
    );
  }
}
