
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../shared/theme/design_tokens.dart';
import '../../../../shared/widgets/cards/modern_card.dart';
import '../providers/dashboard_providers.dart';
import '../../domain/models/provider_rate_card.dart';

class RateCardPage extends ConsumerWidget {
  const RateCardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rateCardAsync = ref.watch(providerRateCardProvider);
    final ProviderRateCard? rateCard = rateCardAsync.asData?.value;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Rate Card'),
        backgroundColor: DesignTokens.background,
        scrolledUnderElevation: 0,
      ),
      backgroundColor: DesignTokens.background,
      body: rateCardAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, __) => Padding(
          padding: const EdgeInsets.all(20),
          child: ModernCard(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Icon(Icons.error_outline, color: DesignTokens.error),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Failed to load rate card. Please try again.',
                    style: DesignTokens.bodyMedium.copyWith(color: DesignTokens.textHigh),
                  ),
                ),
              ],
            ),
          ),
        ),
        data: (_) {
          if (rateCard == null) {
            return Padding(
              padding: const EdgeInsets.all(20),
              child: ModernCard(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Icon(Icons.receipt_long_outlined, color: DesignTokens.textMuted),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Rate card not configured yet.',
                        style: DesignTokens.bodyMedium.copyWith(color: DesignTokens.textHigh),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                _buildSurgeIndicatorFromConfig(context, rateCard),
                const SizedBox(height: 24),
                _buildSection(context, 'Base Fare', Icons.local_taxi, [
                  _buildRateItem(
                    context,
                    'Minimum Fare',
                    _money(rateCard.currency, rateCard.minimumFare),
                    'Includes first ${_fmt(rateCard.includedKm)} km',
                  ),
                  _buildRateItem(
                    context,
                    'Per KM Charge',
                    '${_money(rateCard.currency, rateCard.perKmCharge)} / km',
                    'After ${_fmt(rateCard.includedKm)} km',
                  ),
                ]),
                const SizedBox(height: 16),
                _buildSection(context, 'Wait Time', Icons.timer, [
                  _buildRateItem(
                    context,
                    'First ${_fmt(rateCard.waitFreeMinutes)} mins',
                    'Free',
                    'Grace period',
                  ),
                  _buildRateItem(
                    context,
                    'After ${_fmt(rateCard.waitFreeMinutes)} mins',
                    '${_money(rateCard.currency, rateCard.waitPerMinCharge)} / min',
                    'Per minute',
                  ),
                ]),
                const SizedBox(height: 16),
                _buildSection(context, 'Cancellations', Icons.cancel, [
                  _buildRateItem(
                    context,
                    'Customer Cancel',
                    _money(rateCard.currency, rateCard.customerCancelFee),
                    'After 3 mins',
                  ),
                  _buildRateItem(
                    context,
                    'No Show',
                    _money(rateCard.currency, rateCard.noShowFee),
                    'After arriving',
                  ),
                ]),
              ],
            ),
          );
        },
      ),
    );
  }

  static String _fmt(double value) {
    if (value % 1 == 0) return value.toStringAsFixed(0);
    return value.toStringAsFixed(1);
  }

  static String _money(String currency, double amount) {
    final String symbol = currency == 'INR' ? '₹' : currency;
    if (amount % 1 == 0) return '$symbol${amount.toStringAsFixed(0)}';
    return '$symbol${amount.toStringAsFixed(2)}';
  }

  Widget _buildSurgeIndicatorFromConfig(BuildContext context, ProviderRateCard config) {
    final bool active = config.surgeActive;
    final double mult = config.surgeMultiplier;
    final String label = '${_fmt(mult)}x';
    final String subtitle = active ? '$label Surge pricing is active' : 'Surge pricing is not active';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF673AB7).withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF673AB7).withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFF673AB7),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.bolt, color: Colors.white, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  config.surgeMessage.isNotEmpty ? config.surgeMessage : 'Demand Update',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF673AB7),
                      ),
                ),
                Text(
                  subtitle,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: DesignTokens.textMuted,
                      ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFF673AB7),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              label,
              style: DesignTokens.labelMedium.copyWith(color: Colors.white, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSection(BuildContext context, String title, IconData icon, List<Widget> children) {
    return ModernCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 20, color: Theme.of(context).colorScheme.primary),
              const SizedBox(width: 12),
              Text(
                title,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: DesignTokens.textHigh,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(height: 1),
          const SizedBox(height: 16),
          ...children,
        ],
      ),
    );
  }

  Widget _buildRateItem(BuildContext context, String label, String value, String subtitle) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: DesignTokens.textHigh,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                 subtitle,
                 style: Theme.of(context).textTheme.bodySmall?.copyWith(
                   color: DesignTokens.textMuted,
                   fontSize: 12,
                 ),
              ),
            ],
          ),
          Text(
            value,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: DesignTokens.textHigh,
                ),
          ),
        ],
      ),
    );
  }
}
