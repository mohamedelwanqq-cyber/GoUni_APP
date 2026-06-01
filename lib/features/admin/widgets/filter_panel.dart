import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/constants/app_colors.dart';
import '../../core/l10n/app_locale.dart';

class FilterPanel extends StatelessWidget {
  final String searchQuery;
  final ValueChanged<String> onSearchChanged;
  final String statusFilter;
  final ValueChanged<String> onStatusFilterChanged;
  final String universityFilter;
  final ValueChanged<String> onUniversityFilterChanged;
  final VoidCallback onReset;

  const FilterPanel({
    super.key,
    required this.searchQuery,
    required this.onSearchChanged,
    required this.statusFilter,
    required this.onStatusFilterChanged,
    required this.universityFilter,
    required this.onUniversityFilterChanged,
    required this.onReset,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: kSurface3D,
        border: Border(
          bottom: BorderSide(color: kBorder, width: 1),
        ),
      ),
      child: Wrap(
        spacing: 12,
        runSpacing: 12,
        children: [
          // Search Box
          Container(
            width: 300,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: kElevated,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: kBorder),
            ),
            child: Row(
              children: [
                const Icon(Icons.search, color: kTextSecondary, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    onChanged: onSearchChanged,
                    decoration: InputDecoration(
                      hintText: app.t('بحث بالاسم أو البريد...', 'Search by name or email...'),
                      hintStyle: GoogleFonts.cairo(
                        fontSize: 14,
                        color: kTextSecondary,
                      ),
                      border: InputBorder.none,
                    ),
                    style: GoogleFonts.cairo(
                      fontSize: 14,
                      color: kTextPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Status Filter
          _FilterDropdown(
            label: app.t('الحالة', 'Status'),
            value: statusFilter,
            options: [
              DropdownMenuItem(value: 'all', child: Text(app.t('الكل', 'All'))),
              DropdownMenuItem(value: 'active', child: Text(app.t('نشط', 'Active'))),
              DropdownMenuItem(value: 'inactive', child: Text(app.t('غير نشط', 'Inactive'))),
              DropdownMenuItem(value: 'pending', child: Text(app.t('قيد المراجعة', 'Pending'))),
            ],
            onChanged: onStatusFilterChanged,
          ),
          // University Filter
          _FilterDropdown(
            label: app.t('الجامعة', 'University'),
            value: universityFilter,
            options: [
              DropdownMenuItem(value: 'all', child: Text(app.t('الكل', 'All'))),
              DropdownMenuItem(value: 'cairo', child: Text(app.t('القاهرة', 'Cairo'))),
              DropdownMenuItem(value: 'alex', child: Text(app.t('الإسكندرية', 'Alexandria'))),
              DropdownMenuItem(value: 'giza', child: Text(app.t('الجيزة', 'Giza'))),
            ],
            onChanged: onUniversityFilterChanged,
          ),
          // Reset Button
          OutlinedButton.icon(
            onPressed: onReset,
            icon: const Icon(Icons.refresh, color: kTextSecondary, size: 18),
            label: Text(
              app.t('إعادة تعيين', 'Reset'),
              style: GoogleFonts.cairo(color: kTextSecondary),
            ),
            style: OutlinedButton.styleFrom(
              side: BorderSide(color: kBorder),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterDropdown extends StatelessWidget {
  final String label;
  final String value;
  final List<DropdownMenuItem<String>> options;
  final ValueChanged<String> onChanged;

  const _FilterDropdown({
    super.key,
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.cairo(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: kTextSecondary,
          ),
        ),
        const SizedBox(height: 4),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: kElevated,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: kBorder),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: value,
              onChanged: onChanged,
              items: options,
              style: GoogleFonts.cairo(
                fontSize: 14,
                color: kTextPrimary,
              ),
              dropdownColor: kSurface3D,
              icon: const Icon(Icons.arrow_drop_down, color: kTextSecondary),
              isDense: true,
            ),
          ),
        ),
      ],
    );
  }
}
