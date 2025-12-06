import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../shared/theme/design_tokens.dart';
import '../../../../data/providers/earnings_provider.dart';
import '../../../../data/providers/analytics_provider.dart';
import '../../../reports/application/earnings_report_generator.dart';
import '../../../reports/domain/models/earnings_report_data.dart';

/// Withdrawal request model for demo
class WithdrawalRequest {
  final String id;
  final double amount;
  final String status;
  final DateTime date;
  final String? transactionId;

  WithdrawalRequest({
    required this.id,
    required this.amount,
    required this.status,
    required this.date,
    this.transactionId,
  });
}

/// Payment method model
class PaymentMethod {
  final String id;
  final String type;
  final String displayName;
  final String lastFour;
  final bool isDefault;

  PaymentMethod({
    required this.id,
    required this.type,
    required this.displayName,
    required this.lastFour,
    required this.isDefault,
  });
}

/// Riverpod provider for withdrawal history
final withdrawalHistoryProvider = Provider<List<WithdrawalRequest>>((ref) {
  return [
    WithdrawalRequest(
      id: '1',
      amount: 500.00,
      status: 'Completed',
      date: DateTime.now().subtract(const Duration(days: 3)),
      transactionId: 'TXN123456',
    ),
    WithdrawalRequest(
      id: '2',
      amount: 750.00,
      status: 'Completed',
      date: DateTime.now().subtract(const Duration(days: 7)),
      transactionId: 'TXN123455',
    ),
    WithdrawalRequest(
      id: '3',
      amount: 1000.00,
      status: 'Processing',
      date: DateTime.now().subtract(const Duration(days: 1)),
    ),
    WithdrawalRequest(
      id: '4',
      amount: 250.00,
      status: 'Pending',
      date: DateTime.now(),
    ),
  ];
});

/// Riverpod provider for payment methods
final paymentMethodsProvider = Provider<List<PaymentMethod>>((ref) {
  return [
    PaymentMethod(
      id: '1',
      type: 'bank',
      displayName: 'HDFC Bank Account',
      lastFour: '1234',
      isDefault: true,
    ),
    PaymentMethod(
      id: '2',
      type: 'upi',
      displayName: 'provider@upi',
      lastFour: 'UPI',
      isDefault: false,
    ),
  ];
});

class EarningsPage extends ConsumerWidget {
  static const routeName = '/earnings';
  final String providerId;

  const EarningsPage({super.key, this.providerId = 'provider_demo'});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final earningsAsync = ref.watch(earningsProvider(providerId));
    final analyticsAsync = ref.watch(analyticsProvider(providerId));
    final withdrawalHistory = ref.watch(withdrawalHistoryProvider);
    final paymentMethods = ref.watch(paymentMethodsProvider);

    return Scaffold(
      backgroundColor: DesignTokens.background,
      appBar: AppBar(
        backgroundColor: DesignTokens.surface,
        foregroundColor: DesignTokens.textHigh,
        elevation: 0,
        title: Text('Earnings & Withdrawals', style: DesignTokens.headlineSmall.copyWith(fontWeight: FontWeight.w600)),
        actions: [
          IconButton(
            icon: const Icon(Icons.picture_as_pdf),
            tooltip: 'Export Report',
            onPressed: () => _generateReport(context, ref, providerId),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Earnings Overview Section
              earningsAsync.when(
                data: (earnings) => _EarningsOverviewCard(earnings: earnings),
                loading: () => const _LoadingCard(),
                error: (err, stack) => _ErrorCard(error: err.toString()),
              ),
              const SizedBox(height: 24),

              // Analytics Metrics
              analyticsAsync.when(
                data: (analytics) => _AnalyticsMetricsRow(analytics: analytics),
                loading: () => const SizedBox.shrink(),
                error: (err, stack) => const SizedBox.shrink(),
              ),
              const SizedBox(height: 24),

              // Payment Methods Section
              _PaymentMethodsSection(paymentMethods: paymentMethods),
              const SizedBox(height: 24),

              // Withdrawal Request Section
              _WithdrawalRequestSection(),
              const SizedBox(height: 24),

              // Withdrawal History Section
              _WithdrawalHistorySection(withdrawals: withdrawalHistory),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _generateReport(BuildContext context, WidgetRef ref, String providerId) async {
    final earningsState = ref.read(earningsProvider(providerId));
    
    // Check if data is loaded
    if (!earningsState.hasValue) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please wait for data to load')),
      );
      return;
    }

    final earnings = earningsState.value!;
    final withdrawals = ref.read(withdrawalHistoryProvider);

    // Map withdrawals to transactions for report
    final transactions = withdrawals.map((w) {
      return ReportTransaction(
        date: w.date,
        description: 'Withdrawal Request (${w.status})',
        amount: w.amount,
        type: 'Debit',
      );
    }).toList();

    // Create report data
    final reportData = EarningsReportData(
      providerName: 'Current Provider', // In real app, fetch from profile
      periodStart: DateTime.now().subtract(const Duration(days: 30)),
      periodEnd: DateTime.now(),
      totalEarnings: earnings.totalEarnings,
      completedJobs: earnings.completedJobs,
      dailyEarnings: [
        // Mock daily earnings since main provider doesn't expose it yet
        DailyEarning(date: DateTime.now(), amount: earnings.todayEarnings),
        DailyEarning(date: DateTime.now().subtract(const Duration(days: 1)), amount: earnings.weeklyEarnings / 7),
        DailyEarning(date: DateTime.now().subtract(const Duration(days: 2)), amount: earnings.weeklyEarnings / 5),
      ],
      transactions: transactions,
    );

    try {
      await EarningsReportGenerator().generateAndShare(reportData);
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error generating report: $e')),
        );
      }
    }
  }
}

