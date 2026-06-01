import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/constants/app_colors.dart';
import '../../core/l10n/app_locale.dart';
import '../../core/l10n/localized_field.dart';
import '../../core/navigation/app_page_route.dart';
import '../../services/university_service.dart';
import '../../shared/widgets/cyber_ui.dart';
import '../../shared/widgets/design_system.dart';
import '../../shared/widgets/go_uni_app_bar.dart';
import '../universities/uni_detail_screen.dart';

/// حاسبة الأهلية حسب مجموع الثانوية.
class EligibilityScreen extends StatefulWidget {
  final Map<String, dynamic>? userData;

  const EligibilityScreen({super.key, this.userData});

  @override
  State<EligibilityScreen> createState() => _EligibilityScreenState();
}

class _EligibilityScreenState extends State<EligibilityScreen> {
  final _scoreCtrl = TextEditingController();
  int? _score;

  @override
  void initState() {
    super.initState();
    final p = widget.userData?['highSchoolScore'];
    if (p != null) {
      _scoreCtrl.text = p.toString();
      _score = p is int ? p : int.tryParse(p.toString());
    }
  }

  @override
  void dispose() {
    _scoreCtrl.dispose();
    super.dispose();
  }

  bool _matches(Map<String, dynamic> uni, int score) {
    final min = UniversityService.lowestMajorMinScore(uni);
    if (min == null) return true;
    return score >= min;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kDarkBg,
      appBar: GoUniAppBar(title: app.t('حاسبة الأهلية', 'Eligibility calculator')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    app.t('أدخل مجموعك في الثانوية', 'Enter your high school score'),
                    style: GoogleFonts.cairo(fontWeight: FontWeight.w800, color: kTextPrimary),
                    textAlign: TextAlign.start,
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _scoreCtrl,
                    keyboardType: TextInputType.number,
                    textAlign: TextAlign.center,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(3),
                    ],
                    style: GoogleFonts.cairo(fontSize: 28, fontWeight: FontWeight.w800, color: kGold),
                    decoration: InputDecoration(
                      suffixText: '%',
                      filled: true,
                      fillColor: kDarkBg,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    onSubmitted: (v) => setState(() => _score = int.tryParse(v)),
                  ),
                  const SizedBox(height: 12),
                  AppGoldButton(
                    label: app.t('اعرض الجامعات المناسبة', 'Show matching universities'),
                    icon: Icons.search_rounded,
                    onPressed: () => setState(() => _score = int.tryParse(_scoreCtrl.text.trim())),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: _score == null
                ? AppEmptyState(
                    icon: Icons.calculate_outlined,
                    title: app.t('أدخل مجموعك أولاً', 'Enter your score first'),
                  )
                : StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                    stream: FirebaseFirestore.instance
                        .collection('universities')
                        .where('active', isEqualTo: true)
                        .snapshots(),
                    builder: (context, snap) {
                      if (snap.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator(color: kGold));
                      }
                      final all = snap.data?.docs ?? [];
                      final matched = all.where((d) => _matches(d.data(), _score!)).toList();
                      if (matched.isEmpty) {
                        return AppEmptyState(
                          icon: Icons.school_outlined,
                          title: app.t('لا توجد جامعات مطابقة حالياً', 'No matching universities'),
                          subtitle: app.t('جرّب مجموعاً أقل أو تواصل مع المكتب', 'Try a lower score or contact the office'),
                        );
                      }
                      return ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                        itemCount: matched.length,
                        itemBuilder: (_, i) {
                          final doc = matched[i];
                          final data = doc.data();
                          final min = UniversityService.lowestMajorMinScore(data);
                          return GestureDetector(
                            onTap: () => Navigator.push(
                              context,
                              appSlideRoute(UniDetailScreen(data: data, docId: doc.id)),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: GlassCard(
                              child: Row(
                                children: [
                                  const Icon(Icons.chevron_left, color: kTextSecondary),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          L10n.universityName(data),
                                          style: GoogleFonts.cairo(
                                            fontWeight: FontWeight.w800,
                                            color: kTextPrimary,
                                          ),
                                        ),
                                        Text(
                                          '${app.t('حد أدنى', 'Min')}: ${min ?? "—"}%',
                                          style: GoogleFonts.cairo(fontSize: 12, color: kGreen),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Text(data['emoji']?.toString() ?? '🏛️', style: const TextStyle(fontSize: 28)),
                                ],
                              ),
                            ),
                            ),
                          );
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
