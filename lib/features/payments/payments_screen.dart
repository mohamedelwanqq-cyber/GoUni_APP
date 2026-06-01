import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/payment_methods.dart';
import '../../shared/widgets/payment_method_logo.dart';
import '../../core/l10n/app_locale.dart';
import '../../core/theme/app_design.dart';
import '../../core/utils/application_link.dart';
import '../../shared/widgets/design_system.dart';
import '../../shared/widgets/help_button.dart';
import 'payment_checkout_sheet.dart';

class PaymentsScreen extends StatefulWidget {
  const PaymentsScreen({super.key});

  @override
  State<PaymentsScreen> createState() => _PaymentsScreenState();
}

class _PaymentsScreenState extends State<PaymentsScreen> {
  Future<void> _addTestPayment() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    try {
      // Check if payment already exists
      final existingPayment = await FirebaseFirestore.instance
          .collection('payments')
          .where('studentId', isEqualTo: uid)
          .where('type', isEqualTo: 'application_service')
          .where('status', isEqualTo: 'required')
          .get();

      if (existingPayment.docs.isNotEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                app.t('يوجد بالفعل بند دفع مطلوب', 'Payment already exists'),
                style: GoogleFonts.cairo(),
              ),
              backgroundColor: kOrange,
            ),
          );
        }
        return;
      }

      // Create a real payment
      await FirebaseFirestore.instance.collection('payments').add({
        'studentId': uid,
        'label': 'رسوم خدمة التقديم',
        'labelAr': 'رسوم خدمة التقديم',
        'labelEn': 'Application service fee',
        'amount': 500,
        'status': 'required',
        'type': 'application_service',
        'createdAt': FieldValue.serverTimestamp(),
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              app.t('تم إضافة بند الدفع بنجاح', 'Payment added successfully'),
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
              app.t('فشل إضافة بند الدفع: $e', 'Failed to add payment: $e'),
              style: GoogleFonts.cairo(),
            ),
            backgroundColor: kRed,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid;

    if (uid == null) {
      return _PaymentsBody(
        errorMessage: app.t('سجّل الدخول لعرض المدفوعات', 'Sign in to view payments'),
      );
    }

    return Container(
      color: kDarkBg,
      child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance
            .collection('applications')
            .where('studentId', isEqualTo: uid)
            .snapshots(),
        builder: (context, appSnap) {
          if (appSnap.connectionState == ConnectionState.waiting) {
            return const AppLoading();
          }
          if (appSnap.hasError) {
            return _PaymentsBody(
              errorMessage: app.t(
                'تعذّر تحميل التقديمات',
                'Failed to load applications',
              ),
            );
          }

          final apps = ApplicationLink.sortApplications(appSnap.data?.docs ?? []);
          final legacyId = ApplicationLink.legacyApplicationId(apps);

          return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: FirebaseFirestore.instance
                .collection('payments')
                .where('studentId', isEqualTo: uid)
                .snapshots(),
            builder: (context, snap) {
              if (snap.connectionState == ConnectionState.waiting) {
                return const AppLoading();
              }
              if (snap.hasError) {
                return _PaymentsBody(
                  errorMessage: app.t(
                    'تعذّر تحميل المدفوعات',
                    'Failed to load payments',
                  ),
                );
              }

              final allPayments = snap.data?.docs ?? [];
              if (allPayments.isEmpty && apps.isEmpty) {
                return _PaymentsBody(
                  emptyTitle: app.t('لا توجد مدفوعات مسجّلة', 'No payments yet'),
                  emptySubtitle: app.t(
                    'سيضيف المكتب بنود الدفع — عندها اضغط «ادفع الآن» واختر فودافون كاش أو إنستاباي',
                    'The office will add payment items — then tap Pay now and choose Vodafone Cash or InstaPay',
                  ),
                );
              }

              final allItems = allPayments.map((d) => d.data()).toList();
              final grandTotal = allItems.fold<int>(
                0,
                (s, p) => s + ((p['amount'] as num?)?.toInt() ?? 0),
              );
              final grandPaid = allItems
                  .where((p) => p['status'] == 'paid')
                  .fold<int>(0, (s, p) => s + ((p['amount'] as num?)?.toInt() ?? 0));
              final grandRemaining = grandTotal - grandPaid;

              final sections = apps.isEmpty
                  ? <_PaymentSection>[
                      _PaymentSection(
                        title: app.t('المدفوعات', 'Payments'),
                        payments: allPayments,
                      ),
                    ]
                  : apps
                      .map(
                        (appDoc) => _PaymentSection(
                          title: ApplicationLink.applicationLabel(appDoc.data()),
                          payments: ApplicationLink.filterPayments(
                            allPayments,
                            appDoc.id,
                            legacyId,
                          ),
                        ),
                      )
                      .toList();

              return CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(
                    child: _headerCard(grandTotal, grandPaid, grandRemaining),
                  ),
                  ...sections.expand((section) {
                    final items = section.payments.map((d) => d.data()).toList();
                    final sectionTotal =
                        items.fold<int>(0, (s, p) => s + ((p['amount'] as num?)?.toInt() ?? 0));
                    final sectionPaid = items
                        .where((p) => p['status'] == 'paid')
                        .fold<int>(0, (s, p) => s + ((p['amount'] as num?)?.toInt() ?? 0));

                    return [
                      SliverToBoxAdapter(
                        child: _sectionHeader(
                          section.title,
                          sectionTotal,
                          sectionPaid,
                        ),
                      ),
                      if (items.isEmpty)
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            child: Text(
                              app.t('لا مدفوعات لهذا التقديم', 'No payments for this application'),
                              style: GoogleFonts.cairo(color: kTextSecondary, fontSize: 13),
                              textAlign: TextAlign.start,
                            ),
                          ),
                        )
                      else
                        SliverList(
                          delegate: SliverChildBuilderDelegate(
                            (context, i) {
                              final doc = section.payments[i];
                              return Padding(
                                padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                                child: StaggerItem(
                                  index: i,
                                  child: PaymentTile(
                                    paymentId: doc.id,
                                    data: doc.data(),
                                  ),
                                ),
                              );
                            },
                            childCount: items.length,
                          ),
                        ),
                      const SliverToBoxAdapter(child: SizedBox(height: 8)),
                    ];
                  }),
                  const SliverToBoxAdapter(child: PaymentMethodsHelpCard()),
                  const SliverToBoxAdapter(child: SizedBox(height: 8)),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: kGold,
                          foregroundColor: kNavy,
                          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 24),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(AppDesign.radiusButton),
                          ),
                        ),
                        icon: const Icon(Icons.add_circle_outline, size: 20),
                        label: Text(
                          app.t('إضافة بند دفع', 'Add payment item'),
                          style: GoogleFonts.cairo(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        onPressed: _addTestPayment,
                      ),
                    ),
                  ),
                  const SliverToBoxAdapter(child: SizedBox(height: 24)),
                ],
              );
            },
          );
        },
      ),
    );
  }

  Widget _headerCard(int total, int paid, int remaining) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: AppDesign.headerGradient,
        borderRadius: BorderRadius.circular(AppDesign.radiusCard),
        boxShadow: AppDesign.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      app.t('المصاريف والدفع', 'Fees & payments'),
                      style: GoogleFonts.cairo(color: Colors.white70, fontSize: 13),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      app.t('إجمالي كل التقديمات', 'Total across all applications'),
                      style: GoogleFonts.cairo(fontSize: 11, color: kTextSecondary),
                    ),
                  ],
                ),
              ),
              const HelpButton(),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '$total ${app.t('ج.م', 'EGP')}',
            style: GoogleFonts.cairo(
              color: kTextPrimary,
              fontSize: 28,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 12),
          AppAnimatedProgress(value: total > 0 ? paid / total : 0),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${app.t('متبقي', 'Remaining')}: $remaining',
                style: GoogleFonts.cairo(color: kOrange, fontSize: 12, fontWeight: FontWeight.w600),
              ),
              Text(
                '${app.t('مدفوع', 'Paid')}: $paid',
                style: GoogleFonts.cairo(color: kGreen, fontSize: 12, fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _sectionHeader(String title, int total, int paid) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      child: Row(
        children: [
          Text(
            '$paid / $total ${app.t('ج.م', 'EGP')}',
            style: GoogleFonts.cairo(fontSize: 11, color: kGold, fontWeight: FontWeight.w700),
          ),
          const Spacer(),
          Expanded(
            child: Text(
              title,
              style: GoogleFonts.cairo(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: kTextPrimary,
              ),
              textAlign: TextAlign.start,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

class _PaymentsBody extends StatelessWidget {
  final String? errorMessage;
  final String? emptyTitle;
  final String? emptySubtitle;

  const _PaymentsBody({
    this.errorMessage,
    this.emptyTitle,
    this.emptySubtitle,
  });

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        if (errorMessage != null)
          SliverFillRemaining(
            hasScrollBody: false,
            child: AppEmptyState(
              icon: Icons.error_outline,
              title: errorMessage!,
              subtitle: app.t(
                'تأكد من اتصال الإنترنت — إن استمرت المشكلة تواصل مع المكتب',
                'Check your connection — contact the office if this continues',
              ),
            ),
          )
        else if (emptyTitle != null)
          SliverFillRemaining(
            hasScrollBody: false,
            child: AppEmptyState(
              icon: Icons.account_balance_wallet_outlined,
              title: emptyTitle!,
              subtitle: emptySubtitle,
            ),
          ),
        const SliverToBoxAdapter(child: PaymentMethodsHelpCard()),
        const SliverToBoxAdapter(child: SizedBox(height: 24)),
      ],
    );
  }
}

/// Shows how to pay even when no payment rows exist yet.
class PaymentMethodsHelpCard extends StatelessWidget {
  const PaymentMethodsHelpCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      padding: const EdgeInsets.all(16),
      decoration: AppDesign.cardDecoration(borderColor: kGold.withValues(alpha: 0.35)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            app.t('كيف تدفع؟', 'How to pay?'),
            style: GoogleFonts.cairo(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: kTextPrimary,
            ),
            textAlign: TextAlign.start,
          ),
          const SizedBox(height: 6),
          Text(
            app.t(
              '١ — يضيف المكتب دفعة بمبلغ محدد\n٢ — تضغط «ادفع الآن» بجانب الدفعة\n٣ — تحوّل المبلغ ثم ترفع الإيصال',
              '1 — The office adds a payment with an amount\n2 — Tap Pay now next to the payment\n3 — Transfer the amount and upload the receipt',
            ),
            style: GoogleFonts.cairo(fontSize: 13, color: kTextSecondary, height: 1.5),
            textAlign: TextAlign.start,
          ),
          const SizedBox(height: 14),
          ...kPaymentMethods.map(
            (method) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      PaymentMethodLogo(method: method, size: 32),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          method.label,
                          style: GoogleFonts.cairo(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: kGold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    method.instructions,
                    style: GoogleFonts.cairo(fontSize: 12, color: kTextSecondary, height: 1.45),
                    textAlign: TextAlign.start,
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

class _PaymentSection {
  final String title;
  final List<QueryDocumentSnapshot<Map<String, dynamic>>> payments;

  _PaymentSection({required this.title, required this.payments});
}

class PaymentTile extends StatelessWidget {
  final String? paymentId;
  final Map<String, dynamic> data;

  const PaymentTile({super.key, this.paymentId, required this.data});

  bool get _canPay {
    if (paymentId == null) return false;
    final s = data['status']?.toString() ?? '';
    return s == 'required' ||
        s == 'upcoming' ||
        s == 'pending' ||
        s == 'unpaid' ||
        s == 'rejected';
  }

  Color _color(String status) {
    switch (status) {
      case 'paid':
        return kGreen;
      case 'required':
      case 'pending':
      case 'unpaid':
        return kOrange;
      case 'rejected':
        return kRed;
      default:
        return kTextSecondary;
    }
  }

  @override
  Widget build(BuildContext context) {
    final status = data['status']?.toString() ?? 'upcoming';
    var color = _color(status);
    final amount = (data['amount'] as num?)?.toInt() ?? 0;

    String label;
    switch (status) {
      case 'paid':
        label = app.t('مدفوع ✓', 'Paid ✓');
        break;
      case 'pending_verification':
        label = app.t('قيد المراجعة', 'Under review');
        color = kOrange;
        break;
      case 'required':
      case 'pending':
      case 'unpaid':
        label = app.t('مطلوب ⏳', 'Required ⏳');
        break;
      case 'rejected':
        label = app.t('مرفوض — أعد الدفع', 'Rejected — pay again');
        color = kRed;
        break;
      default:
        label = app.t('قادم', 'Upcoming');
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: AppDesign.cardDecoration(borderColor: color.withValues(alpha: 0.5)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              AppStatusBadge(label: label, color: color),
              const Spacer(),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    data['label']?.toString() ?? '',
                    style: GoogleFonts.cairo(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: kTextPrimary,
                    ),
                  ),
                  Text(
                    '$amount ${app.t('ج.م', 'EGP')}',
                    style: GoogleFonts.cairo(fontSize: 12, color: kTextSecondary),
                  ),
                ],
              ),
            ],
          ),
          if (_canPay) ...[
            const SizedBox(height: 12),
            AppGoldButton(
              label: app.t('ادفع الآن', 'Pay now'),
              icon: Icons.payment_rounded,
              onPressed: () {
                print('=== Pay Now Button Pressed in PaymentsScreen ===');
                print('Payment ID: $paymentId');
                print('Payment Data: $data');
                print('Can Pay: $_canPay');
                showPaymentCheckout(
                  context,
                  paymentId: paymentId!,
                  paymentData: data,
                );
                print('=== Payment Checkout called ===');
              },
            ),
          ],
        ],
      ),
    );
  }
}
