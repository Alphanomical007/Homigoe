import 'package:flutter/material.dart';
import '../../../../shared/theme/design_tokens.dart';

/// Filter tabs widget for bookings screen
class FilterTabs extends StatelessWidget {
  final TabController tabController;
  final Function(int) onTabChanged;

  const FilterTabs({
    super.key,
    required this.tabController,
    required this.onTabChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: DesignTokens.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: DesignTokens.borderSubtle),
      ),
      child: TabBar(
        controller: tabController,
        onTap: onTabChanged,
        indicator: BoxDecoration(
          color: DesignTokens.primary,
          borderRadius: BorderRadius.circular(8),
        ),
        indicatorSize: TabBarIndicatorSize.tab,
        indicatorPadding: const EdgeInsets.all(4),
        labelColor: Colors.white,
        unselectedLabelColor: DesignTokens.textMuted,
        labelStyle: DesignTokens.labelLarge.copyWith(
          fontWeight: FontWeight.w600,
        ),
        unselectedLabelStyle: DesignTokens.labelLarge,
        dividerColor: Colors.transparent,
        tabs: const [
          Tab(
            text: 'Upcoming',
            icon: Icon(Icons.event_available, size: 20),
          ),
          Tab(
            text: 'Past',
            icon: Icon(Icons.history, size: 20),
          ),
        ],
      ),
    );
  }
}