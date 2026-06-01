import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/constants/app_colors.dart';
import '../../core/l10n/app_locale.dart';
import '../../core/l10n/localized_field.dart';
import '../../core/navigation/app_page_route.dart';
import '../../core/theme/app_design.dart';
import '../../services/university_service.dart';
import '../../shared/widgets/design_system.dart';
import '../../shared/widgets/go_uni_app_bar.dart';
import '../../shared/widgets/uni_network_image.dart';
import '../../shared/widgets/help_button.dart';
import 'uni_detail_screen.dart';

class UniversitiesScreen extends StatefulWidget {
  final Map<String, dynamic>? userData;
  /// Firestore type key: `خاصة` | `أهلية` | `دولية`, or null for all.
  final String? initialFilter;
  final String? initialSearch;

  const UniversitiesScreen({
    super.key,
    this.userData,
    this.initialFilter,
    this.initialSearch,
  });

  @override
  State<UniversitiesScreen> createState() => _UniversitiesScreenState();
}

class _UniversitiesScreenState extends State<UniversitiesScreen>
    with SingleTickerProviderStateMixin {
  late final TextEditingController _searchCtrl;
  String _search = '';
  String _filter = 'all';
  bool _scoreFilterOn = false;
  final _scoreCtrl = TextEditingController();
  late TabController _tabCtrl;
  late final VoidCallback _onAppChanged;

  static const _filters = ['all', 'خاصة', 'أهلية', 'دولية'];

  @override
  void initState() {
    super.initState();
    final initialQ = widget.initialSearch?.trim() ?? '';
    _search = initialQ;
    _searchCtrl = TextEditingController(text: initialQ);
    final filter = widget.initialFilter;
    if (filter != null && _filters.contains(filter)) {
      _filter = filter;
    }
    final tabIndex = _filters.indexOf(_filter);
    _tabCtrl = TabController(length: 4, vsync: this, initialIndex: tabIndex < 0 ? 0 : tabIndex);
    final profileScore = widget.userData?['highSchoolScore'];
    if (profileScore != null) {
      _scoreCtrl.text = profileScore.toString();
    }
    _onAppChanged = () {
      if (mounted) setState(() {});
    };
    app.addListener(_onAppChanged);
  }

  @override
  void dispose() {
    app.removeListener(_onAppChanged);
    _tabCtrl.dispose();
    _searchCtrl.dispose();
    _scoreCtrl.dispose();
    super.dispose();
  }

  bool _matchesScore(Map<String, dynamic> data) {
    if (!_scoreFilterOn) return true;
    final entered = int.tryParse(_scoreCtrl.text.trim());
    if (entered == null) return true;
    final min = UniversityService.lowestMajorMinScore(data);
    if (min == null) return true;
    return min <= entered;
  }

  @override
  Widget build(BuildContext context) {
    final pushed = Navigator.canPop(context);
    final content = Material(
      color: kDarkBg,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(16, pushed ? 4 : 12, 16, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (!pushed)
                  Text(
                    app.t('دليل الجامعات', 'Universities'),
                    style: GoogleFonts.cairo(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: kTextPrimary,
                    ),
                  ),
                if (!pushed) const SizedBox(height: 4),
                Text(
                  app.t(
                    'خاصة · أهلية · دولية — قارن المصاريف والتخصصات',
                    'Private · National · International — compare fees & majors',
                  ),
                  style: GoogleFonts.cairo(fontSize: 12, color: kTextSecondary),
                  textAlign: TextAlign.start,
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _searchCtrl,
                  textAlign: TextAlign.start,
                  onChanged: (v) => setState(() => _search = v),
                  style: GoogleFonts.cairo(color: kTextPrimary),
                  decoration: InputDecoration(
                    hintText: app.t('ابحث بالاسم أو المدينة...', 'Search name or city...'),
                    hintStyle: GoogleFonts.cairo(color: kTextSecondary, fontSize: 13),
                    prefixIcon: const Icon(Icons.search_rounded, color: kGold, size: 22),
                    filled: true,
                    fillColor: kDarkCard,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppDesign.radiusButton),
                      borderSide: const BorderSide(color: kDarkBorder),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppDesign.radiusButton),
                      borderSide: const BorderSide(color: kDarkBorder),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        app.t(
                          'جامعات تناسب مجموعي (${_scoreCtrl.text.isEmpty ? '—' : _scoreCtrl.text}%)',
                          'Universities matching my score',
                        ),
                        textAlign: TextAlign.start,
                        style: GoogleFonts.cairo(fontSize: 12, color: kTextSecondary),
                      ),
                    ),
                    Switch(
                      value: _scoreFilterOn,
                      onChanged: (v) => setState(() => _scoreFilterOn = v),
                      activeColor: kGold,
                    ),
                  ],
                ),
                if (_scoreFilterOn)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: TextField(
                      controller: _scoreCtrl,
                      keyboardType: TextInputType.number,
                      textAlign: TextAlign.start,
                      onChanged: (_) => setState(() {}),
                      style: GoogleFonts.cairo(color: kTextPrimary),
                      decoration: InputDecoration(
                        hintText: app.t('أدخل مجموعك %', 'Enter your score %'),
                        hintStyle: GoogleFonts.cairo(color: kTextSecondary),
                        filled: true,
                        fillColor: kDarkCard,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AppDesign.radiusButton),
                          borderSide: const BorderSide(color: kDarkBorder),
                        ),
                      ),
                    ),
                  ),
                StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                  stream: FirebaseFirestore.instance
                      .collection('universities')
                      .where('active', isEqualTo: true)
                      .snapshots(),
                  builder: (context, typeSnap) {
                    final docs = typeSnap.data?.docs ?? [];
                    int countFor(String type) =>
                        docs.where((d) => d.data()['type']?.toString() == type).length;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text(
                        app.t(
                          'خاصة: ${countFor('خاصة')} · أهلية: ${countFor('أهلية')} · دولية: ${countFor('دولية')}',
                          'Private: ${countFor('خاصة')} · National: ${countFor('أهلية')} · International: ${countFor('دولية')}',
                        ),
                        style: GoogleFonts.cairo(fontSize: 11, color: kGold, fontWeight: FontWeight.w700),
                        textAlign: TextAlign.start,
                      ),
                    );
                  },
                ),
                TabBar(
                  controller: _tabCtrl,
                  labelColor: kGold,
                  unselectedLabelColor: kTextSecondary,
                  indicatorColor: kGold,
                  onTap: (i) => setState(() => _filter = _filters[i]),
                  tabs: [
                    Tab(text: app.t('الكل', 'All')),
                    Tab(text: app.t('خاصة', 'Private')),
                    Tab(text: app.t('أهلية', 'National')),
                    Tab(text: app.t('دولية', 'International')),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: FirebaseFirestore.instance
                  .collection('universities')
                  .where('active', isEqualTo: true)
                  .snapshots(),
              builder: (context, snap) {
                if (snap.connectionState == ConnectionState.waiting) {
                  return const AppLoading();
                }
                if (snap.hasError) {
                  return AppEmptyState(
                    icon: Icons.error_outline,
                    title: app.t('تعذّر تحميل الجامعات', 'Failed to load'),
                  );
                }
                final unis = (snap.data?.docs ?? []).where((d) {
                  final data = d.data();
                  final blob = L10n.searchBlob(data, [
                    'name', 'nameAr', 'nameEn', 'city', 'cityAr', 'cityEn',
                  ]);
                  final q = _search.toLowerCase();
                  final matchSearch = q.isEmpty || blob.contains(q);
                  final type = data['type']?.toString() ?? '';
                  final matchFilter = _filter == 'all' || type == _filter;
                  return matchSearch && matchFilter && _matchesScore(data);
                }).toList();

                if (unis.isEmpty) {
                  return AppEmptyState(
                    icon: Icons.school_outlined,
                    title: app.t('لا توجد جامعات مطابقة', 'No matching universities'),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: unis.length,
                  itemBuilder: (_, i) {
                    final doc = unis[i];
                    final data = doc.data();
                    return StaggerItem(
                      index: i,
                      child: _UniCard(
                        data: data,
                        onTap: () => Navigator.push(
                          context,
                          appSlideRoute(UniDetailScreen(data: data, docId: doc.id)),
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

    if (pushed) {
      return Scaffold(
        backgroundColor: kDarkBg,
        appBar: GoUniAppBar(
          title: app.t('دليل الجامعات', 'Universities'),
          actions: const [
            HelpButton(),
          ],
        ),
        body: content,
      );
    }
    return content;
  }
}

class _UniCard extends StatelessWidget {
  final Map<String, dynamic> data;
  final VoidCallback onTap;

  const _UniCard({required this.data, required this.onTap});

  String _typeLabel(String type) => L10n.universityTypeLabel(type);

  Color _typeColor(String type) {
    switch (type) {
      case 'دولية':
        return Colors.lightBlueAccent;
      case 'أهلية':
        return kGreen;
      case 'خاصة':
      default:
        return kGold;
    }
  }

  @override
  Widget build(BuildContext context) {
    final type = data['type']?.toString() ?? 'خاصة';
    final collegeCount = (data['majors'] as List?)?.length ?? 0;
    final imageUrl = normalizeImageUrl(data['logoUrl']) ?? normalizeImageUrl(data['coverUrl']);
    final emoji = data['emoji']?.toString() ?? '🏛️';

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: kDarkCard,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: kHighlight.withValues(alpha: 0.2), width: 1.5),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Icon(Icons.chevron_left_rounded, color: kTextSecondary, size: 22),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    L10n.universityName(data),
                    textAlign: TextAlign.start,
                    style: GoogleFonts.cairo(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: kTextPrimary,
                    ),
                  ),
                  if (L10n.universityCity(data).isNotEmpty)
                    Text(
                      L10n.universityCity(data),
                      textAlign: TextAlign.start,
                      style: GoogleFonts.cairo(fontSize: 13, color: kTextSecondary),
                    ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _UniInfoBox(
                          label: app.t('عدد الكليات', 'Colleges'),
                          value: '$collegeCount',
                          valueColor: kHighlight,
                          borderColor: kHighlight.withValues(alpha: 0.5),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _UniInfoBox(
                          label: app.t('نوع الجامعة', 'Type'),
                          value: _typeLabel(type),
                          valueColor: _typeColor(type),
                          borderColor: _typeColor(type).withValues(alpha: 0.55),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: imageUrl != null
                  ? UniNetworkImage(
                      url: imageUrl,
                      width: 80,
                      height: 80,
                      fit: BoxFit.cover,
                      placeholder: _imagePlaceholder(emoji),
                    )
                  : _imagePlaceholder(emoji),
            ),
          ],
        ),
      ),
    );
  }

  Widget _imagePlaceholder(String emoji) {
    return Container(
      width: 80,
      height: 80,
      color: kDarkBg,
      alignment: Alignment.center,
      child: Text(emoji, style: const TextStyle(fontSize: 36)),
    );
  }
}

class _UniInfoBox extends StatelessWidget {
  final String label;
  final String value;
  final Color valueColor;
  final Color borderColor;

  const _UniInfoBox({
    required this.label,
    required this.value,
    required this.valueColor,
    required this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      decoration: BoxDecoration(
        color: kDarkBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor, width: 2),
      ),
      child: Column(
        children: [
          Text(
            label,
            textAlign: TextAlign.center,
            style: GoogleFonts.cairo(fontSize: 11, color: kTextSecondary, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              textAlign: TextAlign.center,
              style: GoogleFonts.cairo(
                fontSize: 22,
                fontWeight: FontWeight.w900,
                color: valueColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
