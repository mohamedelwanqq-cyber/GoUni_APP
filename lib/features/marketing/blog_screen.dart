import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_links.dart';
import '../../core/l10n/app_locale.dart';
import '../../shared/widgets/go_uni_app_bar.dart';

/// In-app blog / knowledge base (website content).
class BlogScreen extends StatelessWidget {
  const BlogScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kDarkBg,
      appBar: GoUniAppBar(title: app.t('المدونة والأدلة', 'Blog & guides')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.article_rounded, size: 64, color: kGold),
            const SizedBox(height: 16),
            Text(
              app.t('المدونة والأدلة', 'Blog & guides'),
              style: GoogleFonts.cairo(fontSize: 20, fontWeight: FontWeight.w700, color: kTextPrimary),
            ),
            const SizedBox(height: 8),
            Text(
              app.t('سيتم فتح المدونة في المتصفح', 'Blog will open in browser'),
              style: GoogleFonts.cairo(fontSize: 14, color: kTextSecondary),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: kGold),
              onPressed: () async {
                final url = Uri.parse(AppLinks.blogUrl);
                if (await canLaunchUrl(url)) {
                  await launchUrl(url, mode: LaunchMode.externalApplication);
                }
              },
              child: Text(
                app.t('فتح المدونة', 'Open blog'),
                style: GoogleFonts.cairo(color: kNavy, fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
