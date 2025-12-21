
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:provider_app/features/dashboard/presentation/providers/dashboard_providers.dart';
import 'package:provider_app/shared/theme/design_tokens.dart';
import 'package:provider_app/shared/widgets/cards/modern_card.dart';
import 'package:provider_app/shared/widgets/buttons/primary_button.dart';

class ProviderEarningsPage extends ConsumerWidget {
  const ProviderEarningsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dashboardStats = ref.watch(dashboardStatsProvider);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: CustomScrollView(
        slivers: [
          // Header
           SliverAppBar(
            backgroundColor: DesignTokens.background,
            title: const Text('Earnings', style: TextStyle(fontWeight: FontWeight.bold)),
            centerTitle: false,
            floating: true,
            actions: [
              IconButton(
                icon: const Icon(Icons.help_outline_rounded),
                onPressed: () {
                   // Show help/info
                },
              ),
            ],
          ),

          // Main Earnings Summary & Chart
          SliverToBoxAdapter(
            child: dashboardStats.when(
              data: (stats) => Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    // Total Earnings Banner
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            colorScheme.primary,
                            colorScheme.primary.withValues(alpha: 0.8),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(
                            color: colorScheme.primary.withValues(alpha: 0.3),
                            blurRadius: 12,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'This Week',
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: colorScheme.onPrimary.withValues(alpha: 0.8),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            NumberFormat.currency(symbol: '₹', decimalDigits: 0)
                                .format(stats.weeklyEarnings),
                            style: theme.textTheme.displaySmall?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: colorScheme.onPrimary,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                               color: Colors.white.withValues(alpha: 0.2),
                               borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  stats.weeklyGrowth >= 0 ? Icons.trending_up : Icons.trending_down,
                                  color: Colors.white,
                                  size: 16,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  '${stats.weeklyGrowth >= 0 ? '+' : ''}${stats.weeklyGrowth.toStringAsFixed(1)}% vs last week',
                                  style: theme.textTheme.labelMedium?.copyWith(color: Colors.white),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    
                    const SizedBox(height: 24),
                    
                    // Chart
                    Padding(
                       padding: const EdgeInsets.symmetric(horizontal: 8),
                       child: Column(
                         crossAxisAlignment: CrossAxisAlignment.start,
                         children: [
                           Text(
                             'Earnings Trend',
                             style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
                           ),
                           const SizedBox(height: 16),
                           AspectRatio(
                             aspectRatio: 1.5,
                             child: _EarningsChart(dailyEarnings: stats.dailyEarnings),
                           ),
                         ],
                       ),
                    ),
                  ],
                ),
              ),
              loading: () => const Padding(
                padding: EdgeInsets.all(32.0),
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (err, stack) => Padding(
                padding: const EdgeInsets.all(16.0),
                child: Center(child: Text('Error loading stats: $err')),
              ),
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 16)),

          // Stats Grid
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            sliver: SliverGrid.count(
              crossAxisCount: 2,
              mainAxisSpacing: 16,
              crossAxisSpacing: 16,
              childAspectRatio: 1.4,
              children: [
                 dashboardStats.when(
                  data: (stats) => _StatCard(
                    label: 'Today',
                    value: '₹${stats.earningsToday.toStringAsFixed(0)}',
                    icon: Icons.today,
                    color: Colors.blue,
                  ),
                  loading: () => const SizedBox(),
                  error: (_,__) => const SizedBox(),
                ),
                dashboardStats.when(
                   data: (stats) => _StatCard(
                    label: 'This Month',
                    value: '₹${stats.monthlyEarnings.toStringAsFixed(0)}',
                    icon: Icons.calendar_view_month,
                    color: Colors.purple,
                  ),
                   loading: () => const SizedBox(),
                  error: (_,__) => const SizedBox(),
                ),
                 dashboardStats.when(
                   data: (stats) => _StatCard(
                    label: 'Jobs Done',
                    value: '${stats.jobsCompleted}',
                    icon: Icons.work_outline,
                    color: Colors.orange,
                  ),
                   loading: () => const SizedBox(),
                  error: (_,__) => const SizedBox(),
                ),
                 dashboardStats.when(
                   data: (stats) => _StatCard(
                    label: 'Tips',
                    value: '₹0', // Placeholder as not in stats yet
                    icon: Icons.favorite_border,
                    color: Colors.pink,
                  ),
                   loading: () => const SizedBox(),
                  error: (_,__) => const SizedBox(),
                ),
              ],
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 32)),

