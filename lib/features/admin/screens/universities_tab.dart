import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/constants/app_colors.dart';
import '../../core/l10n/app_locale.dart';
import '../../services/admin_service.dart';
import '../widgets/filter_panel.dart';

class UniversitiesTab extends StatefulWidget {
  const UniversitiesTab({super.key});

  @override
  State<UniversitiesTab> createState() => _UniversitiesTabState();
}

class _UniversitiesTabState extends State<UniversitiesTab> {
  String _searchQuery = '';
  String _typeFilter = 'all';
  final ScrollController _scrollController = ScrollController();
  final List<DocumentSnapshot> _allUniversities = [];
  List<DocumentSnapshot> _filteredUniversities = [];
  bool _loading = false;
  final int _itemsPerPage = 20;

  @override
  void initState() {
    super.initState();
    _loadUniversities();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels == _scrollController.position.maxScrollExtent) {
      _loadMoreUniversities();
    }
  }

  Future<void> _loadUniversities() async {
    setState(() => _loading = true);
    try {
      final snapshot = await AdminService.instance.getUniversities(limit: _itemsPerPage);
      
      if (mounted) {
        setState(() {
          _allUniversities.clear();
          _allUniversities.addAll(snapshot.docs);
          _filteredUniversities = List.from(_allUniversities);
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _loadMoreUniversities() async {
    if (_loading) return;
    setState(() => _loading = true);
    try {
      final lastDoc = _allUniversities.isNotEmpty ? _allUniversities.last : null;
      final snapshot = await AdminService.instance.getUniversities(limit: _itemsPerPage);
      
      if (mounted) {
        setState(() {
          _allUniversities.addAll(snapshot.docs);
          _applyFilters();
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  void _applyFilters() {
    _filteredUniversities = _allUniversities.where((doc) {
      final data = doc.data() as Map<String, dynamic>;
      final name = (data['nameAr']?.toString() ?? data['name']?.toString() ?? '').toLowerCase();
      final type = data['type']?.toString() ?? 'خاصة';
      
      // Search filter
      if (_searchQuery.isNotEmpty && !name.contains(_searchQuery.toLowerCase())) {
        return false;
      }
      
      // Type filter
      if (_typeFilter != 'all' && type != _typeFilter) {
        return false;
      }
      
      return true;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Filter Panel
        FilterPanel(
          searchQuery: _searchQuery,
          onSearchChanged: (value) {
            setState(() {
              _searchQuery = value;
              _applyFilters();
            });
          },
          statusFilter: _typeFilter,
          onStatusFilterChanged: (value) {
            setState(() {
              _typeFilter = value;
              _applyFilters();
            });
          },
          universityFilter: 'all',
          onUniversityFilterChanged: (value) {},
          onReset: () {
            setState(() {
              _searchQuery = '';
              _typeFilter = 'all';
              _applyFilters();
            });
          },
        ),
        // Universities List
        Expanded(
          child: _buildUniversitiesList(),
        ),
      ],
    );
  }

  Widget _buildUniversitiesList() {
    if (_loading && _allUniversities.isEmpty) {
      return const Center(child: CircularProgressIndicator(color: kGold));
    }

    if (_filteredUniversities.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.school_outlined, color: kTextSecondary, size: 64),
            const SizedBox(height: 16),
            Text(
              app.t('لا توجد جامعات', 'No universities found'),
              style: GoogleFonts.cairo(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: kTextSecondary,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.all(16),
      itemCount: _filteredUniversities.length + (_loading ? 1 : 0),
      itemBuilder: (context, index) {
        if (index == _filteredUniversities.length) {
          return const Center(child: CircularProgressIndicator(color: kGold));
        }
        return _UniversityRow(doc: _filteredUniversities[index]);
      },
    );
  }
}

class _UniversityRow extends StatelessWidget {
  final DocumentSnapshot doc;

  const _UniversityRow({required this.doc});

  @override
  Widget build(BuildContext context) {
    final data = doc.data() as Map<String, dynamic>;
    final name = data['nameAr']?.toString() ?? data['name']?.toString() ?? 'Unknown';
    final city = data['cityAr']?.toString() ?? data['city']?.toString() ?? '';
    final type = data['type']?.toString() ?? 'خاصة';
    final logoUrl = data['logoUrl']?.toString();
    final active = data['active'] as bool? ?? true;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: kSurface3D,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: kBorder),
      ),
      child: Row(
        children: [
          // Logo
          if (logoUrl != null && logoUrl.isNotEmpty)
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.network(
                logoUrl,
                width: 60,
                height: 60,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      color: kGold.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.school, color: kGold),
                  );
                },
              ),
            )
          else
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: kGold.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.school, color: kGold),
            ),
          const SizedBox(width: 16),
          // Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: GoogleFonts.cairo(
                    fontWeight: FontWeight.w700,
                    color: kTextPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(Icons.location_on_outlined, color: kTextSecondary, size: 16),
                    const SizedBox(width: 4),
                    Text(
                      city,
                      style: GoogleFonts.cairo(
                        fontSize: 12,
                        color: kTextSecondary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                _TypeBadge(type: type),
              ],
            ),
          ),
          // Active Status
          Icon(
            active ? Icons.check_circle : Icons.cancel,
            color: active ? kGreen : kRed,
            size: 24,
          ),
          const SizedBox(width: 16),
          // Actions
          IconButton(
            onPressed: () {
              // Edit
            },
            icon: const Icon(Icons.edit_outlined, color: kBlue, size: 20),
          ),
        ],
      ),
    );
  }
}

class _TypeBadge extends StatelessWidget {
  final String type;

  const _TypeBadge({required this.type});

  @override
  Widget build(BuildContext context) {
    Color color;
    String label;

    switch (type) {
      case 'خاصة':
        color = kBlue;
        label = app.t('خاصة', 'Private');
        break;
      case 'أهلية':
        color = kGreen;
        label = app.t('أهلية', 'National');
        break;
      case 'دولية':
        color = kPurple;
        label = app.t('دولية', 'International');
        break;
      default:
        color = kTextSecondary;
        label = type;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: GoogleFonts.cairo(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
}
