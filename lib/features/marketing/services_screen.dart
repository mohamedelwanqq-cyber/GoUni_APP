import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/gouni_marketing_content.dart';
import '../../core/l10n/app_locale.dart';
import '../../core/theme/app_design.dart';
import '../../core/utils/external_links.dart';
import '../../shared/widgets/design_system.dart';
import '../../shared/widgets/go_uni_app_bar.dart';

/// «خدماتنا» — same services as the website, app theme.
class ServicesScreen extends StatelessWidget {
  const ServicesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kDarkBg,
      appBar: GoUniAppBar(title: app.t('خدماتنا', 'Our services')),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                app.t(
                  'استشارات شاملة للقبول في الجامعات الخاصة والأهلية والدولية في مصر.',
                  'Comprehensive consulting for private, national and international universities in Egypt.',
                ),
                style: GoogleFonts.cairo(fontSize: 14, color: kTextSecondary, height: 1.45),
                textAlign: TextAlign.start,
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, i) {
                  final s = GoUniMarketingContent.services[i];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: AppDesign.cardDecoration(),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: kGold.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(s.icon, color: kGold, size: 24),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  s.title,
                                  style: GoogleFonts.cairo(
                                    fontWeight: FontWeight.w800,
                                    color: kTextPrimary,
                                    fontSize: 15,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  s.description,
                                  style: GoogleFonts.cairo(
                                    fontSize: 12,
                                    color: kTextSecondary,
                                    height: 1.4,
                                  ),
                                  textAlign: TextAlign.start,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
                childCount: GoUniMarketingContent.services.length,
              ),
            ),
          ),
          SliverToBoxAdapter(child: TestimonialsSection()),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: AppGoldButton(
                label: app.t('تواصل عبر واتساب', 'Contact via WhatsApp'),
                icon: Icons.chat_rounded,
                onPressed: () => ExternalLinks.openWhatsApp(
                  message: ExternalLinks.consultationWhatsAppMessage(),
                ),
              ),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 24)),
        ],
      ),
    );
  }
}

class TestimonialsSection extends StatelessWidget {
  final EdgeInsetsGeometry padding;

  const TestimonialsSection({super.key, this.padding = const EdgeInsets.fromLTRB(16, 20, 16, 8)});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            app.t('آراء عملائنا', 'Client testimonials'),
            style: GoogleFonts.cairo(
              fontSize: 18,
              fontWeight: FontWeight.w900,
              color: kTextPrimary,
            ),
            textAlign: TextAlign.start,
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 160,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: GoUniMarketingContent.testimonials.length,
              separatorBuilder: (_, __) => const SizedBox(width: 12),
              itemBuilder: (_, i) {
                final t = GoUniMarketingContent.testimonials[i];
                return Container(
                  width: 280,
                  padding: const EdgeInsets.all(14),
                  decoration: AppDesign.cardDecoration(borderColor: kGold.withValues(alpha: 0.25)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          '"${t.quote}"',
                          style: GoogleFonts.cairo(
                            fontSize: 12,
                            color: kTextSecondary,
                            height: 1.4,
                          ),
                          maxLines: 4,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Text(
                        t.name,
                        style: GoogleFonts.cairo(
                          fontWeight: FontWeight.w800,
                          color: kGold,
                          fontSize: 13,
                        ),
                      ),
                      Text(
                        t.subtitle,
                        style: GoogleFonts.cairo(fontSize: 11, color: kTextSecondary),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class MarketingFaqSection extends StatelessWidget {
  const MarketingFaqSection({super.key});

  @override
  Widget build(BuildContext context) {
    final items = GoUniMarketingContent.marketingFaq();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          app.t('أسئلة شائعة', 'FAQ'),
          style: GoogleFonts.cairo(
            fontSize: 18,
            fontWeight: FontWeight.w900,
            color: kTextPrimary,
          ),
          textAlign: TextAlign.start,
        ),
        const SizedBox(height: 10),
        ...items.map(
          (item) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Theme(
              data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
              child: ExpansionTile(
                tilePadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 0),
                collapsedBackgroundColor: kDarkCard,
                backgroundColor: kDarkCard,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: const BorderSide(color: kDarkBorder),
                ),
                collapsedShape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: const BorderSide(color: kDarkBorder),
                ),
                title: Text(
                  app.t(item['q_ar']!, item['q_en']!),
                  style: GoogleFonts.cairo(
                    fontWeight: FontWeight.w700,
                    color: kTextPrimary,
                    fontSize: 13,
                  ),
                  textAlign: TextAlign.start,
                ),
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                    child: Text(
                      app.t(item['a_ar']!, item['a_en']!),
                      style: GoogleFonts.cairo(fontSize: 12, color: kTextSecondary, height: 1.45),
                      textAlign: TextAlign.start,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class GoUniStatsStrip extends StatelessWidget {
  const GoUniStatsStrip({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        alignment: WrapAlignment.start,
        children: GoUniMarketingContent.stats.map((s) {
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: kDarkCard,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: kDarkBorder),
            ),
            child: RichText(
              text: TextSpan(
                style: GoogleFonts.cairo(fontSize: 11, color: kTextSecondary),
                children: [
                  TextSpan(
                    text: '${s.value} ',
                    style: GoogleFonts.cairo(
                      color: kGold,
                      fontWeight: FontWeight.w900,
                      fontSize: 13,
                    ),
                  ),
                  TextSpan(text: app.t(s.labelAr, s.labelEn)),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