          // Recent Activity Header
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Recent Payouts',
                    style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
                  ),
                  TextButton(
                    onPressed: () {},
                    child: const Text('See All'),
                  ),
                ],
              ),
            ),
          ),
          
          // Recent Activity List (Mock)
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                return ListTile(
                   leading: CircleAvatar(
                     backgroundColor: Colors.green.withValues(alpha: 0.1),
                     child: const Icon(Icons.arrow_downward, color: Colors.green, size: 20),
                   ),
                   title: Text(
                     'Weekly Payout',
                     style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                   ),
                   subtitle: Text(
                     DateFormat('MMM d, yyyy').format(DateTime.now().subtract(Duration(days: index * 7))),
                     style: theme.textTheme.bodySmall,
                   ),
                   trailing: Text(
                     '+ ₹${(index + 1) * 2500}',
                     style: theme.textTheme.bodyMedium?.copyWith(
                       fontWeight: FontWeight.bold,
                       color: Colors.green,
                     ),
                   ),
                );
              },
              childCount: 3,
            ),
          ),
          
          const SliverToBoxAdapter(child: SizedBox(height: 32)), // Bottom padding matching Dashboard
        ],
      ),
    );
  }
}

class _EarningsChart extends StatelessWidget {
  final List<double> dailyEarnings;

  const _EarningsChart({required this.dailyEarnings});

  @override
  Widget build(BuildContext context) {
    if (dailyEarnings.isEmpty) {
        return const Center(child: Text("No data available"));
    }

    // Identify max for scaling
    double maxY = 100;
    if (dailyEarnings.isNotEmpty) {
      maxY = dailyEarnings.reduce((curr, next) => curr > next ? curr : next);
      if (maxY == 0) maxY = 100;
    }
    // Add some buffer
    maxY = maxY * 1.2;

    final colorScheme = Theme.of(context).colorScheme;
    final dayLabels = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

    return BarChart(
      BarChartData(
        alignment: BarChartAlignment.spaceAround,
        maxY: maxY,
        barTouchData: BarTouchData(
          enabled: true,
          touchTooltipData: BarTouchTooltipData(
            // tooltipBgColor: colorScheme.surfaceVariant, // Deprecated in some versions? Checks...
            // Using modern API if possible, else generic
             getTooltipItem: (group, groupIndex, rod, rodIndex) {
               return BarTooltipItem(
                 '₹${rod.toY.toInt()}',
                 const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
               );
             },
          ),
        ),
        titlesData: FlTitlesData(
          show: true,
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) {
                final index = value.toInt();
                if (index < 0 || index >= dayLabels.length) return const SizedBox();
                return Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    dayLabels[index],
                    style: TextStyle(
                      color: colorScheme.onSurfaceVariant,
                      fontSize: 10,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                );
              },
              reservedSize: 30,
            ),
          ),
          leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        gridData: const FlGridData(show: false),
        borderData: FlBorderData(show: false),
        barGroups: List.generate(dailyEarnings.length, (index) {
           return BarChartGroupData(
             x: index,
             barRods: [
               BarChartRodData(
                 toY: dailyEarnings[index],
                 color: colorScheme.primary,
                 width: 12,
                 borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                 backDrawRodData: BackgroundBarChartRodData(
                   show: true,
                   toY: maxY,
                   color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
                 ),
               ),
             ],
           );
        }),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Theme.of(context).dividerColor.withValues(alpha: 0.1)),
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
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          Column(
             crossAxisAlignment: CrossAxisAlignment.start,
             children: [
               Text(
                 value,
                 style: Theme.of(context).textTheme.titleLarge?.copyWith(
                   fontWeight: FontWeight.bold,
                 ),
               ),
               Text(
                 label,
                 style: Theme.of(context).textTheme.bodySmall?.copyWith(
                   color: Theme.of(context).colorScheme.onSurfaceVariant,
                 ),
               ),
             ],
          ),
        ],
      ),
    );
  }
}
