import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/constants/app_colors.dart';
import '../../core/l10n/app_locale.dart';
import '../../core/theme/app_design.dart';
import '../../services/application_progress_service.dart';
import '../../services/urgent_service.dart';
import 'design_system.dart';

/// Urgent review request — use [prominent] on مسار الملف / home.
class UrgentRequestCard extends StatefulWidget {
  final Map<String, dynamic> application;
  final String studentName;
  final bool prominent;

  const UrgentRequestCard({
    super.key,
    required this.application,
    required this.studentName,
    this.prominent = false,
  });

  @override
  State<UrgentRequestCard> createState() => _UrgentRequestCardState();
}

class _UrgentRequestCardState extends State<UrgentRequestCard> {
  bool _loading = false;

  Future<void> _request() async {
    setState(() => _loading = true);
    try {
      await UrgentService.instance.requestUrgent(
        studentName: widget.studentName,
        application: widget.application,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              app.t('تم إرسال طلب الاستعجال للمكتب', 'Urgent request sent to the office'),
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
              e.toString().replaceFirst('Bad state: ', ''),
              style: GoogleFonts.cairo(),
            ),
            backgroundColor: kRed,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final e = ApplicationProgressService.urgentEligibility(widget.application);
    if (e.dismissCard) return const SizedBox.shrink();
    final prominent = widget.prominent;

    return Container(
      width: double.infinity,
      margin: EdgeInsets.only(bottom: prominent ? 16 : 0),
      padding: EdgeInsets.all(prominent ? 18 : 14),
      decoration: BoxDecoration(
        color: prominent ? kRed.withValues(alpha: 0.12) : kOrange.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppDesign.radiusCard),
        border: Border.all(
          color: prominent ? kRed.withValues(alpha: 0.55) : kOrange.withValues(alpha: 0.35),
          width: prominent ? 1.5 : 1,
        ),
        boxShadow: prominent ? AppDesign.cardShadow : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(
                Icons.priority_high_rounded,
                color: prominent ? kRed : kOrange,
                size: prominent ? 28 : 22,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  prominent
                      ? app.t('استعجال — تسريع مراجعة الأوراق', 'Urgent — speed up document review')
                      : app.t('طلب استعجال', 'Urgent request'),
                  style: GoogleFonts.cairo(
                    fontWeight: FontWeight.w800,
                    fontSize: prominent ? 16 : 14,
                    color: kTextPrimary,
                  ),
                  textAlign: TextAlign.start,
                ),
              ),
            ],
          ),
          if (!e.canRequest && e.message().isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              e.message(),
              style: GoogleFonts.cairo(fontSize: 12, color: kTextSecondary, height: 1.35),
              textAlign: TextAlign.start,
            ),
          ],
          if (e.canRequest) ...[
            const SizedBox(height: 12),
            prominent
                ? SizedBox(
                    height: 48,
                    child: ElevatedButton.icon(
                      onPressed: _loading ? null : _request,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: kRed,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppDesign.radiusButton),
                        ),
                        elevation: 0,
                      ),
                      icon: _loading
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                          : const Icon(Icons.bolt_rounded),
                      label: Text(
                        app.t('إرسال طلب الاستعجال', 'Send urgent request'),
                        style: GoogleFonts.cairo(fontWeight: FontWeight.w800, fontSize: 15),
                      ),
                    ),
                  )
                : AppGoldButton(
                    label: app.t('طلب استعجال المراجعة', 'Request urgent review'),
                    loading: _loading,
                    onPressed: _request,
                  ),
          ],
        ],
      ),
    );
  }
}
