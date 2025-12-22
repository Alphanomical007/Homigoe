
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../shared/theme/design_tokens.dart';
import '../../../../shared/widgets/cards/modern_card.dart';
import '../providers/dashboard_providers.dart';
import '../../domain/models/provider_incentive.dart';

class IncentivesPage extends ConsumerWidget {
  const IncentivesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final incentivesAsync = ref.watch(providerIncentivesProvider);
    final dashboardStatsAsync = ref.watch(dashboardStatsProvider);

    final List<ProviderIncentive> firestoreIncentives =
        incentivesAsync.valueOrNull ?? const <ProviderIncentive>[];
    final double earningsToday = dashboardStatsAsync.valueOrNull?.earningsToday ?? 0;
    final double earningsWeek = dashboardStatsAsync.valueOrNull?.weeklyEarnings ?? 0;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Incentives'),
        backgroundColor: DesignTokens.background,
        scrolledUnderElevation: 0,
      ),
      backgroundColor: DesignTokens.background,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            _buildSummaryCard(
              context,
              earningsToday: earningsToday,
              earningsWeek: earningsWeek,
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Text(
                  'Active Opportunities',
                  style: DesignTokens.titleMedium.copyWith(color: DesignTokens.textHigh),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (incentivesAsync.isLoading && firestoreIncentives.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (incentivesAsync.hasError)
              ModernCard(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Icon(Icons.error_outline, color: DesignTokens.error),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Failed to load incentives. Please try again.',
                        style: DesignTokens.bodyMedium.copyWith(color: DesignTokens.textHigh),
                      ),
                    ),
                  ],
                ),
              )
            else if (firestoreIncentives.isEmpty)
              ModernCard(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Icon(Icons.local_offer_outlined, color: DesignTokens.textMuted),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'No incentives configured yet.',
                        style: DesignTokens.bodyMedium.copyWith(color: DesignTokens.textHigh),
                      ),
                    ),
                  ],
                ),
              )
            else
              for (int i = 0; i < firestoreIncentives.length; i++) ...[
                _buildFirestoreIncentiveCard(context, firestoreIncentives[i]),
                if (i != firestoreIncentives.length - 1) const SizedBox(height: 16),
              ],
          ],
        ),
      ),
    );
  }

  Widget _buildFirestoreIncentiveCard(
    BuildContext context,
    ProviderIncentive incentive,
  ) {
    final String type = incentive.type.toLowerCase();

    IconData icon = Icons.local_offer;
    Color color = Theme.of(context).colorScheme.primary;

    if (type.contains('rain')) {
      icon = Icons.thunderstorm;
      color = Colors.blue;
    } else if (type.contains('peak') || type.contains('target')) {
      icon = Icons.access_time_filled;
      color = Colors.orange;
    } else if (type.contains('night')) {
      icon = Icons.nights_stay;
      color = Colors.indigo;
    } else if (type.contains('weekend') || type.contains('surge')) {
      icon = Icons.calendar_today;
      color = Colors.purple;
    }

    return _buildIncentiveCard(
      context,
      title: incentive.title.isNotEmpty ? incentive.title : 'Incentive',
      amount: incentive.rewardText.isNotEmpty ? incentive.rewardText : '-',
      description: incentive.description,
      icon: icon,
      color: color,
      isActive: incentive.isActive,
    );
  }

  Widget _buildSummaryCard(
    BuildContext context, {
    required double earningsToday,
    required double earningsWeek,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [DesignTokens.primary, DesignTokens.primary.withValues(alpha: 0.8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: DesignTokens.primary.withValues(alpha: 0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Total Earned Today',
            style: DesignTokens.labelMedium.copyWith(
              color: Colors.white.withValues(alpha: 0.9),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _money('INR', earningsToday),
            style: DesignTokens.headlineLarge.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.calendar_today, color: Colors.white, size: 16),
                const SizedBox(width: 4),
                Text(
                  'This week: ${_money('INR', earningsWeek)}',
                  style: DesignTokens.bodySmall.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static String _money(String currency, double amount) {
    final String symbol = currency == 'INR' ? '₹' : currency;
    if (amount % 1 == 0) return '$symbol${amount.toStringAsFixed(0)}';
    return '$symbol${amount.toStringAsFixed(2)}';
  }

  Widget _buildIncentiveCard(
    BuildContext context, {
    required String title,
    required String amount,
    required String description,
    required IconData icon,
    required Color color,
    bool isActive = false,
    double? progress,
    String? progressLabel,
  }) {
    return ModernCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: color, size: 24),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          title,
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                        if (isActive)
                           Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: DesignTokens.success.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: DesignTokens.success.withValues(alpha: 0.2)),
                              ),
                              child: Text(
                                'ACTIVE',
                                style: DesignTokens.labelSmall.copyWith(
                                  color: DesignTokens.success,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 10,
                                ),
                              ),
                           ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      description,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (progress != null) ...[
             Row(
               mainAxisAlignment: MainAxisAlignment.spaceBetween,
               children: [
                 Text(
                   progressLabel ?? '',
                   style: DesignTokens.labelSmall.copyWith(color: color, fontWeight: FontWeight.bold),
                 ),
                 Text(
                   '${(progress * 100).toInt()}%',
                   style: DesignTokens.labelSmall.copyWith(color: DesignTokens.textMuted),
                 ),
               ],
             ),
             const SizedBox(height: 8),
             LinearProgressIndicator(
               value: progress,
               backgroundColor: color.withValues(alpha: 0.1),
               color: color,
               borderRadius: BorderRadius.circular(4),
             ),
             const SizedBox(height: 16),
          ],
          
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Potential Earnings',
                  style: DesignTokens.bodySmall.copyWith(color: DesignTokens.textMuted),
                ),
                Text(
                  amount,
                  style: DesignTokens.titleMedium.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.primary,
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
