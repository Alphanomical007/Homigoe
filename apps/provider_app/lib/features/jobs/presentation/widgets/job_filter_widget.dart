import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Models for job filtering
class JobFilter {
  final List<String>? statusFilter; // active, completed, pending, cancelled
  final DateTime? startDate;
  final DateTime? endDate;
  final double? minEarnings;
  final double? maxEarnings;
  final String? searchQuery;
  final String? sortBy; // date, earnings, rating

  JobFilter({
    this.statusFilter,
    this.startDate,
    this.endDate,
    this.minEarnings,
    this.maxEarnings,
    this.searchQuery,
    this.sortBy = 'date',
  });

  JobFilter copyWith({
    List<String>? statusFilter,
    DateTime? startDate,
    DateTime? endDate,
    double? minEarnings,
    double? maxEarnings,
    String? searchQuery,
    String? sortBy,
  }) {
    return JobFilter(
      statusFilter: statusFilter ?? this.statusFilter,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      minEarnings: minEarnings ?? this.minEarnings,
      maxEarnings: maxEarnings ?? this.maxEarnings,
      searchQuery: searchQuery ?? this.searchQuery,
      sortBy: sortBy ?? this.sortBy,
    );
  }
}

/// Riverpod state management for job filters
final jobFilterProvider = StateProvider<JobFilter>((ref) {
  return JobFilter();
});

/// Provider for filtered jobs list
final filteredJobsProvider = Provider((ref) {
  // This will be implemented with actual job list filtering logic
  // For now, return empty list as placeholder
  return <dynamic>[];
});

/// Widget for job status filter
class JobStatusFilterWidget extends ConsumerWidget {
  final Function(List<String>) onStatusSelected;

  const JobStatusFilterWidget({
    super.key,
    required this.onStatusSelected,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filter = ref.watch(jobFilterProvider);
    final selectedStatuses = filter.statusFilter ?? [];

    const statuses = ['Active', 'Completed', 'Pending', 'Cancelled'];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: statuses.map((status) {
          final isSelected =
              selectedStatuses.contains(status.toLowerCase());

          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: FilterChip(
              label: Text(status),
              selected: isSelected,
              onSelected: (selected) {
                final updatedStatuses = List<String>.from(selectedStatuses);
                if (selected) {
                  updatedStatuses.add(status.toLowerCase());
                } else {
                  updatedStatuses.remove(status.toLowerCase());
                }
                onStatusSelected(updatedStatuses);
                ref
                    .read(jobFilterProvider.notifier)
                    .state = filter.copyWith(statusFilter: updatedStatuses);
              },
            ),
          );
        }).toList(),
      ),
    );
  }
}

/// Widget for date range filter
class DateRangeFilterWidget extends ConsumerWidget {
  final Function(DateTime?, DateTime?) onDateRangeSelected;

