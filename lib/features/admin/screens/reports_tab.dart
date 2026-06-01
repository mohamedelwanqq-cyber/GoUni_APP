import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/constants/app_colors.dart';
import '../../core/l10n/app_locale.dart';
import '../../services/admin_analytics_service.dart';

class ReportsTab extends StatefulWidget {
  const ReportsTab({super.key});

  @override
  State<ReportsTab> createState() => _ReportsTabState();
}

class _ReportsTabState extends State<ReportsTab> {
  Map<String, dynamic>? _revenueStats;
  List<Map<String, dynamic>>? _topUniversities;
  double? _conversionRate;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadReports();
  }

  Future<void> _loadReports() async {
    try {
      final revenueStats = await AdminAnalyticsService.instance.getRevenueStats();
      final topUniversities = await AdminAnalyticsService.instance.getTopUniversities();
      final conversionRate = await AdminAnalyticsService.instance.getConversionRate();

      if (mounted) {
        setState(() {
          _revenueStats = revenueStats;
          _topUniversities = topUniversities;
          _conversionRate = conversionRate;
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator(color: kGold));
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Title
          Text(
            app.t('التقارير والتحليلات', 'Reports & Analytics'),
            style: GoogleFonts.cairo(
              fontSize: 28,
              fontWeight: FontWeight.w800,
              color: kTextPrimary,
            ),
          ),
          const SizedBox(height: 24),
          // Revenue Stats
          _RevenueCard(revenueStats: _revenueStats),
          const SizedBox(height: 24),
          // Conversion Rate
          _ConversionRateCard(conversionRate: _conversionRate),
          const SizedBox(height: 24),
          // Top Universities
          _TopUniversitiesCard(universities: _topUniversities),
        ],
      ),
    );
  }
}

class _RevenueCard extends StatelessWidget {
  final Map<String, dynamic>? revenueStats;

  const _RevenueCard({super.key, this.revenueStats});

  @override
  Widget build(BuildContext context) {
    final totalRevenue = revenueStats?['totalRevenue'] ?? 0;
    final monthlyRevenue = revenueStats?['monthlyRevenue'] as Map<String, int>? ?? {};

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: kSurface3D,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: kGold.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: kGold.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.attach_money, color: kGold, size: 24),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      app.t('إجمالي الإيرادات', 'Total Revenue'),
                      style: GoogleFonts.cairo(
                        fontSize: 14,
                        color: kTextSecondary,
                      ),
                    ),
                    Text(
                      '$totalRevenue ${app.t('ج.م', 'EGP')}',
                      style: GoogleFonts.cairo(
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        color: kGold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            app.t('الإيرادات الشهرية', 'Monthly Revenue'),
            style: GoogleFonts.cairo(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: kTextPrimary,
            ),
          ),
          const SizedBox(height: 12),
          if (monthlyRevenue.isEmpty)
            Text(
              app.t('لا توجد بيانات', 'No data available'),
              style: GoogleFonts.cairo(
                fontSize: 14,
                color: kTextSecondary,
              ),
            )
          else
            ...monthlyRevenue.entries.map((entry) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      entry.key,
                      style: GoogleFonts.cairo(
                        fontSize: 14,
                        color: kTextSecondary,
                      ),
                    ),
                    Text(
                      '${entry.value} ${app.t('ج.م', 'EGP')}',
                      style: GoogleFonts.cairo(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: kTextPrimary,
                      ),
                    ),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }
}

class _ConversionRateCard extends StatelessWidget {
  final double? conversionRate;

  const _ConversionRateCard({super.key, this.conversionRate});

  @override
  Widget build(BuildContext context) {
    final rate = conversionRate ?? 0.0;
    final color = rate >= 50 ? kGreen : rate >= 30 ? kOrange : kRed;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: kSurface3D,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(Icons.trending_up, color: color, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  app.t('معدل التحويل', 'Conversion Rate'),
                  style: GoogleFonts.cairo(
                    fontSize: 14,
                    color: kTextSecondary,
                  ),
                ),
                Text(
                  '${rate.toStringAsFixed(1)}%',
                  style: GoogleFonts.cairo(
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    color: color,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TopUniversitiesCard extends StatelessWidget {
  final List<Map<String, dynamic>>? universities;

  const _TopUniversitiesCard({super.key, this.universities});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: kSurface3D,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: kBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: kBlue.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.school, color: kBlue, size: 24),
              ),
              const SizedBox(width: 16),
              Text(
                app.t('أفضل الجامعات', 'Top Universities'),
                style: GoogleFonts.cairo(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: kTextPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          if (universities == null || universities!.isEmpty)
            Text(
              app.t('لا توجد بيانات', 'No data available'),
              style: GoogleFonts.cairo(
                fontSize: 14,
                color: kTextSecondary,
              ),
            )
          else
            ...universities!.asMap().entries.map((entry) {
              final index = entry.key;
              final university = entry.value;
              return _UniversityRankItem(
                rank: index + 1,
                name: university['name'] ?? 'Unknown',
                applications: university['applications'] ?? 0,
              );
            }),
        ],
      ),
    );
  }
}

class _UniversityRankItem extends StatelessWidget {
  final int rank;
  final String name;
  final int applications;

  const _UniversityRankItem({
    super.key,
    required this.rank,
    required this.name,
    required this.applications,
  });

  @override
  Widget build(BuildContext context) {
    Color rankColor;
    if (rank == 1) {
      rankColor = kGold;
    } else if (rank == 2) {
      rankColor = Colors.grey;
    } else if (rank == 3) {
      rankColor = kOrange;
    } else {
      rankColor = kTextSecondary;
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: rankColor.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Center(
              child: Text(
                '$rank',
                style: GoogleFonts.cairo(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: rankColor,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              name,
              style: GoogleFonts.cairo(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: kTextPrimary,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: kBlue.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              '$applications ${app.t('طلب', 'applications')}',
              style: GoogleFonts.cairo(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: kBlue,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
