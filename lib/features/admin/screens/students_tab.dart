import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/constants/app_colors.dart';
import '../../core/l10n/app_locale.dart';
import '../../services/admin_service.dart';
import '../widgets/filter_panel.dart';

class StudentsTab extends StatefulWidget {
  const StudentsTab({super.key});

  @override
  State<StudentsTab> createState() => _StudentsTabState();
}

class _StudentsTabState extends State<StudentsTab> {
  String _searchQuery = '';
  String _statusFilter = 'all';
  String _universityFilter = 'all';
  final ScrollController _scrollController = ScrollController();
  final List<DocumentSnapshot> _allStudents = [];
  List<DocumentSnapshot> _filteredStudents = [];
  bool _loading = false;
  int _currentPage = 1;
  final int _itemsPerPage = 20;

  @override
  void initState() {
    super.initState();
    _loadStudents();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels == _scrollController.position.maxScrollExtent) {
      _loadMoreStudents();
    }
  }

  Future<void> _loadStudents() async {
    setState(() => _loading = true);
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('users')
          .where('role', isEqualTo: 'student')
          .orderBy('createdAt', descending: true)
          .limit(_itemsPerPage)
          .get();
      
      if (mounted) {
        setState(() {
          _allStudents.clear();
          _allStudents.addAll(snapshot.docs);
          _filteredStudents = List.from(_allStudents);
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _loadMoreStudents() async {
    if (_loading) return;
    setState(() => _loading = true);
    try {
      final lastDoc = _allStudents.isNotEmpty ? _allStudents.last : null;
      final snapshot = await FirebaseFirestore.instance
          .collection('users')
          .where('role', isEqualTo: 'student')
          .orderBy('createdAt', descending: true)
          .startAfterDocument(lastDoc!)
          .limit(_itemsPerPage)
          .get();
      
      if (mounted) {
        setState(() {
          _allStudents.addAll(snapshot.docs);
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
    _filteredStudents = _allStudents.where((doc) {
      final data = doc.data() as Map<String, dynamic>;
      final name = (data['name']?.toString() ?? '').toLowerCase();
      final email = (data['email']?.toString() ?? '').toLowerCase();
      final status = data['status']?.toString() ?? 'active';
      
      // Search filter
      if (_searchQuery.isNotEmpty && !name.contains(_searchQuery.toLowerCase()) && !email.contains(_searchQuery.toLowerCase())) {
        return false;
      }
      
      // Status filter
      if (_statusFilter != 'all' && status != _statusFilter) {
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
          statusFilter: _statusFilter,
          onStatusFilterChanged: (value) {
            setState(() {
              _statusFilter = value;
              _applyFilters();
            });
          },
          universityFilter: _universityFilter,
          onUniversityFilterChanged: (value) {
            setState(() {
              _universityFilter = value;
              _applyFilters();
            });
          },
          onReset: () {
            setState(() {
              _searchQuery = '';
              _statusFilter = 'all';
              _universityFilter = 'all';
              _applyFilters();
            });
          },
        ),
        // Student Table
        Expanded(
          child: _buildStudentTable(),
        ),
      ],
    );
  }

  Widget _buildStudentTable() {
    if (_loading && _allStudents.isEmpty) {
      return const Center(child: CircularProgressIndicator(color: kGold));
    }

    if (_filteredStudents.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.person_search, color: kTextSecondary, size: 64),
            const SizedBox(height: 16),
            Text(
              app.t('لا يوجد طلاب', 'No students found'),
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
      itemCount: _filteredStudents.length + (_loading ? 1 : 0),
      itemBuilder: (context, index) {
        if (index == _filteredStudents.length) {
          return const Center(child: CircularProgressIndicator(color: kGold));
        }
        return _StudentRow(doc: _filteredStudents[index]);
      },
    );
  }
}

class _StudentRow extends StatelessWidget {
  final DocumentSnapshot doc;

  const _StudentRow({required this.doc});

  @override
  Widget build(BuildContext context) {
    final data = doc.data() as Map<String, dynamic>;
    final name = data['name']?.toString() ?? 'Unknown';
    final email = data['email']?.toString() ?? '';
    final status = data['status']?.toString() ?? 'active';
    final createdAt = data['createdAt'] as Timestamp?;
    final date = createdAt?.toDate() ?? DateTime.now();

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: kSurface3D,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: kBorder),
      ),
      child: Row(
        children: [
          // Avatar
          CircleAvatar(
            backgroundColor: kGold.withValues(alpha: 0.2),
            child: Text(
              name.isNotEmpty ? name[0].toUpperCase() : '?',
              style: GoogleFonts.cairo(
                fontWeight: FontWeight.w700,
                color: kGold,
              ),
            ),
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
                Text(
                  email,
                  style: GoogleFonts.cairo(
                    fontSize: 12,
                    color: kTextSecondary,
                  ),
                ),
              ],
            ),
          ),
          // Status Badge
          _StatusBadge(status: status),
          const SizedBox(width: 16),
          // Date
          Text(
            '${date.day}/${date.month}/${date.year}',
            style: GoogleFonts.cairo(
              fontSize: 12,
              color: kTextSecondary,
            ),
          ),
          const SizedBox(width: 16),
          // Actions
          Row(
            children: [
              IconButton(
                onPressed: () {
                  // View details
                },
                icon: const Icon(Icons.visibility_outlined, color: kBlue, size: 20),
              ),
              IconButton(
                onPressed: () {
                  // Message
                },
                icon: const Icon(Icons.message_outlined, color: kGreen, size: 20),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final String status;

  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    Color color;
    String label;

    switch (status) {
      case 'active':
        color = kGreen;
        label = app.t('نشط', 'Active');
        break;
      case 'inactive':
        color = kRed;
        label = app.t('غير نشط', 'Inactive');
        break;
      case 'pending':
        color = kOrange;
        label = app.t('قيد المراجعة', 'Pending');
        break;
      default:
        color = kTextSecondary;
        label = status;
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
