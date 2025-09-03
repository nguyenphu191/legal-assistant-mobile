import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/documents_provider.dart';
import '../../models/document_model.dart';
import '../../core/theme/app_colors.dart';
import '../../core/constants/app_constants.dart';

class FilterBottomSheet extends StatefulWidget {
  const FilterBottomSheet({super.key});

  @override
  State<FilterBottomSheet> createState() => _FilterBottomSheetState();
}

class _FilterBottomSheetState extends State<FilterBottomSheet> {
  late SearchFiltersModel _filters;
  DateTime? _tempDateFrom;
  DateTime? _tempDateTo;

  @override
  void initState() {
    super.initState();
    _filters = context.read<DocumentsProvider>().filters;
    _tempDateFrom = _filters.dateFrom;
    _tempDateTo = _filters.dateTo;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.75,
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // Header
          _buildHeader(),

          const SizedBox(height: 16),

          // Filters content
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Category filter
                  _buildCategoryFilter(),

                  const SizedBox(height: 24),

                  // Document type filter
                  _buildDocumentTypeFilter(),

                  const SizedBox(height: 24),

                  // Status filter
                  _buildStatusFilter(),

                  const SizedBox(height: 24),

                  // Date range filter
                  _buildDateRangeFilter(),

                  const SizedBox(height: 24),

                  // Agency filter
                  _buildAgencyFilter(),
                ],
              ),
            ),
          ),

          // Action buttons
          _buildActionButtons(),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Text(
          'Bộ lọc tìm kiếm',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const Spacer(),
        TextButton(
          onPressed: _clearAllFilters,
          child: const Text('Xóa tất cả'),
        ),
        IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.pop(context),
        ),
      ],
    );
  }

  Widget _buildCategoryFilter() {
    return Consumer<DocumentsProvider>(
      builder: (context, provider, child) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Danh mục',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: provider.categories.map((category) {
                final isSelected = _filters.category == category.id;

                return FilterChip(
                  label: Text(category.name),
                  selected: isSelected,
                  onSelected: (selected) {
                    setState(() {
                      _filters = _filters.copyWith(
                        category: selected ? category.id : null,
                      );
                    });
                  },
                  selectedColor: AppColors.primaryContainer,
                  backgroundColor: AppColors.surfaceVariant,
                  labelStyle: TextStyle(
                    color: isSelected
                        ? AppColors.onPrimaryContainer
                        : AppColors.onSurfaceVariant,
                  ),
                );
              }).toList(),
            ),
          ],
        );
      },
    );
  }

  Widget _buildDocumentTypeFilter() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Loại văn bản',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: AppConstants.documentTypes.map((type) {
            final isSelected = _filters.type == type;

            return FilterChip(
              label: Text(type),
              selected: isSelected,
              onSelected: (selected) {
                setState(() {
                  _filters = _filters.copyWith(
                    type: selected ? type : null,
                  );
                });
              },
              selectedColor: AppColors.primaryContainer,
              backgroundColor: AppColors.surfaceVariant,
              labelStyle: TextStyle(
                color: isSelected
                    ? AppColors.onPrimaryContainer
                    : AppColors.onSurfaceVariant,
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildStatusFilter() {
    final statuses = ['active', 'expired', 'draft'];
    final statusLabels = {
      'active': 'Còn hiệu lực',
      'expired': 'Hết hiệu lực',
      'draft': 'Bản thảo',
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Trạng thái',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: statuses.map((status) {
            final isSelected = _filters.status == status;

            return FilterChip(
              label: Text(statusLabels[status]!),
              selected: isSelected,
              onSelected: (selected) {
                setState(() {
                  _filters = _filters.copyWith(
                    status: selected ? status : null,
                  );
                });
              },
              selectedColor: AppColors.primaryContainer,
              backgroundColor: AppColors.surfaceVariant,
              labelStyle: TextStyle(
                color: isSelected
                    ? AppColors.onPrimaryContainer
                    : AppColors.onSurfaceVariant,
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildDateRangeFilter() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Thời gian ban hành',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
        ),

        const SizedBox(height: 12),

        Row(
          children: [
            // From date
            Expanded(
              child: _buildDatePicker(
                label: 'Từ ngày',
                date: _tempDateFrom,
                onDateSelected: (date) {
                  setState(() {
                    _tempDateFrom = date;
                    _filters = _filters.copyWith(dateFrom: date);
                  });
                },
              ),
            ),

            const SizedBox(width: 12),

            // To date
            Expanded(
              child: _buildDatePicker(
                label: 'Đến ngày',
                date: _tempDateTo,
                onDateSelected: (date) {
                  setState(() {
                    _tempDateTo = date;
                    _filters = _filters.copyWith(dateTo: date);
                  });
                },
              ),
            ),
          ],
        ),

        // Quick date presets
        const SizedBox(height: 12),

        Wrap(
          spacing: 8,
          children: [
            _buildDatePreset('7 ngày qua', 7),
            _buildDatePreset('30 ngày qua', 30),
            _buildDatePreset('6 tháng qua', 180),
            _buildDatePreset('1 năm qua', 365),
          ],
        ),
      ],
    );
  }

  Widget _buildDatePicker({
    required String label,
    required DateTime? date,
    required Function(DateTime?) onDateSelected,
  }) {
    return InkWell(
      onTap: () => _selectDate(onDateSelected),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.outline),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.onSurfaceVariant,
                  ),
            ),
            const SizedBox(height: 4),
            Text(
              date != null
                  ? '${date.day}/${date.month}/${date.year}'
                  : 'Chọn ngày',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: date != null
                        ? AppColors.onSurface
                        : AppColors.onSurfaceVariant,
                  ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDatePreset(String label, int days) {
    return GestureDetector(
      onTap: () => _selectDatePreset(days),
      child: Chip(
        label: Text(label),
        backgroundColor: AppColors.surfaceVariant,
        labelStyle: const TextStyle(fontSize: 12),
      ),
    );
  }

  Widget _buildAgencyFilter() {
    final agencies = [
      'Quốc hội',
      'Chính phủ',
      'Bộ Tư pháp',
      'Bộ Tài chính',
      'Bộ Lao động - Thương binh và Xã hội',
      'Bộ Công an',
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Cơ quan ban hành',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: agencies.map((agency) {
            final isSelected = _filters.agency == agency;

            return FilterChip(
              label: Text(agency),
              selected: isSelected,
              onSelected: (selected) {
                setState(() {
                  _filters = _filters.copyWith(
                    agency: selected ? agency : null,
                  );
                });
              },
              selectedColor: AppColors.primaryContainer,
              backgroundColor: AppColors.surfaceVariant,
              labelStyle: TextStyle(
                color: isSelected
                    ? AppColors.onPrimaryContainer
                    : AppColors.onSurfaceVariant,
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildActionButtons() {
    return Container(
      padding: const EdgeInsets.only(top: 16),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Hủy'),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: ElevatedButton(
              onPressed: _applyFilters,
              child: const Text('Áp dụng'),
            ),
          ),
        ],
      ),
    );
  }

  // Event handlers
  void _selectDate(Function(DateTime?) onDateSelected) async {
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );

    if (date != null) {
      onDateSelected(date);
    }
  }

  void _selectDatePreset(int days) {
    final now = DateTime.now();
    final fromDate = now.subtract(Duration(days: days));

    setState(() {
      _tempDateFrom = fromDate;
      _tempDateTo = now;
      _filters = _filters.copyWith(
        dateFrom: fromDate,
        dateTo: now,
      );
    });
  }

  void _clearAllFilters() {
    setState(() {
      _filters = const SearchFiltersModel();
      _tempDateFrom = null;
      _tempDateTo = null;
    });
  }

  void _applyFilters() {
    context.read<DocumentsProvider>().updateFilters(_filters);
    Navigator.pop(context);
  }
}
