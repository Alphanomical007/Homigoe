import 'package:flutter/material.dart';
import '../../../earnings/domain/models/earnings_summary.dart';
import '../../../../shared/theme/design_tokens.dart';

/// Earnings summary card showing today's earnings and statistics
class EarningsSummaryCard extends StatelessWidget {
  final EarningsSummary earningsSummary;
  final VoidCallback? onTap;

  const EarningsSummaryCard({
    super.key,
    required this.earningsSummary,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      shadowColor: Colors.black.withValues(alpha: 0.1),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                DesignTokens.success.withValues(alpha: 0.05),
                DesignTokens.success.withValues(alpha: 0.1),
              ],
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Today\'s Earnings',
                    style: DesignTokens.titleLarge.copyWith(
                      fontWeight: FontWeight.w600,
                      color: DesignTokens.textHigh,
                    ),
                  ),
                  Icon(
                    Icons.trending_up,
                    color: DesignTokens.success,
                    size: 24,
                  ),
                ],
              ),
              
              const SizedBox(height: 16),
              
              // Main earnings amount
              Row(
                children: [
                  Text(
                    '\$${earningsSummary.todayEarnings.toStringAsFixed(2)}',
                    style: DesignTokens.headlineLarge.copyWith(
                      fontWeight: FontWeight.bold,
                      color: DesignTokens.success,
                    ),
                  ),
                  const SizedBox(width: 8),
                  if (earningsSummary.todayJobs > 0)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: DesignTokens.success.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '+${earningsSummary.todayJobs} jobs',
                        style: DesignTokens.labelSmall.copyWith(
                          color: DesignTokens.success,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                ],
              ),
              
              const SizedBox(height: 20),
              
              // Statistics row
              Row(
                children: [
                  Expanded(
                    child: _buildStatItem(
                      label: 'This Week',
                      value: '\$${earningsSummary.weekEarnings.toStringAsFixed(0)}',
                      icon: Icons.calendar_view_week,
                      color: Colors.blue,
                    ),
                  ),
                  Container(
                    width: 1,
                    height: 40,
                    color: DesignTokens.borderSubtle,
                    margin: const EdgeInsets.symmetric(horizontal: 16),
                  ),
                  Expanded(
                    child: _buildStatItem(
                      label: 'This Month',
                      value: '\$${earningsSummary.monthEarnings.toStringAsFixed(0)}',
                      icon: Icons.calendar_month,
                      color: Colors.orange,
                    ),
                  ),
                ],
              ),
              
              if (earningsSummary.recentEarnings.isNotEmpty) ...[
                const SizedBox(height: 20),
                
                // Recent earnings section
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Recent Activity',
                      style: DesignTokens.labelLarge.copyWith(
                        fontWeight: FontWeight.w600,
                        color: DesignTokens.textMedium,
                      ),
                    ),
                    if (onTap != null)
                      TextButton(
                        onPressed: onTap,
                        child: Text(
                          'View All',
                          style: DesignTokens.labelMedium.copyWith(
                            color: DesignTokens.success,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                  ],
                ),
                
                const SizedBox(height: 8),
                
                // Recent earnings list (limited to 3)
                ...earningsSummary.recentEarnings
                    .take(3)
                    .map((earning) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Row(
                            children: [
                              Container(
                                width: 6,
                                height: 6,
                                decoration: BoxDecoration(
                                  color: DesignTokens.success,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  earning.formattedDate,
                                  style: DesignTokens.bodySmall.copyWith(
                                    color: DesignTokens.textMuted,
                                  ),
                                ),
                              ),
                              Text(
                                '+\$${earning.amount.toStringAsFixed(2)}',
                                style: DesignTokens.bodySmall.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: DesignTokens.success,
                                ),
                              ),
                            ],
                          ),
                        )),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatItem({
    required String label,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              icon,
              size: 16,
              color: color.withValues(alpha: 0.8),
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: DesignTokens.labelSmall.copyWith(
                color: DesignTokens.textMuted,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: DesignTokens.bodyMedium.copyWith(
            fontWeight: FontWeight.w700,
            color: color.withValues(alpha: 0.9),
          ),
        ),
      ],
    );
  }
}

/// Compact version of earnings summary for smaller spaces
class CompactEarningsCard extends StatelessWidget {
  final EarningsSummary earningsSummary;
  final VoidCallback? onTap;

  const CompactEarningsCard({
    super.key,
    required this.earningsSummary,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Icon(
                Icons.account_balance_wallet,
                color: DesignTokens.success,
                size: 24,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Today\'s Earnings',
                      style: DesignTokens.labelMedium.copyWith(
                        color: DesignTokens.textMuted,
                      ),
                    ),
                    Text(
                      '\$${earningsSummary.todayEarnings.toStringAsFixed(2)}',
                      style: DesignTokens.headlineMedium.copyWith(
                        fontWeight: FontWeight.bold,
                        color: DesignTokens.success,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_forward_ios,
                color: DesignTokens.textMuted,
                size: 16,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
