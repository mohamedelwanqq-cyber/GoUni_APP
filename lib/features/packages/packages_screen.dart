import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_links.dart';
import '../../core/constants/gouni_packages.dart';
import '../../core/constants/payment_methods.dart';
import '../../core/l10n/app_locale.dart';
import '../../core/navigation/app_page_route.dart';
import '../../core/theme/app_design.dart';
import '../../core/utils/external_links.dart';
import '../../services/package_inquiry_service.dart';
import '../../services/packages_catalog_service.dart';
import '../../shared/widgets/design_system.dart';
import '../../shared/widgets/go_uni_app_bar.dart';
import '../../shared/widgets/payment_method_logo.dart';
import '../marketing/services_screen.dart';
import '../payments/payment_checkout_sheet.dart';

/// GoUni service packages — same plans as the website, styled for the app.
class PackagesScreen extends StatelessWidget {
  final VoidCallback? onOpenChat;
  final VoidCallback? onBrowseUniversities;
  final String? studentName;

  const PackagesScreen({
    super.key,
    this.onOpenChat,
    this.onBrowseUniversities,
    this.studentName,
  });

  Future<void> _callSupport() async => ExternalLinks.openPhone(AppLinks.supportPhone1);

  Future<void> _openWebsite() async => ExternalLinks.openWebsite();

  void _consult(BuildContext context, GoUniPackage package) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _PackageDetailSheet(
        package: package,
        studentName: studentName ?? app.t('طالب', 'Student'),
        onOpenChat: () {
          Navigator.pop(ctx);
          if (onOpenChat != null) {
            onOpenChat!();
          } else if (context.mounted) {
            Navigator.pop(context);
          }
        },
        onCall: _callSupport,
        onOpenPayments: onOpenChat,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<GoUniPackage>>(
      stream: PackagesCatalogService.instance.watchPackages(),
      builder: (context, snap) {
        final packages = snap.data ?? GoUniPackages.all;
        return _buildScaffold(context, packages);
      },
    );
  }

