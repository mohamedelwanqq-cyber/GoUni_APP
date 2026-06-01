import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/constants/app_colors.dart';
import '../../core/l10n/app_locale.dart';

class RequestCard extends StatefulWidget {
  final QueryDocumentSnapshot doc;
  final VoidCallback? onApprove;
  final VoidCallback? onReject;
  final VoidCallback? onViewDetails;
  final VoidCallback? onDownloadDocs;

  const RequestCard({
    super.key,
    required this.doc,
    this.onApprove,
    this.onReject,
    this.onViewDetails,
    this.onDownloadDocs,
  });

  @override
  State<RequestCard> createState() => _RequestCardState();
}

class _RequestCardState extends State<RequestCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final data = widget.doc.data() as Map<String, dynamic>;
    final studentId = data['studentId']?.toString() ?? '';
    final universityId = data['universityId']?.toString() ?? '';
    final status = data['status']?.toString() ?? 'new';
    final createdAt = data['createdAt'] as Timestamp?;
    final date = createdAt?.toDate() ?? DateTime.now();

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: kSurface3D,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _getStatusColor(status).withValues(alpha: 0.3)),
        boxShadow: [
          BoxShadow(
            color: _getStatusColor(status).withValues(alpha: 0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          // Main Content
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Row(
                  children: [
                    // Status Badge
                    _StatusBadge(status: status),
                    const SizedBox(width: 12),
                    // Student ID
                    Text(
                      app.t('رقم الطالب', 'Student ID') + ': $studentId',
                      style: GoogleFonts.cairo(
                        fontSize: 12,
                        color: kTextSecondary,
                      ),
                    ),
                    const Spacer(),
                    // Expand Button
                    IconButton(
                      onPressed: () {
                        setState(() => _expanded = !_expanded);
                      },
                      icon: Icon(
                        _expanded ? Icons.expand_less : Icons.expand_more,
                        color: kTextSecondary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                // University
                Row(
                  children: [
                    const Icon(Icons.school_outlined, color: kGold, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      universityId,
                      style: GoogleFonts.cairo(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: kTextPrimary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                // Date
                Row(
                  children: [
                    const Icon(Icons.calendar_today_outlined, color: kTextSecondary, size: 18),
                    const SizedBox(width: 8),
                    Text(
                      '${date.day}/${date.month}/${date.year}',
                      style: GoogleFonts.cairo(
                        fontSize: 12,
                        color: kTextSecondary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                // Action Buttons
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: widget.onViewDetails,
                        icon: const Icon(Icons.visibility_outlined, size: 18),
                        label: Text(
                          app.t('عرض التفاصيل', 'View Details'),
                          style: GoogleFonts.cairo(fontSize: 12),
                        ),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: kBlue,
                          side: BorderSide(color: kBlue.withValues(alpha: 0.3)),
                          padding: const EdgeInsets.symmetric(vertical: 8),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: widget.onDownloadDocs,
                        icon: const Icon(Icons.download_outlined, size: 18),
                        label: Text(
                          app.t('تحميل المستندات', 'Download Docs'),
                          style: GoogleFonts.cairo(fontSize: 12),
                        ),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: kTextSecondary,
                          side: BorderSide(color: kBorder),
                          padding: const EdgeInsets.symmetric(vertical: 8),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          // Expanded Details
          if (_expanded) ...[
            const Divider(color: kBorder),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    app.t('الإجراءات السريعة', 'Quick Actions'),
                    style: GoogleFonts.cairo(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: kTextPrimary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: widget.onApprove,
                          icon: const Icon(Icons.check_circle, size: 18),
                          label: Text(
                            app.t('قبول', 'Approve'),
                            style: GoogleFonts.cairo(fontSize: 12),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: kGreen,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 10),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: widget.onReject,
                          icon: const Icon(Icons.cancel, size: 18),
                          label: Text(
                            app.t('رفض', 'Reject'),
                            style: GoogleFonts.cairo(fontSize: 12),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: kRed,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 10),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'new':
      case 'pending':
        return kOrange;
      case 'accepted':
        return kGreen;
      case 'rejected':
        return kRed;
      case 'missing_documents':
        return kOrange;
      default:
        return kTextSecondary;
    }
  }
}

class _StatusBadge extends StatelessWidget {
  final String status;

  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    Color color;
    String label;

    switch (status) {
      case 'new':
        color = kOrange;
        label = app.t('جديد', 'New');
        break;
      case 'pending':
        color = kOrange;
        label = app.t('قيد المراجعة', 'Pending');
        break;
      case 'accepted':
        color = kGreen;
        label = app.t('مقبول', 'Accepted');
        break;
      case 'rejected':
        color = kRed;
        label = app.t('مرفوض', 'Rejected');
        break;
      case 'missing_documents':
        color = kOrange;
        label = app.t('ناقص المستندات', 'Missing Docs');
        break;
      default:
        color = kTextSecondary;
        label = status;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: GoogleFonts.cairo(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
}