/// Earnings overview card with key metrics
class _EarningsOverviewCard extends StatelessWidget {
  final dynamic earnings;

  const _EarningsOverviewCard({required this.earnings});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: DesignTokens.surface,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Earnings Overview', style: DesignTokens.titleLarge.copyWith(fontWeight: FontWeight.w600)),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _MetricColumn(label: 'Total Earned', value: '\$${earnings.totalEarnings.toStringAsFixed(2)}'),
                _MetricColumn(label: 'Today', value: '\$${earnings.todayEarnings.toStringAsFixed(2)}'),
                _MetricColumn(label: 'This Week', value: '\$${earnings.weeklyEarnings.toStringAsFixed(2)}'),
              ],
            ),
            const SizedBox(height: 16),
            Divider(color: DesignTokens.borderSubtle),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _MetricColumn(label: 'Completed Jobs', value: earnings.completedJobs.toString(), color: DesignTokens.success),
                _MetricColumn(label: 'Pending Jobs', value: earnings.pendingJobs.toString(), color: DesignTokens.warning),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Analytics metrics row
class _AnalyticsMetricsRow extends StatelessWidget {
  final dynamic analytics;

  const _AnalyticsMetricsRow({required this.analytics});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Performance Metrics', style: DesignTokens.bodyLarge.copyWith(fontWeight: FontWeight.w600)),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _MetricCard(
                icon: Icons.star,
                label: 'Rating',
                value: '${analytics.rating.toStringAsFixed(1)}/5.0',
                color: DesignTokens.secondary,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _MetricCard(
                icon: Icons.trending_up,
                label: 'Completion Rate',
                value: '${analytics.completionRate.toStringAsFixed(1)}%',
                color: DesignTokens.success,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _MetricCard(
                icon: Icons.star_rate,
                label: 'Reviews',
                value: analytics.reviewCount.toString(),
                color: DesignTokens.info,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Payment methods section
class _PaymentMethodsSection extends StatefulWidget {
  final List<PaymentMethod> paymentMethods;

  const _PaymentMethodsSection({required this.paymentMethods});

  @override
  State<_PaymentMethodsSection> createState() => _PaymentMethodsSectionState();
}

class _PaymentMethodsSectionState extends State<_PaymentMethodsSection> {
  late int selectedMethodId;

  @override
  void initState() {
    super.initState();
    selectedMethodId = int.parse(widget.paymentMethods.firstWhere((m) => m.isDefault).id);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Payment Methods', style: DesignTokens.bodyLarge.copyWith(fontWeight: FontWeight.w600)),
            TextButton.icon(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Payment methods are managed by support for now.')),
                );
              },
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Add'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ...widget.paymentMethods.map((method) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Card(
              color: DesignTokens.surface,
              child: ListTile(
                leading: Icon(
                  method.type == 'bank' ? Icons.account_balance : Icons.phone_android,
                  color: DesignTokens.primary,
                ),
                title: Text(method.displayName, style: DesignTokens.bodyMedium.copyWith(fontWeight: FontWeight.w600)),
                subtitle: Text('****${method.lastFour}', style: DesignTokens.bodySmall.copyWith(color: DesignTokens.textMedium)),
                trailing: Checkbox(
                  value: selectedMethodId == int.parse(method.id),
                  onChanged: (value) {
                    if (value ?? false) {
                      setState(() => selectedMethodId = int.parse(method.id));
                    }
                  },
                ),
                onTap: () => setState(() => selectedMethodId = int.parse(method.id)),
              ),
            ),
          );
        }),
      ],
    );
  }
}

/// Withdrawal request section
class _WithdrawalRequestSection extends StatefulWidget {
  const _WithdrawalRequestSection();

  @override
  State<_WithdrawalRequestSection> createState() => _WithdrawalRequestSectionState();
}

