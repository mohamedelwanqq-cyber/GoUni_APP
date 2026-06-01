import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/constants/app_colors.dart';
import '../../core/l10n/app_locale.dart';

class HelpButton extends StatelessWidget {
  final VoidCallback? onTap;
  final String? customMessage;

  const HelpButton({
    super.key,
    this.onTap,
    this.customMessage,
  });

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.help_outline_rounded, color: kGold),
      onPressed: onTap ?? () => _showHelpDialog(context),
      tooltip: app.t('مساعدة', 'Help'),
    );
  }

  void _showHelpDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: kDarkCard,
        title: Row(
          children: [
            const Icon(Icons.help_outline_rounded, color: kGold),
            const SizedBox(width: 12),
            Text(
              app.t('تحتاج مساعدة؟', 'Need help?'),
              style: GoogleFonts.cairo(
                color: kTextPrimary,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              customMessage ?? app.t(
                'إذا واجهت أي مشكلة أو كان لديك استفسار، يمكنك:\n\n'
                '• التواصل معنا عبر الشات\n'
                '• زيارة مركز المكتب\n'
                '• مراجعة دليل الاستخدام',
                'If you face any issue or have a question, you can:\n\n'
                '• Contact us via chat\n'
                '• Visit the office center\n'
                '• Check the user guide',
              ),
              style: GoogleFonts.cairo(
                color: kTextSecondary,
                height: 1.5,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 16),
            _buildHelpOption(
              context,
              icon: Icons.chat_rounded,
              title: app.t('تواصل معنا', 'Contact us'),
              subtitle: app.t('محادثة مباشرة مع الدعم', 'Live chat with support'),
              onTap: () {
                Navigator.pop(ctx);
                // Navigate to chat
              },
            ),
            const SizedBox(height: 8),
            _buildHelpOption(
              context,
              icon: Icons.phone_rounded,
              title: app.t('اتصل بنا', 'Call us'),
              subtitle: app.t('رقم الدعم الفني', 'Support phone number'),
              onTap: () {
                Navigator.pop(ctx);
                // Open phone dialer
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              app.t('إغلاق', 'Close'),
              style: GoogleFonts.cairo(color: kTextSecondary),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHelpOption(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: kElevated,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: kHighlight.withValues(alpha: 0.2)),
          ),
          child: Row(
            children: [
              Icon(icon, color: kGold, size: 24),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: GoogleFonts.cairo(
                        color: kTextPrimary,
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                      ),
                    ),
                    Text(
                      subtitle,
                      style: GoogleFonts.cairo(
                        color: kTextSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_left, color: kTextSecondary),
            ],
          ),
        ),
      ),
    );
  }
}
