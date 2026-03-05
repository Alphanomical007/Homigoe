import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/theme/design_tokens.dart';
import '../../../../shared/navigation/app_routes.dart';
import '../../../dashboard/presentation/pages/incentives_page.dart';
import '../../../dashboard/presentation/providers/dashboard_providers.dart'
    show providerIncentivesProvider, providerRateCardProvider;

class WaysToEarnPage extends ConsumerWidget {
  const WaysToEarnPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final incentivesAsync = ref.watch(providerIncentivesProvider);
    final rateCardAsync = ref.watch(providerRateCardProvider);

    return Scaffold(
      backgroundColor: DesignTokens.background,
      appBar: AppBar(
        title: const Text('Ways to earn'),
        backgroundColor: DesignTokens.surface,
        scrolledUnderElevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: theme.colorScheme.primaryContainer.withValues(alpha: 0.55),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: theme.colorScheme.outlineVariant.withValues(alpha: 0.35),
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.auto_graph_rounded,
                    color: theme.colorScheme.onPrimary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Boost your weekly payout',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w900,
                          color: theme.colorScheme.onPrimaryContainer,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Live incentives, rate card, and earning tips — all in one place.',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onPrimaryContainer
                              .withValues(alpha: 0.85),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          _actionCard(
            context,
            title: 'Incentives & guarantees',
            subtitle: 'Complete targets to unlock extra rewards',
            icon: Icons.local_offer_outlined,
            background: theme.colorScheme.secondaryContainer,
            foreground: theme.colorScheme.onSecondaryContainer,
            onTap: () {
              Navigator.of(context, rootNavigator: true).push(
                AppRoutes.slide(const IncentivesPage()),
              );
            },
            trailing: incentivesAsync.when(
              data: (items) => _pill(
                context,
                label: items.isEmpty ? '0 active' : '${items.length} active',
              ),
              loading: () => _pill(context, label: 'Loading…'),
              error: (_, __) => _pill(context, label: 'Retry'),
            ),
          ),
          const SizedBox(height: 12),

          Text(
            'Current rate card',
            style: theme.textTheme.titleSmall
                ?.copyWith(fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 10),
          rateCardAsync.when(
            data: (rateCard) {
              if (rateCard == null) {
                return _infoCard(
                  theme,
                  title: 'No rate card configured',
                  subtitle: 'Ask admin to add provider_rate_cards/current',
                );
              }

              return Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: theme.colorScheme.outlineVariant
                        .withValues(alpha: 0.35),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: theme.colorScheme.tertiaryContainer,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.receipt_long_rounded,
                            color: theme.colorScheme.onTertiaryContainer,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Base fare & distance',
                            style: theme.textTheme.titleSmall
                                ?.copyWith(fontWeight: FontWeight.w900),
                          ),
                        ),
                        if (rateCard.surgeActive)
                          _pill(
                            context,
                            label: 'Surge x${rateCard.surgeMultiplier.toStringAsFixed(1)}',
                          ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    _kvRow(
                      theme,
                      'Minimum fare',
                      '₹${rateCard.minimumFare.toStringAsFixed(0)}',
                    ),
                    _kvRow(
                      theme,
                      'Included distance',
                      '${rateCard.includedKm.toStringAsFixed(0)} km',
                    ),
                    _kvRow(
                      theme,
                      'Per km charge',
                      '₹${rateCard.perKmCharge.toStringAsFixed(0)} / km',
                    ),
                    const SizedBox(height: 10),
                    Divider(color: theme.colorScheme.outlineVariant.withValues(alpha: 0.35)),
                    const SizedBox(height: 10),
                    Text(
                      'Waiting & cancellations',
                      style: theme.textTheme.labelLarge
                          ?.copyWith(fontWeight: FontWeight.w900),
                    ),
                    const SizedBox(height: 8),
                    _kvRow(
                      theme,
                      'Free waiting',
                      '${rateCard.waitFreeMinutes.toStringAsFixed(0)} min',
                    ),
                    _kvRow(
                      theme,
                      'Waiting charge',
                      '₹${rateCard.waitPerMinCharge.toStringAsFixed(0)} / min',
                    ),
                    _kvRow(
                      theme,
                      'Customer cancel fee',
                      '₹${rateCard.customerCancelFee.toStringAsFixed(0)}',
                    ),
                    _kvRow(
                      theme,
                      'No-show fee',
                      '₹${rateCard.noShowFee.toStringAsFixed(0)}',
                    ),
                    if (rateCard.surgeActive && rateCard.surgeMessage.trim().isNotEmpty) ...[
                      const SizedBox(height: 10),
                      _noteCard(
                        theme,
                        title: 'Surge note',
                        subtitle: rateCard.surgeMessage,
                      ),
                    ],
                  ],
                ),
              );
            },
            loading: () => const LinearProgressIndicator(minHeight: 2),
            error: (e, _) => _infoCard(theme, title: 'Failed to load rate card', subtitle: e.toString()),
          ),

          const SizedBox(height: 16),
          Text(
            'Bonus earning',
            style: theme.textTheme.titleSmall
                ?.copyWith(fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 10),
          _infoCard(
            theme,
            title: 'Complete more jobs, earn more',
            subtitle:
                'Peak hours and high-demand slots usually give better effective earnings. Check Incentives for live opportunities.',
          ),
          const SizedBox(height: 12),
          Text(
            'Customer tips',
            style: theme.textTheme.titleSmall
                ?.copyWith(fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 10),
          _infoCard(
            theme,
            title: 'Tips go into your weekly payout',
            subtitle:
                'If a customer adds a tip, it will reflect in your earnings and weekly payout. Keep ratings high to get more repeat customers.',
          ),
        ],
      ),
    );
  }

  Widget _actionCard(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required Color background,
    required Color foreground,
    required VoidCallback onTap,
    Widget? trailing,
  }) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: theme.colorScheme.outlineVariant.withValues(alpha: 0.35),
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: foreground.withValues(alpha: 0.10),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: foreground),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w900,
                      color: foreground,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: foreground.withValues(alpha: 0.85),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            if (trailing != null) ...[
              const SizedBox(width: 10),
              trailing,
            ]
          ],
        ),
      ),
    );
  }

  Widget _kvRow(ThemeData theme, String k, String v) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Expanded(
            child: Text(
              k,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Text(
            v,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }

  Widget _pill(BuildContext context, {required String label}) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: theme.colorScheme.outlineVariant.withValues(alpha: 0.35)),
      ),
      child: Text(
        label,
        style: theme.textTheme.labelSmall?.copyWith(fontWeight: FontWeight.w900),
      ),
    );
  }

  Widget _noteCard(ThemeData theme, {required String title, required String subtitle}) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.colorScheme.primaryContainer.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: theme.colorScheme.outlineVariant.withValues(alpha: 0.30)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: theme.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w900)),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w600,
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