  const DateRangeFilterWidget({
    super.key,
    required this.onDateRangeSelected,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filter = ref.watch(jobFilterProvider);

    return Row(
      children: [
        Expanded(
          child: GestureDetector(
            onTap: () async {
              final date = await showDatePicker(
                context: context,
                initialDate: filter.startDate ?? DateTime.now(),
                firstDate: DateTime.now().subtract(const Duration(days: 365)),
                lastDate: DateTime.now(),
              );
              if (date != null) {
                onDateRangeSelected(date, filter.endDate);
                ref.read(jobFilterProvider.notifier).state =
                    filter.copyWith(startDate: date);
              }
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey[300]!),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  const Icon(Icons.calendar_today, size: 16),
                  const SizedBox(width: 8),
                  Text(
                    filter.startDate != null
                        ? filter.startDate.toString().split(' ')[0]
                        : 'From Date',
                    style: TextStyle(
                      color: filter.startDate != null
                          ? Colors.black
                          : Colors.grey,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: GestureDetector(
            onTap: () async {
              final date = await showDatePicker(
                context: context,
                initialDate: filter.endDate ?? DateTime.now(),
                firstDate: filter.startDate ?? DateTime.now().subtract(const Duration(days: 365)),
                lastDate: DateTime.now(),
              );
              if (date != null) {
                onDateRangeSelected(filter.startDate, date);
                ref.read(jobFilterProvider.notifier).state =
                    filter.copyWith(endDate: date);
              }
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey[300]!),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  const Icon(Icons.calendar_today, size: 16),
                  const SizedBox(width: 8),
                  Text(
                    filter.endDate != null
                        ? filter.endDate.toString().split(' ')[0]
                        : 'To Date',
                    style: TextStyle(
                      color: filter.endDate != null
                          ? Colors.black
                          : Colors.grey,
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

/// Widget for earnings range filter
class EarningsRangeFilterWidget extends ConsumerWidget {
  final Function(double?, double?) onEarningsRangeSelected;

  const EarningsRangeFilterWidget({
    super.key,
    required this.onEarningsRangeSelected,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filter = ref.watch(jobFilterProvider);
    final minEarnings = filter.minEarnings ?? 0;
    final maxEarnings = filter.maxEarnings ?? 10000;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Earnings Range',
              style: Theme.of(context).textTheme.labelLarge,
            ),
            Text(
              '₹${minEarnings.toStringAsFixed(0)} - ₹${maxEarnings.toStringAsFixed(0)}',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        const SizedBox(height: 8),
        RangeSlider(
          values: RangeValues(minEarnings, maxEarnings),
          min: 0,
          max: 10000,
          divisions: 100,
          labels: RangeLabels(
            '₹${minEarnings.toStringAsFixed(0)}',
            '₹${maxEarnings.toStringAsFixed(0)}',
          ),
          onChanged: (RangeValues values) {
            onEarningsRangeSelected(values.start, values.end);
            ref.read(jobFilterProvider.notifier).state = filter.copyWith(
              minEarnings: values.start,
              maxEarnings: values.end,
            );
          },
        ),
      ],
    );
  }
}

/// Widget for job search
class JobSearchWidget extends ConsumerWidget {
  final TextEditingController searchController;
  final Function(String) onSearchChanged;

  const JobSearchWidget({
    super.key,
    required this.searchController,
    required this.onSearchChanged,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return TextField(
      controller: searchController,
      decoration: InputDecoration(
        hintText: 'Search by job name, provider...',
        prefixIcon: const Icon(Icons.search),
        suffixIcon: searchController.text.isNotEmpty
            ? IconButton(
                icon: const Icon(Icons.clear),
                onPressed: () {
                  searchController.clear();
                  onSearchChanged('');
                  ref
                      .read(jobFilterProvider.notifier)
                      .state = JobFilter();
                },
              )
            : null,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: Colors.grey[300]!),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: Colors.grey[300]!),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      ),
      onChanged: (value) {
        onSearchChanged(value);
        ref.read(jobFilterProvider.notifier).state =
            ref.read(jobFilterProvider).copyWith(searchQuery: value);
      },
    );
  }
}

/// Complete filter bottom sheet
class JobFilterBottomSheet extends ConsumerWidget {
  final VoidCallback onApplyFilters;

  const JobFilterBottomSheet({
    super.key,
    required this.onApplyFilters,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return DraggableScrollableSheet(
      initialChildSize: 0.7,
      minChildSize: 0.5,
      maxChildSize: 0.9,
      builder: (context, scrollController) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: ListView(
            controller: scrollController,
            padding: const EdgeInsets.all(16),
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Filters',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Status Filter
              Text(
                'Job Status',
                style: Theme.of(context).textTheme.labelLarge,
              ),
              const SizedBox(height: 8),
              JobStatusFilterWidget(
                onStatusSelected: (_) {},
              ),
              const SizedBox(height: 24),

              // Date Range Filter
              Text(
                'Date Range',
                style: Theme.of(context).textTheme.labelLarge,
              ),
              const SizedBox(height: 8),
              DateRangeFilterWidget(
                onDateRangeSelected: (_, __) {},
              ),
              const SizedBox(height: 24),

              // Earnings Range Filter
              EarningsRangeFilterWidget(
                onEarningsRangeSelected: (_, __) {},
              ),
              const SizedBox(height: 24),

              // Apply Button
              ElevatedButton(
                onPressed: () {
                  onApplyFilters();
                  Navigator.pop(context);
                },
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  backgroundColor: Colors.blue,
                ),
                child: const Text(
                  'Apply Filters',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              OutlinedButton(
                onPressed: () {
                  ref.read(jobFilterProvider.notifier).state = JobFilter();
                  Navigator.pop(context);
                },
                child: const Text('Reset Filters'),
              ),
            ],
          ),
        );
      },
    );
  }
}
