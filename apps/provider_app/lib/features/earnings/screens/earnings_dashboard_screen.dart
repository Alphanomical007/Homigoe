import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../authentication/domain/providers/auth_providers.dart';
import '../providers/earnings_provider.dart';
import '../widgets/earnings_overview_card.dart';
import '../widgets/earnings_chart.dart';
import '../widgets/performance_metrics_card.dart';
import '../widgets/top_services_card.dart';
import '../widgets/quick_actions_card.dart';
import '../widgets/recent_withdrawals_card.dart';
import '../../../shared/theme/design_tokens.dart';

/// Provider Earnings Dashboard Screen
/// 
/// This screen shows comprehensive earnings information including:
/// - Total earnings and pending amounts
/// - Monthly earnings chart
/// - Performance metrics (ratings, completion rate)
/// - Top performing services
/// - Quick withdrawal actions
/// - Recent withdrawal history
class EarningsDashboardScreen extends ConsumerStatefulWidget {
  const EarningsDashboardScreen({super.key});

  @override
  ConsumerState<EarningsDashboardScreen> createState() => _EarningsDashboardScreenState();
}

class _EarningsDashboardScreenState extends ConsumerState<EarningsDashboardScreen> {
  bool _showChart = true;

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);
    final String providerId = ref.watch(currentProviderIdProvider);

    final bool isAuthLoading = authState.maybeWhen(
      initial: () => true,
      loading: () => true,
      orElse: () => false,
    );

    if (isAuthLoading) {
      return Scaffold(
        backgroundColor: DesignTokens.background,
        appBar: _buildAppBar(enableActions: false, providerId: providerId),
        body: const Center(
          child: CircularProgressIndicator(color: DesignTokens.primary),
        ),
      );
    }

    if (providerId.isEmpty) {
      return Scaffold(
        backgroundColor: DesignTokens.background,
        appBar: _buildAppBar(enableActions: false, providerId: providerId),
        body: const _AuthRequiredView(),
      );
    }

    final earningsAsync = ref.watch(earningsStreamProvider(providerId));
    final summaryAsync = ref.watch(earningsSummaryProvider(providerId));
    final performanceAsync = ref.watch(performanceMetricsProvider(providerId));

    return Scaffold(
      backgroundColor: DesignTokens.background,
      appBar: _buildAppBar(enableActions: true, providerId: providerId),
      body: SafeArea(
        top: false,
        child: RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(earningsStreamProvider(providerId));
            ref.invalidate(earningsSummaryProvider(providerId));
            ref.invalidate(performanceMetricsProvider(providerId));
          },
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
              // Earnings Overview Card
              earningsAsync.when(
                data: (earnings) => EarningsOverviewCard(earnings: earnings),
                loading: () => const _LoadingCard(),
                error: (error, stack) => _ErrorCard(
                  message: 'Failed to load earnings: $error',
                  onRetry: () => ref.invalidate(earningsStreamProvider(providerId)),
                ),
              ),

              const SizedBox(height: 16),

              // Performance Metrics or Chart
              if (_showChart) ...[
                earningsAsync.when(
                  data: (earnings) => EarningsChart(earnings: earnings),
                  loading: () => const _LoadingCard(),
                  error: (error, stack) => _ErrorCard(
                    message: 'Failed to load chart data: $error',
                    onRetry: () => ref.invalidate(earningsStreamProvider(providerId)),
                  ),
                ),
              ] else ...[
                performanceAsync.when(
                  data: (performance) => PerformanceMetricsCard(metrics: performance),
                  loading: () => const _LoadingCard(),
                  error: (error, stack) => _ErrorCard(
                    message: 'Failed to load performance data: $error',
                    onRetry: () => ref.invalidate(performanceMetricsProvider(providerId)),
                  ),
                ),
              ],

              const SizedBox(height: 16),

              // Quick Actions Card
              earningsAsync.when(
                data: (earnings) => QuickActionsCard(
                  earnings: earnings,
                  providerId: providerId,
                ),
                loading: () => const _LoadingCard(),
                error: (error, stack) => const SizedBox.shrink(),
              ),

              const SizedBox(height: 16),

              // Top Services Card
              earningsAsync.when(
                data: (earnings) => TopServicesCard(earnings: earnings),
                loading: () => const _LoadingCard(),
                error: (error, stack) => const SizedBox.shrink(),
              ),

              const SizedBox(height: 16),

              // Recent Withdrawals Card
              summaryAsync.when(
                data: (summary) => RecentWithdrawalsCard(
                  withdrawals: summary['recentWithdrawals'] ?? [],
                ),
                loading: () => const _LoadingCard(),
                error: (error, stack) => const SizedBox.shrink(),
              ),

              const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'earnings-withdraw-fab',
        onPressed: () => _showWithdrawBottomSheet(context),
        backgroundColor: DesignTokens.secondary,
        foregroundColor: DesignTokens.textOnPrimary,
        icon: const Icon(Icons.account_balance_wallet),
        label: const Text('Withdraw'),
      ),
    );
  }

  AppBar _buildAppBar({required bool enableActions, required String providerId}) {
    return AppBar(
      title: Text(
        'Earnings Dashboard',
        style: DesignTokens.headlineSmall.copyWith(
          color: DesignTokens.textHigh,
          fontWeight: FontWeight.w600,
        ),
      ),
      backgroundColor: DesignTokens.surface,
      elevation: 0,
      actions: enableActions
          ? [
              IconButton(
                icon: Icon(
                  _showChart ? Icons.view_list : Icons.show_chart,
                  color: DesignTokens.primary,
                ),
                onPressed: () {
                  setState(() {
                    _showChart = !_showChart;
                  });
                },
                tooltip: _showChart ? 'Show List View' : 'Show Chart View',
              ),
              IconButton(
                icon: const Icon(
                  Icons.refresh,
                  color: DesignTokens.primary,
                ),
                onPressed: () {
                  ref.invalidate(earningsStreamProvider(providerId));
                  ref.invalidate(earningsSummaryProvider(providerId));
                  ref.invalidate(performanceMetricsProvider(providerId));
                },
                tooltip: 'Refresh',
              ),
            ]
          : null,
    );
  }

  void _showWithdrawBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
          color: DesignTokens.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle bar
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: 20),
              decoration: BoxDecoration(
                color: DesignTokens.borderSubtle,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            
            Text(
              'Withdraw Earnings',
              style: DesignTokens.headlineMedium.copyWith(
                color: DesignTokens.textHigh,
              ),
              textAlign: TextAlign.center,
            ),
            
            const SizedBox(height: 16),
            
            Text(
              'Withdrawals are currently disabled in this build. Please contact support to process a payout.',
              style: DesignTokens.bodyMedium.copyWith(
                color: DesignTokens.textMedium,
              ),
              textAlign: TextAlign.center,
            ),
            
            const SizedBox(height: 24),
            
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: DesignTokens.primary,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Got it'),
              ),
            ),
            
            SizedBox(height: MediaQuery.of(context).padding.bottom),
          ],
        ),
      ),
    );
  }
}

