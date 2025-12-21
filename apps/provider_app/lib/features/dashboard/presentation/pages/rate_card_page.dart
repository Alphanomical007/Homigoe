
import 'package:flutter/material.dart';
import '../../../../shared/theme/design_tokens.dart';
import '../../../../shared/widgets/cards/modern_card.dart';

class RateCardPage extends StatelessWidget {
  const RateCardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Rate Card'),
        backgroundColor: DesignTokens.background,
        scrolledUnderElevation: 0,
      ),
      backgroundColor: DesignTokens.background,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            _buildSurgeIndicator(context),
            const SizedBox(height: 24),
            _buildSection(context, 'Base Fare', Icons.local_taxi, [
              _buildRateItem(context, 'Minimum Fare', '₹40', 'Includes first 2 km'),
              _buildRateItem(context, 'Per KM Charge', '₹10 / km', 'After 2 km'),
            ]),
            const SizedBox(height: 16),
            _buildSection(context, 'Wait Time', Icons.timer, [
              _buildRateItem(context, 'First 5 mins', 'Free', 'Grace period'),
              _buildRateItem(context, 'After 5 mins', '₹2 / min', 'Per minute'),
            ]),
             const SizedBox(height: 16),
            _buildSection(context, 'Cancellations', Icons.cancel, [
              _buildRateItem(context, 'Customer Cancel', '₹20', 'After 3 mins'),
              _buildRateItem(context, 'No Show', '₹30', 'After arriving'),
            ]),
          ],
        ),
      ),
    );
  }

  Widget _buildSurgeIndicator(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF673AB7).withValues(alpha: 0.1), // Purple tint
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
                  'Demand is High',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF673AB7),
                      ),
                ),
                Text(
                  '1.2x Surge pricing is active',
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
              '1.2x',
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
