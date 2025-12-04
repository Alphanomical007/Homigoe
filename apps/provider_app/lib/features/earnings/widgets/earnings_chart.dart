import 'package:flutter/material.dart';
import '../models/earnings_model.dart';
import '../../../shared/theme/design_tokens.dart';
import '../../../shared/theme/app_text_styles.dart';

/// Earnings chart widget showing monthly earnings trend
/// 
/// Displays a simple bar chart of monthly earnings for the last 6 months
/// with beautiful styling and interactive elements
class EarningsChart extends StatelessWidget {
  final EarningsModel earnings;

  const EarningsChart({
    super.key,
    required this.earnings,
  });

  @override
  Widget build(BuildContext context) {
    final monthlyData = _getLastSixMonths();
    final maxAmount = monthlyData.isEmpty 
        ? 1000.0 
        : monthlyData.map((e) => e.amount).reduce((a, b) => a > b ? a : b);
    
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: DesignTokens.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: DesignTokens.borderSubtle),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: DesignTokens.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.show_chart,
                  color: DesignTokens.primary,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Monthly Earnings',
                      style: AppTextStyles.h6.copyWith(
                        color: DesignTokens.textHigh,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      'Last 6 months performance',
                      style: AppTextStyles.bodySmall.copyWith(
                        color: DesignTokens.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          // Chart
          if (monthlyData.isEmpty) ...[
            _EmptyChart(),
          ] else ...[
            SizedBox(
              height: 180,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: monthlyData.asMap().entries.map((entry) {
                  final month = entry.value;
                  final heightRatio = maxAmount > 0 ? (month.amount / maxAmount) : 0.0;
                  
                  return Expanded(
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          // Amount label (show only if significant)
                          if (month.amount > 0) ...[
                            Text(
                              '₹${month.amount.toStringAsFixed(0)}',
                              style: AppTextStyles.bodySmall.copyWith(
                                color: DesignTokens.textMuted,
                                fontSize: 10,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 4),
                          ],
                          
                          // Bar
                          Tooltip(
                            message: '${month.monthName}: ₹${month.amount.toStringAsFixed(2)}',
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 800),
                              curve: Curves.easeOutBack,
                              height: (heightRatio * 120).clamp(4.0, 120.0),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.bottomCenter,
                                  end: Alignment.topCenter,
                                  colors: [
                                    DesignTokens.primary,
                                    DesignTokens.primaryLight,
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(4),
                                boxShadow: [
                                  if (month.amount > 0)
                                    BoxShadow(
                                      color: DesignTokens.primary.withValues(alpha: 0.3),
                                      blurRadius: 4,
                                      offset: const Offset(0, 2),
                                    ),
                                ],
                              ),
                            ),
                          ),
                          
                          const SizedBox(height: 8),
                          
                          // Month label
                          Text(
                            month.monthName,
                            style: AppTextStyles.bodySmall.copyWith(
                              color: DesignTokens.textMuted,
                              fontSize: 10,
                              fontWeight: FontWeight.w500,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ],

          const SizedBox(height: 16),

          // Summary
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: DesignTokens.surfaceMuted,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _SummaryItem(
                  label: 'Total',
                  value: '₹${monthlyData.fold(0.0, (sum, month) => sum + month.amount).toStringAsFixed(0)}',
                  icon: Icons.account_balance_wallet,
                  color: DesignTokens.primary,
                ),
                _SummaryItem(
                  label: 'Avg',
                  value: '₹${(monthlyData.fold(0.0, (sum, month) => sum + month.amount) / (monthlyData.isEmpty ? 1 : monthlyData.length)).toStringAsFixed(0)}',
                  icon: Icons.trending_up,
                  color: DesignTokens.success,
                ),
                _SummaryItem(
                  label: 'Best',
                  value: '₹${maxAmount.toStringAsFixed(0)}',
                  icon: Icons.star,
                  color: DesignTokens.accentPurple,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<MonthlyEarning> _getLastSixMonths() {
    final now = DateTime.now();
    final months = <MonthlyEarning>[];
    
    // Generate last 6 months including current
    for (int i = 5; i >= 0; i--) {
      final date = DateTime(now.year, now.month - i, 1);
      final existingMonth = earnings.monthlyBreakdown.where(
        (m) => m.year == date.year && m.month == date.month,
      ).firstOrNull;
      
      if (existingMonth != null) {
        months.add(existingMonth);
      } else {
        months.add(MonthlyEarning(
          year: date.year,
          month: date.month,
          amount: 0.0,
          jobsCompleted: 0,
          averageEarningPerJob: 0.0,
        ));
      }
    }
    
    return months;
  }
}

/// Empty chart placeholder
class _EmptyChart extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 180,
      decoration: BoxDecoration(
        color: DesignTokens.surfaceMuted.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: DesignTokens.borderSubtle,
          style: BorderStyle.solid,
        ),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.show_chart,
              color: DesignTokens.textMuted.withValues(alpha: 0.5),
              size: 48,
            ),
            const SizedBox(height: 8),
            Text(
              'No earnings data yet',
              style: AppTextStyles.bodyMedium.copyWith(
                color: DesignTokens.textMuted,
              ),
            ),
            Text(
              'Complete jobs to see your earnings chart',
              style: AppTextStyles.bodySmall.copyWith(
                color: DesignTokens.textMuted.withValues(alpha: 0.7),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Summary item widget for chart summary
class _SummaryItem extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _SummaryItem({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(
          icon,
          color: color,
          size: 16,
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: AppTextStyles.bodySmall.copyWith(
            color: DesignTokens.textHigh,
            fontWeight: FontWeight.w600,
          ),
        ),
        Text(
          label,
          style: AppTextStyles.bodySmall.copyWith(
            color: DesignTokens.textMuted,
            fontSize: 10,
          ),
        ),
      ],
    );
  }
}