class _WithdrawalRequestSectionState extends State<_WithdrawalRequestSection> {
  late TextEditingController amountController;
  bool isProcessing = false;

  @override
  void initState() {
    super.initState();
    amountController = TextEditingController();
  }

  @override
  void dispose() {
    amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      color: DesignTokens.surface,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Request Withdrawal', style: DesignTokens.bodyLarge.copyWith(fontWeight: FontWeight.w600)),
            const SizedBox(height: 16),
            Text(
              'Minimum withdrawal: \$100',
              style: DesignTokens.bodySmall.copyWith(color: DesignTokens.textMuted),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: amountController,
              decoration: InputDecoration(
                labelText: 'Withdrawal Amount (\$)',
                prefixIcon: const Icon(Icons.attach_money),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              ),
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
            ),
            const SizedBox(height: 12),
            TextField(
              decoration: InputDecoration(
                labelText: 'Notes (optional)',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              ),
              maxLines: 2,
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: isProcessing ? null : () => _submitWithdrawal(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: DesignTokens.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                child: isProcessing ? const CircularProgressIndicator(color: Colors.white) : const Text('Request Withdrawal'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _submitWithdrawal() async {
    if (amountController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter an amount')),
      );
      return;
    }

    setState(() => isProcessing = true);
    await Future.delayed(const Duration(seconds: 1));

    if (mounted) {
      setState(() => isProcessing = false);
      amountController.clear();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Withdrawal request submitted successfully!'),
            backgroundColor: DesignTokens.success,
          ),
        );
      }
    }
  }
}

/// Withdrawal history section
class _WithdrawalHistorySection extends StatelessWidget {
  final List<WithdrawalRequest> withdrawals;

  const _WithdrawalHistorySection({required this.withdrawals});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Withdrawal History', style: DesignTokens.bodyLarge.copyWith(fontWeight: FontWeight.w600)),
        const SizedBox(height: 12),
        ...withdrawals.map((withdrawal) {
          final statusColor = withdrawal.status == 'Completed'
              ? DesignTokens.success
              : withdrawal.status == 'Processing'
                  ? DesignTokens.warning
                  : withdrawal.status == 'Pending'
                      ? DesignTokens.info
                      : DesignTokens.error;

          return Card(
            color: DesignTokens.surface,
            margin: const EdgeInsets.only(bottom: 8),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '\$${withdrawal.amount.toStringAsFixed(2)}',
                        style: DesignTokens.bodyLarge.copyWith(fontWeight: FontWeight.w600),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: statusColor.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: statusColor),
                        ),
                        child: Text(
                          withdrawal.status,
                          style: DesignTokens.bodySmall.copyWith(
                            fontWeight: FontWeight.w600,
                            color: statusColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        withdrawal.date.toString().split('.')[0],
                        style: DesignTokens.bodySmall.copyWith(color: DesignTokens.textMuted),
                      ),
                      if (withdrawal.transactionId != null)
                        Text(
                          'ID: ${withdrawal.transactionId}',
                          style: DesignTokens.bodySmall.copyWith(color: DesignTokens.textMuted),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }
}

/// Metric column widget
class _MetricColumn extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _MetricColumn({
    required this.label,
    required this.value,
    this.color = DesignTokens.primary,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value, style: DesignTokens.bodyLarge.copyWith(fontWeight: FontWeight.w700, color: color)),
        const SizedBox(height: 4),
        Text(label, style: DesignTokens.bodySmall.copyWith(color: DesignTokens.textMuted)),
      ],
    );
  }
}

/// Metric card widget
class _MetricCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _MetricCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(value, style: DesignTokens.bodyLarge.copyWith(fontWeight: FontWeight.w700, color: color)),
          const SizedBox(height: 4),
          Text(label, style: DesignTokens.bodySmall.copyWith(color: DesignTokens.textMuted)),
        ],
      ),
    );
  }
}

/// Loading card
class _LoadingCard extends StatelessWidget {
  const _LoadingCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 150,
      decoration: BoxDecoration(
        color: DesignTokens.surface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Center(
        child: CircularProgressIndicator(color: DesignTokens.primary),
      ),
    );
  }
}

/// Error card
class _ErrorCard extends StatelessWidget {
  final String error;

  const _ErrorCard({required this.error});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: DesignTokens.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: DesignTokens.error.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          Icon(Icons.error_outline, color: DesignTokens.error, size: 32),
          const SizedBox(height: 8),
          Text('Error loading data', style: DesignTokens.bodyMedium.copyWith(fontWeight: FontWeight.w600)),
          const SizedBox(height: 4),
          Text(error, style: DesignTokens.bodySmall.copyWith(color: DesignTokens.textMuted)),
        ],
      ),
    );
  }
}
