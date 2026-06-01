import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/constants/app_colors.dart';
import '../../core/l10n/app_locale.dart';
import '../../core/utils/date_format_util.dart';
import '../../core/theme/app_design.dart';
import 'design_system.dart';

/// Five-step application track for a single application document.
class ApplicationTimeline extends StatefulWidget {
  final Map<String, dynamic> applicationData;

  const ApplicationTimeline({super.key, required this.applicationData});

  @override
  State<ApplicationTimeline> createState() => _ApplicationTimelineState();
}

class _ApplicationTimelineState extends State<ApplicationTimeline>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseCtrl;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appData = widget.applicationData;
    final steps = [
      app.t('استلام الأوراق', 'Documents received'),
      app.t('مراجعة الملف', 'File review'),
      app.t('التقديم للجامعة', 'Submitted'),
      app.t('انتظار الرد', 'Awaiting response'),
      app.t('القبول النهائي', 'Final acceptance'),
    ];

    int? currentIdx;
    for (var i = 0; i < steps.length; i++) {
      if (appData['step${i + 1}'] != true) {
        currentIdx = i;
        break;
      }
    }

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: AppDesign.cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            app.t('مسار التقديم', 'Application track'),
            style: GoogleFonts.cairo(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: kTextPrimary,
            ),
          ),
          const SizedBox(height: 14),
          ...List.generate(steps.length, (i) {
            final stepNum = i + 1;
            final done = appData['step$stepNum'] == true;
            final isCurrent = currentIdx == i;
            return StaggerItem(
              index: i,
              child: _timelineRow(
                label: steps[i],
                done: done,
                isCurrent: isCurrent,
                showLine: i < steps.length - 1,
                dateLabel: _stepDate(appData, stepNum),
              ),
            );
          }),
        ],
      ),
    );
  }

  String? _stepDate(Map<String, dynamic> data, int stepNum) {
    final at = data['step${stepNum}At'];
    if (at is Timestamp) {
      return formatDateYMMMdJm(at.toDate());
    }
    return null;
  }

  Widget _timelineRow({
    required String label,
    required bool done,
    required bool isCurrent,
    required bool showLine,
    String? dateLabel,
  }) {
    Widget indicator;
    if (done) {
      indicator = Container(
        width: 34,
        height: 34,
        decoration: const BoxDecoration(color: kGreen, shape: BoxShape.circle),
        child: const Icon(Icons.check_rounded, color: Colors.white, size: 18),
      );
    } else if (isCurrent) {
      indicator = ScaleTransition(
        scale: Tween<double>(begin: 0.92, end: 1.08).animate(
          CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut),
        ),
        child: Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: kGold.withValues(alpha: 0.2),
            shape: BoxShape.circle,
            border: Border.all(color: kGold, width: 2),
          ),
          child: const Icon(Icons.radio_button_checked, color: kGold, size: 16),
        ),
      );
    } else {
      indicator = Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(color: kDarkBorder, shape: BoxShape.circle),
        child: Icon(Icons.circle_outlined, color: kTextSecondary, size: 16),
      );
    }

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: done
                    ? kGreen.withValues(alpha: 0.08)
                    : isCurrent
                        ? kGold.withValues(alpha: 0.08)
                        : kDarkBg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: done
                      ? kGreen.withValues(alpha: 0.3)
                      : isCurrent
                          ? kGold.withValues(alpha: 0.4)
                          : kDarkBorder,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    textAlign: TextAlign.start,
                    style: GoogleFonts.cairo(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: done ? kGreen : isCurrent ? kGold : kTextSecondary,
                    ),
                  ),
                  if (dateLabel != null)
                    Text(
                      dateLabel,
                      style: GoogleFonts.cairo(fontSize: 10, color: kTextSecondary),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 10),
          Column(
            children: [
              indicator,
              if (showLine)
                Expanded(
                  child: Container(
                    width: 2,
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    color: kDarkBorder,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
