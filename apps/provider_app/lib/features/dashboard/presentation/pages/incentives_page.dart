
import 'package:flutter/material.dart';
import '../../../../shared/theme/design_tokens.dart';
import '../../../../shared/widgets/cards/modern_card.dart';

class IncentivesPage extends StatelessWidget {
  const IncentivesPage({super.key});

  @override
  Widget build(BuildContext context) {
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
            _buildSummaryCard(context),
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
            _buildIncentiveCard(
              context,
              title: 'Rain Bonus',
              amount: '₹20 - ₹64',
              description: 'Earn extra during heavy rain conditions.',
              icon: Icons.thunderstorm,
              color: Colors.blue,
              isActive: true,
            ),
             const SizedBox(height: 16),
            _buildIncentiveCard(
              context,
              title: 'Peak Hour Target',
              amount: '+ ₹150',
              description: 'Complete 5 orders between 7 PM - 10 PM.',
              icon: Icons.access_time_filled,
               color: Colors.orange,
               progress: 0.6, // 3/5
               progressLabel: '3/5 Orders',
            ),
            const SizedBox(height: 16),
            _buildIncentiveCard(
              context,
              title: 'Late Night Bonus',
              amount: '₹50 / order',
              description: 'Orders delivered after 11 PM.',
              icon: Icons.nights_stay,
               color: Colors.indigo,
            ),
            const SizedBox(height: 16),
             _buildIncentiveCard(
              context,
              title: 'Weekend Surge',
              amount: '1.5x Fees',
              description: 'All orders on Saturday and Sunday.',
              icon: Icons.calendar_today,
               color: Colors.purple,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryCard(BuildContext context) {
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
            '₹85.00',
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
                const Icon(Icons.trending_up, color: Colors.white, size: 16),
                const SizedBox(width: 4),
                Text(
                  '₹20 pending approval',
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
