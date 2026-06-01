import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/constants/app_colors.dart';
import '../../core/l10n/app_locale.dart';
import '../../core/utils/document_dedup.dart';
import '../../core/utils/document_display.dart';
import '../../core/theme/app_design.dart';
import '../../services/document_service.dart';
import '../../shared/widgets/cyber_ui.dart';
import '../../shared/widgets/design_system.dart';
import '../../shared/widgets/help_button.dart';
import 'student_document_upload_tile.dart';

class DocumentsScreen extends StatefulWidget {
  final Map<String, dynamic>? userData;

  const DocumentsScreen({super.key, this.userData});

  @override
  State<DocumentsScreen> createState() => _DocumentsScreenState();
}

class _DocumentsScreenState extends State<DocumentsScreen> {
  bool _ensureStarted = false;

  void _ensureSlotsIfNeeded(bool empty) {
    if (!empty || _ensureStarted) return;
    _ensureStarted = true;
    DocumentService.instance.ensureRequiredDocuments();
  }

  List<QueryDocumentSnapshot<Map<String, dynamic>>> _sortedDocs(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> docs,
  ) {
    final list = docs.toList();
    list.sort((a, b) {
      final ta = a.data()['createdAt'];
      final tb = b.data()['createdAt'];
      if (ta is Timestamp && tb is Timestamp) return tb.compareTo(ta);
      return 0;
    });
    return list;
  }

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid;

    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: uid == null
              ? null
              : FirebaseFirestore.instance
                  .collection('documents')
                  .where('studentId', isEqualTo: uid)
                  .snapshots(),
          builder: (context, docSnap) {
                if (docSnap.connectionState == ConnectionState.waiting) {
                  return const AppLoading();
                }
                if (docSnap.hasError) {
                  return AppEmptyState(
                    icon: Icons.error_outline,
                    title: app.t('تعذّر تحميل الأوراق', 'Failed to load documents'),
                  );
                }

                final allDocs = uniqueDocumentsByType(
                  _sortedDocs(docSnap.data?.docs ?? []),
                );
                final total = allDocs.length;
                final done = allDocs.where((d) {
                  final s = d.data()['status']?.toString();
                  return s == 'done' || s == 'uploaded';
                }).length;
                final missing =
                    allDocs.where((d) => d.data()['status']?.toString() == 'missing').length;

                if (allDocs.isEmpty) {
                  _ensureSlotsIfNeeded(true);
                  return CustomScrollView(
                    slivers: [
                      SliverToBoxAdapter(child: _header(total, done, missing)),
                      SliverFillRemaining(
                        hasScrollBody: false,
                        child: AppEmptyState(
                          icon: Icons.folder_open_outlined,
                          title: app.t('جاري تجهيز الأوراق...', 'Preparing documents...'),
                          subtitle: app.t(
                            'ارفع صور المستندات المطلوبة من هنا',
                            'Upload required document photos here',
                          ),
                        ),
                      ),
                    ],
                  );
                }

                // Always show every document in one scrollable list (no TabBarView).
                return CustomScrollView(
                  slivers: [
                    SliverToBoxAdapter(child: _header(total, done, missing)),
                    _documentsSliver(allDocs),
                    const SliverToBoxAdapter(child: SizedBox(height: 24)),
                  ],
                );
          },
    );
  }

  Widget _documentsSliver(List<QueryDocumentSnapshot<Map<String, dynamic>>> docs) {
    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate(
          (context, i) {
            final doc = docs[i];
            return StudentDocumentUploadTile(
              key: ValueKey(doc.id),
              documentId: doc.id,
              data: doc.data(),
            );
          },
          childCount: docs.length,
        ),
      ),
    );
  }

  Widget _header(int total, int done, int missing) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: CyberSectionTitle(
                  title: app.t('أوراقي ومستنداتي', 'My documents'),
                  subtitle: app.t('الحالة محدثة من المكتب', 'Status updated by the office'),
                ),
              ),
              const HelpButton(),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: CyberStatChip(icon: Icons.description_outlined, value: '$total', label: app.t('الإجمالي', 'Total'), glow: kNeonPurple)),
              const SizedBox(width: 8),
              Expanded(child: CyberStatChip(icon: Icons.check_circle_outline, value: '$done', label: app.t('مكتمل', 'Done'), glow: kGreen)),
              const SizedBox(width: 8),
              Expanded(child: CyberStatChip(icon: Icons.warning_amber_rounded, value: '$missing', label: app.t('ناقص', 'Missing'), glow: kRed)),
            ],
          ),
        ],
      ),
    );
  }

}

/// Read-only document row (admin views, exports).
class DocumentCard extends StatelessWidget {
  final Map<String, dynamic> data;

  const DocumentCard({super.key, required this.data});

  Color _borderColor(String status) {
    switch (status) {
      case 'done':
        return kGreen;
      case 'review':
        return kOrange;
      case 'uploaded':
        return Colors.blue;
      default:
        return kRed;
    }
  }

  @override
  Widget build(BuildContext context) {
    final displayName = documentDisplayTitle(data);
    final note = data['note']?.toString().trim() ?? '';
    final emoji = data['emoji']?.toString() ?? '📄';
    final status = data['status']?.toString() ?? 'missing';
    final border = _borderColor(status);

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 10),
      decoration: AppDesign.cardDecoration(),
      child: Stack(
        children: [
          PositionedDirectional(
            top: 0,
            bottom: 0,
            end: 0,
            child: Container(
              width: 4,
              decoration: BoxDecoration(
                color: border,
                borderRadius: const BorderRadius.only(
                  topRight: Radius.circular(AppDesign.radiusCard),
                  bottomRight: Radius.circular(AppDesign.radiusCard),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Text(emoji, style: const TextStyle(fontSize: 32)),
                    const Spacer(),
                    _statusBadge(status),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  displayName,
                  style: const TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: kTextPrimary,
                    height: 1.3,
                  ),
                  textAlign: TextAlign.start,
                ),
                if (note.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    note,
                    style: GoogleFonts.cairo(
                      fontSize: 13,
                      color: kTextSecondary,
                      height: 1.3,
                    ),
                    textAlign: TextAlign.start,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _statusBadge(String status) {
    String label;
    Color fg;
    switch (status) {
      case 'done':
        label = app.t('تم ✓', 'Done ✓');
        fg = kGreen;
        break;
      case 'review':
        label = app.t('مراجعة', 'Review');
        fg = kOrange;
        break;
      case 'uploaded':
        label = app.t('مرفوع ↑', 'Uploaded ↑');
        fg = Colors.blue;
        break;
      default:
        label = app.t('ناقص !', 'Missing !');
        fg = kRed;
    }
    return AppStatusBadge(label: label, color: fg);
  }
}
