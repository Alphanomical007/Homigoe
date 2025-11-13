import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../shared/theme/app_text_styles.dart';
import '../../../../shared/widgets/analytics_cards.dart';
import '../../../notifications/presentation/pages/provider_notifications_page.dart';

/// Enhanced provider dashboard using new interactive analytics components
class ProviderDashboard extends ConsumerStatefulWidget {
  const ProviderDashboard({super.key});

  @override
  ConsumerState<ProviderDashboard> createState() => _ProviderDashboardState();
}

class _ProviderDashboardState extends ConsumerState<ProviderDashboard> {
  late final _DemoEarningsData _earningsData;

  @override
  void initState() {
    super.initState();
    _earningsData = _DemoEarningsData();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: colorScheme.surface,
      appBar: AppBar(
        backgroundColor: colorScheme.surface,
        elevation: 0,
        title: Text(
          'Dashboard',
          style: AppTextStyles.h5.copyWith(
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        actions: [
          Semantics(
            label: 'Refresh dashboard',
            enabled: true,
            child: IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: () => _refreshDashboard(),
              tooltip: 'Refresh data',
            ),
          ),
          Semantics(
            label: 'Notifications',
            enabled: true,
            child: IconButton(
              icon: const Icon(Icons.notifications_outlined),
              onPressed: () => _openNotifications(context),
              tooltip: 'Notifications',
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildWelcomeSection(),
              SizedBox(height: AppSpacing.xl),
              RealtimeEarningsCard(
                totalEarnings: _earningsData.totalEarnings,
                todayEarnings: _earningsData.todayEarnings,
                weeklyEarnings: _earningsData.weekEarnings,
                completedJobs: _earningsData.completedJobs,
                pendingJobs: _earningsData.pendingJobs,
                onWithdrawTap: () => _handleWithdraw(context),
              ),
              SizedBox(height: AppSpacing.xl),
              Text(
                'Performance Metrics',
                style: AppTextStyles.h6.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              SizedBox(height: AppSpacing.md),
              _buildAnalyticsRow1(context),
              SizedBox(height: AppSpacing.lg),
              _buildAnalyticsRow2(context),
              SizedBox(height: AppSpacing.xl),
              _buildQuickActionsSection(context),
              SizedBox(height: AppSpacing.xxl),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWelcomeSection() {
    final name = _earningsData.providerName;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Welcome back, ${name.split(' ').first}! 👋',
          style: AppTextStyles.h4.copyWith(
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        SizedBox(height: AppSpacing.sm),
        Text(
          'Here\'s your performance overview',
          style: AppTextStyles.bodyMedium.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildAnalyticsRow1(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          SizedBox(
            width: _getCardWidth(context),
            child: AnalyticsCard(
              title: 'Weekly Revenue',
              value: '₹${_earningsData.weeklyRevenue}',
              subtitle: 'This week total',
              icon: Icons.trending_up,
              accentColor: Colors.green,
              percentChange: 12.5,
              isPositive: true,
              onTap: () => _showRevenueDetails(context),
            ),
          ),
          SizedBox(width: AppSpacing.md),
          SizedBox(
            width: _getCardWidth(context),
            child: AnalyticsCard(
              title: 'Monthly Bookings',
              value: '${_earningsData.monthlyBookings}',
              subtitle: 'Total this month',
              icon: Icons.calendar_today,
              accentColor: Colors.blue,
              percentChange: 8.3,
              isPositive: true,
              onTap: () => _showBookingsDetails(context),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAnalyticsRow2(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          SizedBox(
            width: _getCardWidth(context),
            child: AnalyticsCard(
              title: 'Rating',
              value: '${_earningsData.rating}',
              subtitle: '${_earningsData.reviews} reviews',
              icon: Icons.star,
              accentColor: Colors.amber,
              onTap: () => _showRatingDetails(context),
            ),
          ),
          SizedBox(width: AppSpacing.md),
          SizedBox(
            width: _getCardWidth(context),
            child: AnalyticsCard(
              title: 'Completion Rate',
              value: '${_earningsData.completionRate}%',
              subtitle: 'Jobs completed',
              icon: Icons.check_circle,
              accentColor: Colors.purple,
              percentChange: -2.1,
              isPositive: false,
              onTap: () => _showCompletionDetails(context),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActionsSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Quick Actions',
          style: AppTextStyles.h6.copyWith(
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        SizedBox(height: AppSpacing.md),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _buildQuickActionButton(
                label: 'View Earnings',
                icon: Icons.trending_up,
                color: Colors.green,
              ),
              SizedBox(width: AppSpacing.md),
              _buildQuickActionButton(
                label: 'My Services',
                icon: Icons.business_center,
                color: Colors.blue,
              ),
              SizedBox(width: AppSpacing.md),
              _buildQuickActionButton(
                label: 'Bookings',
                icon: Icons.calendar_today,
                color: Colors.purple,
              ),
              SizedBox(width: AppSpacing.md),
              _buildQuickActionButton(
                label: 'Profile',
                icon: Icons.person,
                color: Colors.orange,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildQuickActionButton({
    required String label,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.md,
      ),
      decoration: BoxDecoration(
        border: Border.all(
          color: color.withValues(alpha: 0.3),
          width: 2,
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 20),
          SizedBox(width: AppSpacing.sm),
          Text(
            label,
            style: AppTextStyles.labelMedium.copyWith(
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  double _getCardWidth(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    return (screenWidth - AppSpacing.md * 2 - AppSpacing.md) / 2;
  }

  void _handleWithdraw(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Withdraw request initiated'),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _showRevenueDetails(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Revenue details - Coming soon')),
    );
  }

  void _showBookingsDetails(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Bookings details - Coming soon')),
    );
  }

  void _showRatingDetails(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Rating details - Coming soon')),
    );
  }

  void _showCompletionDetails(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Completion details - Coming soon')),
    );
  }

  void _refreshDashboard() {
    setState(() {
      _earningsData = _DemoEarningsData();
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Dashboard refreshed'),
        duration: Duration(seconds: 1),
      ),
    );
  }

  void _openNotifications(BuildContext context) {
    Navigator.of(context).pushNamed(ProviderNotificationsPage.routeName);
  }
}

/// Demo earnings data - in production, fetch from Firestore
class _DemoEarningsData {
  final String providerName = 'John Doe';
  final double totalEarnings = 15250.50;
  final double todayEarnings = 450.00;
  final double weekEarnings = 3200.00;
  final double weeklyRevenue = 3200.00;
  final int monthlyBookings = 48;
  final double rating = 4.8;
  final int reviews = 124;
  final int completedJobs = 145;
  final int pendingJobs = 5;
  final double completionRate = 96.7;
}
