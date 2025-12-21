
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:provider_app/features/dashboard/presentation/providers/dashboard_providers.dart';
import 'package:provider_app/features/dashboard/presentation/widgets/earnings_chart.dart';
import 'package:provider_app/shared/theme/design_tokens.dart';
import 'package:provider_app/shared/widgets/cards/modern_card.dart';
import 'package:provider_app/shared/widgets/buttons/primary_button.dart';

import '../../../dashboard/presentation/pages/incentives_page.dart';
import '../../../dashboard/presentation/pages/rate_card_page.dart';

class ProviderEarningsPage extends ConsumerWidget {
  const ProviderEarningsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dashboardStats = ref.watch(dashboardStatsProvider);

    return Scaffold(
      backgroundColor: DesignTokens.background,
      appBar: AppBar(
        title: const Text('Earnings'),
        backgroundColor: DesignTokens.background,
        automaticallyImplyLeading: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
             // Metrics Cards (Incentives & Rate Card)
            Row(
              children: [
                Expanded(
                  child: _QuickActionCard(
                    icon: Icons.currency_rupee_rounded,
                    color: Colors.orange,
                    label: 'Incentives & Guarantees',
                    onTap: () {
                         Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => const IncentivesPage()),
                        );
                    },
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _QuickActionCard(
                    icon: Icons.receipt_long_rounded,
                    color: Colors.purple,
                    label: 'Rate Card',
                    onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => const RateCardPage()),
                        );
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Weekly Earnings Card
            ModernCard(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                   Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Total earnings',
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                                ),
                          ),
                          const SizedBox(height: 4),
                          dashboardStats.when(
                            data: (stats) => Text(
                              '₹${stats.weeklyEarnings.toStringAsFixed(0)}',
                              style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                            ),
                            loading: () => const Text('...'),
                            error: (_, __) => const Text('₹0'),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'This week',
                             style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                                ),
                          ),
                        ],
                      ),
                       Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.primaryContainer,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.face, 
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF8E1), // Light yellow
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.emoji_events, color: Colors.amber),
                        const SizedBox(width: 8),
                         Expanded(
                           child: Text(
                            'Do well today! Have a great day!',
                             style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color: Colors.brown,
                                  fontWeight: FontWeight.w500,
                                ),
                           ),
                         ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Payout Section
            ModernCard(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Last week's payout",
                         style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                                ),
                      ),
                      const Icon(Icons.chevron_right, color: Colors.grey),
                    ],
                  ),
                   const SizedBox(height: 8),
                   dashboardStats.when(
                      data: (stats) => Text(
                        '₹${(stats.weeklyEarnings * 0.8).toStringAsFixed(0)}', // Dummy logic for payout
                        style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      loading: () => const Text('...'),
                      error: (_, __) => const Text('₹0'),
                    ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      const Icon(Icons.check_circle, color: Colors.green, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Payout transferred to bank account: May 15, 07:40 AM',
                           style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                                ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Center(
                    child: TextButton(
                      onPressed: () {
                         // Open History
                      },
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Payout history',
                            style: TextStyle(
                              color: Colors.orange.shade800,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Icon(Icons.chevron_right, color: Colors.orange.shade800, size: 16),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),
            // Daily/Weekly Tabs (Visual only for now)
             Row(
                children: [
                  Expanded(
                    child: Column(
                      children: [
                        Text(
                          'Day view',
                          style: TextStyle(
                            color: Colors.orange.shade800,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(height: 3, color: Colors.orange.shade800),
                      ],
                    ),
                  ),
                   Expanded(
                    child: Column(
                      children: [
                         Text(
                          'Week view',
                          style: TextStyle(
                            color: Colors.grey.shade600,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(height: 3, color: Colors.transparent),
                      ],
                    ),
                  ),
                ],
             ),
             
             // Daily List
             ListView.separated(
               shrinkWrap: true,
               physics: const NeverScrollableScrollPhysics(),
               itemCount: 3,
               separatorBuilder: (_,__) => const Divider(),
               itemBuilder: (context, index) {
                 return ListTile(
                   contentPadding: EdgeInsets.zero,
                   title: Text(
                     DateFormat('EEE, d MMM').format(DateTime.now().subtract(Duration(days: index))),
                     style: const TextStyle(fontWeight: FontWeight.w500),
                   ),
                   subtitle: const Text('00m on duty'),
                   trailing: Row(
                     mainAxisSize: MainAxisSize.min,
                     children: [
                        Text(
                          '₹${(index == 0 ? 0 : 260)}', 
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        const Icon(Icons.chevron_right, size: 16),
                     ],
                   ),
                 );
               },
             ),
             
             const SizedBox(height: 100),
          ],
        ),
      ),
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 50),
        child: FloatingActionButton.extended(
          onPressed: () {
            showModalBottomSheet(
              context: context,
              builder: (context) => Container(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.check_circle, color: Colors.green, size: 48),
                    const SizedBox(height: 16),
                    const Text('Withdrawal Successful', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    const Text('Amount will be credited within 24 hours.'),
                    const SizedBox(height: 24),
                    PrimaryButton(label: 'Done', onPressed: () => Navigator.pop(context)),
                  ],
                ),
              ),
            );
          },
          label: const Text('Withdraw'),
          icon: const Icon(Icons.account_balance_wallet),
          backgroundColor: Theme.of(context).colorScheme.primary,
          foregroundColor: Theme.of(context).colorScheme.onPrimary,
        ),
      ),
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  final VoidCallback onTap;

  const _QuickActionCard({
    required this.icon,
    required this.color,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
       borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
        decoration: BoxDecoration(
          color: DesignTokens.cardBackground,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: DesignTokens.outline),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 32),
            ),
             const SizedBox(height: 12),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ),
    );
  }
}


