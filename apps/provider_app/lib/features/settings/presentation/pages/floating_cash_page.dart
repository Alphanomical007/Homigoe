import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../shared/theme/design_tokens.dart';
import '../../../authentication/domain/providers/auth_providers.dart';
import '../../../earnings/providers/earnings_provider.dart';
import '../../../payouts/domain/models/provider_payout_request.dart';
import '../../../payouts/presentation/providers/payout_providers.dart';
import '../../../payouts/presentation/widgets/provider_withdraw_sheet.dart';

class FloatingCashPage extends ConsumerWidget {
  const FloatingCashPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final providerId = ref.watch(currentProviderIdProvider);

    Future<void> openWithdrawSheet({required double available}) async {
      if (available <= 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No withdrawable amount right now')),
        );
        return;
      }

      final now = DateTime.now();
      final periodStart = DateTime(now.year, now.month, 1);
      final periodEnd = DateTime(now.year, now.month + 1, 1)
          .subtract(const Duration(seconds: 1));

      await showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        backgroundColor: theme.colorScheme.surface,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        builder: (ctx) => ProviderWithdrawSheet(
          availableAmount: available,
          periodStart: periodStart,
          periodEnd: periodEnd,
        ),
      );
    }

    if (providerId.isEmpty) {
      return Scaffold(
        backgroundColor: DesignTokens.background,
        appBar: AppBar(
          title: const Text('Floating Cash'),
          backgroundColor: DesignTokens.surface,
          scrolledUnderElevation: 0,
        ),
        body: const Center(child: Text('Please sign in again.')),
      );
    }

    final earningsAsync = ref.watch(earningsStreamProvider(providerId));
    final payoutRequestsAsync = ref.watch(providerPayoutRequestsProvider);

    return Scaffold(
      backgroundColor: DesignTokens.background,
      appBar: AppBar(
        title: const Text('Floating Cash'),
        backgroundColor: DesignTokens.surface,
        scrolledUnderElevation: 0,
        actions: [
          IconButton(
            tooltip: 'Withdraw',
            icon: const Icon(Icons.payments_outlined),
            onPressed: earningsAsync.valueOrNull == null
                ? null
                : () {
                    final available =
                        earningsAsync.valueOrNull?.pendingAmount ?? 0;
                    openWithdrawSheet(available: available);
                  },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
        children: [
          earningsAsync.when(
            data: (earnings) {
              final pending = earnings.pendingAmount;
              final withdrawn = earnings.withdrawnAmount;
              final total = earnings.totalEarnings;
              final monthLabel = DateFormat('MMMM yyyy').format(DateTime.now());

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _moneyCard(
                    theme,
                    title: 'Pending (available to withdraw)',
                    amount: pending,
                    icon: Icons.account_balance_wallet_outlined,
                    emphasis: true,
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: pending <= 0
                          ? null
                          : () => openWithdrawSheet(available: pending),
                      icon: const Icon(Icons.account_balance_wallet_outlined),
                      label: const Text(
                        'Withdraw',
                        style: TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Showing balances for $monthLabel.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: _moneyCard(
                          theme,
                          title: 'Total earned',
                          amount: total,
                          icon: Icons.stacked_line_chart_rounded,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _moneyCard(
                          theme,
                          title: 'Withdrawn',
                          amount: withdrawn,
                          icon: Icons.verified_rounded,
                        ),
                      ),
                    ],
                  ),
                ],
              );
            },
            loading: () => const LinearProgressIndicator(minHeight: 2),
            error: (e, _) => _infoCard(theme, title: 'Failed to load cash info', subtitle: e.toString()),
          ),
          const SizedBox(height: 16),

          Row(
            children: [
              Expanded(
                child: Text(
                  'Recent withdrawals',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          payoutRequestsAsync.when(
            data: (items) {
              if (items.isEmpty) {
                return _infoCard(theme, title: 'No withdrawals yet', subtitle: 'You have not made any payout requests.');
              }

              Color statusColor(ProviderPayoutStatus status) {
                switch (status) {
                  case ProviderPayoutStatus.paid:
                    return DesignTokens.success;
                  case ProviderPayoutStatus.approved:
                    return DesignTokens.info;
                  case ProviderPayoutStatus.rejected:
                    return DesignTokens.error;
                  case ProviderPayoutStatus.pending:
                    return DesignTokens.warning;
                }
              }

              final list = items.take(20).toList(growable: false);
              return Column(
                children: [
                  for (final req in list)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Material(
                        color: theme.colorScheme.surface,
                        borderRadius: BorderRadius.circular(16),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(16),
                          onTap: () {
                            showModalBottomSheet<void>(
                              context: context,
                              showDragHandle: true,
                              backgroundColor: theme.colorScheme.surface,
                              shape: const RoundedRectangleBorder(
                                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                              ),
                              builder: (_) {
                                final amount = NumberFormat.currency(symbol: '₹', decimalDigits: 0)
                                    .format(req.amount);
                                final period =
                                    '${DateFormat('d MMM').format(req.periodStart)} – ${DateFormat('d MMM').format(req.periodEnd)}';
                                final processed = req.processedAt;

                                String statusLine = req.status.name.toUpperCase();
                                if ((req.payoutMethod ?? '').trim().isNotEmpty) {
                                  statusLine = '${req.payoutMethod!.toUpperCase()} • $statusLine';
                                }

                                return Padding(
                                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        amount,
                                        style: theme.textTheme.headlineSmall?.copyWith(
                                          fontWeight: FontWeight.w900,
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      Wrap(
                                        spacing: 8,
                                        runSpacing: 8,
                                        children: [
                                          _pill(
                                            theme,
                                            label: statusLine,
                                            color: statusColor(req.status),
                                          ),
                                          _pill(theme, label: period),
                                          if (processed != null)
                                            _pill(
                                              theme,
                                              label: 'Updated ${DateFormat('MMM d, h:mm a').format(processed)}',
                                            ),
                                        ],
                                      ),
                                      if ((req.payoutReference ?? '').trim().isNotEmpty) ...[
                                        const SizedBox(height: 10),
                                        Text(
                                          'Reference: ${req.payoutReference}',
                                          style: theme.textTheme.bodySmall?.copyWith(
                                            color: theme.colorScheme.onSurfaceVariant,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                );
                              },
                            );
                          },
                          child: Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: theme.colorScheme.outlineVariant.withValues(alpha: 0.35),
                              ),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 38,
                                  height: 38,
                                  decoration: BoxDecoration(
                                    color: statusColor(req.status).withValues(alpha: 0.12),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    req.status == ProviderPayoutStatus.paid
                                        ? Icons.check_circle_outline_rounded
                                        : Icons.swap_vert_rounded,
                                    color: statusColor(req.status),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        NumberFormat.currency(symbol: '₹', decimalDigits: 0)
                                            .format(req.amount),
                                        style: theme.textTheme.titleSmall?.copyWith(
                                          fontWeight: FontWeight.w900,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '${DateFormat('d MMM').format(req.periodStart)} – ${DateFormat('d MMM').format(req.periodEnd)}',
                                        style: theme.textTheme.bodySmall?.copyWith(
                                          color: theme.colorScheme.onSurfaceVariant,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: statusColor(req.status).withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Text(
                                    req.status.name.toUpperCase(),
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      fontWeight: FontWeight.w900,
                                      color: statusColor(req.status),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              );
            },
            loading: () => const LinearProgressIndicator(minHeight: 2),
            error: (e, _) => _infoCard(theme, title: 'Failed to load withdrawals', subtitle: e.toString()),
          ),
        ],
      ),
    );
  }

  Widget _pill(
    ThemeData theme, {
    required String label,
    Color? color,
  }) {
    final bg = (color ?? theme.colorScheme.surfaceContainerHighest)
        .withValues(alpha: color == null ? 1 : 0.14);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: theme.colorScheme.outlineVariant.withValues(alpha: 0.35),
        ),
      ),
      child: Text(
        label,
        style: theme.textTheme.labelSmall?.copyWith(
          fontWeight: FontWeight.w800,
          color: color ?? theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }

  Widget _moneyCard(
    ThemeData theme, {
    required String title,
    required double amount,
    required IconData icon,
    bool emphasis = false,
  }) {
    final bg = emphasis ? theme.colorScheme.primaryContainer.withValues(alpha: 0.55) : theme.colorScheme.surface;
    final border = theme.colorScheme.outlineVariant.withValues(alpha: 0.35);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: border),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: emphasis ? theme.colorScheme.primary : theme.colorScheme.secondaryContainer,
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              color: emphasis ? theme.colorScheme.onPrimary : theme.colorScheme.onSecondaryContainer,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: emphasis
                        ? theme.colorScheme.onPrimaryContainer.withValues(alpha: 0.9)
                        : theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '₹${amount.toStringAsFixed(0)}',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w900,
                    color: emphasis ? theme.colorScheme.onPrimaryContainer : theme.colorScheme.onSurface,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoCard(ThemeData theme, {required String title, required String subtitle}) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.colorScheme.outlineVariant.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w900)),
          const SizedBox(height: 4),
          Text(subtitle, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
        ],
      ),
    );
  }
}