  Widget _buildScaffold(BuildContext context, List<GoUniPackage> packages) {
    return Scaffold(
      backgroundColor: kDarkBg,
      appBar: GoUniAppBar(title: app.t('باقات GoUni', 'GoUni packages')),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Container(
              width: double.infinity,
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: AppDesign.headerGradient,
                borderRadius: BorderRadius.circular(AppDesign.radiusCard),
                border: Border.all(color: kGold.withValues(alpha: 0.35)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'INVESTMENT',
                    style: GoogleFonts.cairo(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: kGold,
                      letterSpacing: 1.2,
                    ),
                    textAlign: TextAlign.start,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    app.t('باقات مرنة', 'Flexible plans'),
                    style: GoogleFonts.cairo(
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                      color: kTextPrimary,
                    ),
                    textAlign: TextAlign.start,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    app.t(
                      'خطط دعم منظمة تناسب احتياجاتك وميزانيتك — من الاستشارة إلى التقديم الكامل',
                      'Structured support plans for your goals and budget — from consultation to full application handling',
                    ),
                    style: GoogleFonts.cairo(fontSize: 13, color: kTextSecondary, height: 1.45),
                    textAlign: TextAlign.start,
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: kGreen.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: kGreen.withValues(alpha: 0.4)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.info_outline_rounded, color: kGreen, size: 22),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        app.t(GoUniPackages.freeInquiryNoteAr, GoUniPackages.freeInquiryNoteEn),
                        style: GoogleFonts.cairo(fontSize: 12, color: kTextPrimary, height: 1.4),
                        textAlign: TextAlign.start,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => ExternalLinks.openWhatsApp(
                        message: ExternalLinks.consultationWhatsAppMessage(),
                      ),
                      icon: const Icon(Icons.chat_rounded, color: kGold, size: 18),
                      label: Text(
                        app.t('واتساب', 'WhatsApp'),
                        style: GoogleFonts.cairo(color: kGold, fontWeight: FontWeight.w700, fontSize: 12),
                      ),
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(color: kGold.withValues(alpha: 0.45)),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _callSupport,
                      icon: const Icon(Icons.phone_rounded, color: kGold, size: 18),
                      label: Text(
                        app.t('احجز استشارة', 'Book consultation'),
                        style: GoogleFonts.cairo(color: kGold, fontWeight: FontWeight.w700, fontSize: 12),
                      ),
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(color: kGold.withValues(alpha: 0.45)),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, i) {
                  final package = packages[i];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: _PackageCard(
                      package: package,
                      onDetails: () => _consult(context, package),
                      onSelect: () => _consult(context, package),
                    ),
                  );
                },
                childCount: packages.length,
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: MarketingFaqSection(),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: _PaymentHintCard(),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (onBrowseUniversities != null)
                    OutlinedButton.icon(
                      onPressed: onBrowseUniversities,
                      icon: const Icon(Icons.school_outlined, color: kGold),
                      label: Text(
                        app.t('استكشف الجامعات في التطبيق', 'Browse universities in the app'),
                        style: GoogleFonts.cairo(color: kGold, fontWeight: FontWeight.w700),
                      ),
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(color: kGold.withValues(alpha: 0.5)),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppDesign.radiusButton),
                        ),
                      ),
                    ),
                  const SizedBox(height: 10),
                  TextButton.icon(
                    onPressed: _openWebsite,
                    icon: const Icon(Icons.language_rounded, color: kTextSecondary, size: 18),
                    label: Text(
                      app.t('عرض الباقات على الموقع', 'View packages on website'),
                      style: GoogleFonts.cairo(color: kTextSecondary, fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PackageCard extends StatelessWidget {
  final GoUniPackage package;
  final VoidCallback onDetails;
  final VoidCallback onSelect;

  const _PackageCard({
    required this.package,
    required this.onDetails,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final borderColor = package.featured ? kGold : kDarkBorder;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          decoration: BoxDecoration(
            color: kDarkCard,
            borderRadius: BorderRadius.circular(AppDesign.radiusCard),
            border: Border.all(color: borderColor, width: package.featured ? 2 : 1),
            boxShadow: package.featured ? AppDesign.glowShadow(kGold, blur: 20) : AppDesign.cardShadow,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: EdgeInsets.fromLTRB(18, package.featured ? 28 : 18, 18, 16),
                decoration: BoxDecoration(
                  color: package.featured ? kGold.withValues(alpha: 0.08) : Colors.transparent,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(package.iconEmoji, style: const TextStyle(fontSize: 36)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            package.name,
                            style: GoogleFonts.cairo(
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                              color: kTextPrimary,
                            ),
                            textAlign: TextAlign.start,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            package.priceLabel,
                            style: GoogleFonts.cairo(
                              fontSize: 24,
                              fontWeight: FontWeight.w900,
                              color: kGold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ...package.features.take(4).map(
                          (f) => Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Icon(Icons.check_circle_rounded, color: kGreen, size: 18),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    f,
                                    style: GoogleFonts.cairo(
                                      fontSize: 13,
                                      color: kTextSecondary,
                                      height: 1.35,
                                    ),
                                    textAlign: TextAlign.start,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: onDetails,
                            style: OutlinedButton.styleFrom(
                              foregroundColor: kTextSecondary,
                              side: const BorderSide(color: kDarkBorder),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(AppDesign.radiusButton),
                              ),
                            ),
                            child: Text(
                              app.t('التفاصيل', 'Details'),
                              style: GoogleFonts.cairo(fontWeight: FontWeight.w700),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          flex: 2,
                          child: AppGoldButton(
                            label: app.t('استفسر الآن', 'Inquire now'),
                            icon: Icons.chat_bubble_outline_rounded,
                            onPressed: onSelect,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (package.featured)
          Positioned(
            top: -10,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [kGold, kGoldLight]),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: AppDesign.depthShadow(lift: 8),
                ),
                child: Text(
                  app.t('الأكثر طلباً', 'Most popular'),
                  style: GoogleFonts.cairo(
                    color: kNavy,
                    fontWeight: FontWeight.w900,
                    fontSize: 12,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _PaymentHintCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: AppDesign.cardDecoration(borderColor: kGold.withValues(alpha: 0.3)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            app.t('طرق الدفع', 'Payment methods'),
            style: GoogleFonts.cairo(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: kTextPrimary,
            ),
            textAlign: TextAlign.start,
          ),
          const SizedBox(height: 8),
          ...kPaymentMethods.take(2).map(
                (m) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    children: [
                      PaymentMethodLogo(method: m, size: 30),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          m.label,
                          style: GoogleFonts.cairo(
                            fontSize: 13,
                            color: kGold,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          Text(
            app.t(
              'بعد اختيار الباقة، المكتب يؤكد المبلغ ويضيف دفعة في تبويب «الدفع» داخل التطبيق',
              'After choosing a package, the office confirms the amount and adds a payment in the Payments tab',
            ),
            style: GoogleFonts.cairo(fontSize: 11, color: kTextSecondary, height: 1.4),
            textAlign: TextAlign.start,
          ),
        ],
      ),
    );
  }
}

class _PackageDetailSheet extends StatefulWidget {
  final GoUniPackage package;
  final String studentName;
  final VoidCallback onOpenChat;
  final Future<void> Function() onCall;
  final VoidCallback? onOpenPayments;

  const _PackageDetailSheet({
    required this.package,
    required this.studentName,
    required this.onOpenChat,
    required this.onCall,
    this.onOpenPayments,
  });

  @override
  State<_PackageDetailSheet> createState() => _PackageDetailSheetState();
}

class _PackageDetailSheetState extends State<_PackageDetailSheet> {
  bool _loading = false;

  Future<void> _choosePackage() async {
    setState(() => _loading = true);
    try {
      final result = await PackageInquiryService.instance.selectPackage(
        package: widget.package,
        studentName: widget.studentName,
      );
      if (!mounted) return;
      Navigator.pop(context);

      if (result.paymentId != null && result.amount != null) {
        final pay = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            backgroundColor: kDarkCard,
            title: Text(
              app.t('تم اختيار الباقة', 'Package selected'),
              style: GoogleFonts.cairo(color: kTextPrimary, fontWeight: FontWeight.w800),
            ),
            content: Text(
              app.t(
                'تم إرسال طلبك للمكتب. ادفع ${result.amount} ج.م الآن أو من تبويب الدفع.',
                'Your request was sent. Pay ${result.amount} EGP now or from Payments.',
              ),
              style: GoogleFonts.cairo(color: kTextSecondary),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: Text(app.t('لاحقاً', 'Later'), style: GoogleFonts.cairo(color: kTextSecondary)),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: kGold),
                onPressed: () => Navigator.pop(ctx, true),
                child: Text(app.t('ادفع الآن', 'Pay now'), style: GoogleFonts.cairo(color: kNavy, fontWeight: FontWeight.w800)),
              ),
            ],
          ),
        );
        if (pay == true && mounted) {
          await showPaymentCheckout(
            context,
            paymentId: result.paymentId!,
            paymentData: {
              'amount': result.amount,
              'label': app.t('باقة GoUni — ${widget.package.name}', 'GoUni package — ${widget.package.name}'),
              'status': 'required',
            },
          );
        }
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              app.t('تم إرسال طلبك للمكتب', 'Request sent to the office'),
              style: GoogleFonts.cairo(),
            ),
            backgroundColor: kGreen,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('$e', style: GoogleFonts.cairo()), backgroundColor: kRed),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final package = widget.package;
    return Container(
      margin: const EdgeInsets.only(top: 40),
      decoration: const BoxDecoration(
        color: kDarkCard,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.72,
        minChildSize: 0.45,
        maxChildSize: 0.92,
        builder: (_, scrollCtrl) => ListView(
          controller: scrollCtrl,
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: kDarkBorder,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Text(package.iconEmoji, style: const TextStyle(fontSize: 40)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        package.name,
                        style: GoogleFonts.cairo(
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                          color: kTextPrimary,
                        ),
                      ),
                      Text(
                        package.priceLabel,
                        style: GoogleFonts.cairo(
                          fontSize: 26,
                          fontWeight: FontWeight.w900,
                          color: kGold,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              app.t('مميزات الباقة', 'Package includes'),
              style: GoogleFonts.cairo(fontWeight: FontWeight.w800, color: kTextPrimary),
              textAlign: TextAlign.start,
            ),
            const SizedBox(height: 10),
            ...package.features.map(
              (f) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.check_circle_rounded, color: kGreen, size: 20),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        f,
                        style: GoogleFonts.cairo(fontSize: 14, color: kTextSecondary, height: 1.4),
                        textAlign: TextAlign.start,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: kGold.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: kGold.withValues(alpha: 0.3)),
              ),
              child: Text(
                app.t(GoUniPackages.freeInquiryNoteAr, GoUniPackages.freeInquiryNoteEn),
                style: GoogleFonts.cairo(fontSize: 12, color: kTextSecondary, height: 1.4),
                textAlign: TextAlign.start,
              ),
            ),
            const SizedBox(height: 20),
            AppGoldButton(
              label: app.t('اختر هذه الباقة', 'Choose this package'),
              icon: Icons.check_circle_outline_rounded,
              loading: _loading,
              onPressed: _choosePackage,
            ),
            const SizedBox(height: 10),
            AppGoldButton(
              label: app.t('تواصل عبر الشات', 'Contact via chat'),
              icon: Icons.chat_rounded,
              onPressed: widget.onOpenChat,
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: widget.onCall,
              icon: const Icon(Icons.phone_rounded, color: kGold),
              label: Text(
                app.t('اتصل بالمكتب', 'Call the office'),
                style: GoogleFonts.cairo(color: kGold, fontWeight: FontWeight.w700),
              ),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
                side: BorderSide(color: kGold.withValues(alpha: 0.5)),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppDesign.radiusButton),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

void openPackagesScreen(
  BuildContext context, {
  VoidCallback? onOpenChat,
  VoidCallback? onBrowseUniversities,
  String? studentName,
}) {
  Navigator.push(
    context,
    appSlideRoute(
      PackagesScreen(
        onOpenChat: onOpenChat,
        onBrowseUniversities: onBrowseUniversities,
        studentName: studentName,
      ),
    ),
  );
}