/// Loading card widget for consistent loading states
class _LoadingCard extends StatelessWidget {
  const _LoadingCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 120,
      decoration: BoxDecoration(
        color: DesignTokens.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: DesignTokens.border),
      ),
      child: const Center(
        child: CircularProgressIndicator(
          color: DesignTokens.primary,
        ),
      ),
    );
  }
}

/// Error card widget for consistent error states
class _ErrorCard extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorCard({
    required this.message,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: DesignTokens.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: DesignTokens.error.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          Icon(
            Icons.error_outline,
            color: DesignTokens.error,
            size: 32,
          ),
          const SizedBox(height: 8),
          Text(
            'Oops! Something went wrong',
            style: DesignTokens.bodyMedium.copyWith(
              fontWeight: FontWeight.w600,
              color: DesignTokens.textHigh,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            message,
            style: DesignTokens.bodySmall.copyWith(
              color: DesignTokens.textMuted,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          ElevatedButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh, size: 16),
            label: const Text('Retry'),
            style: ElevatedButton.styleFrom(
              backgroundColor: DesignTokens.error,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              textStyle: DesignTokens.bodySmall,
            ),
          ),
        ],
      ),
    );
  }
}

class _AuthRequiredView extends StatelessWidget {
  const _AuthRequiredView();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.lock_outline,
              color: DesignTokens.textMuted,
              size: 48,
            ),
            const SizedBox(height: 16),
            Text(
              'Sign in to view earnings',
              style: DesignTokens.titleLarge.copyWith(color: DesignTokens.textHigh),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'We will show your latest earnings, performance metrics, and withdrawals once you are logged in.',
              style: DesignTokens.bodyMedium.copyWith(color: DesignTokens.textMuted),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
