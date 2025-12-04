import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../shared/theme/app_text_styles.dart';
import '../empty_states/presentation/widgets/empty_state_widgets.dart';

/// Demo page showcasing all empty state variations
class EmptyStatesDemo extends StatelessWidget {
  const EmptyStatesDemo({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          'Empty States Demo',
          style: AppTextStyles.h4.copyWith(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildEmptyStateCard(
            context,
            'No Services Available',
            NoServicesEmptyState(
              onRefresh: () => _showSnackBar(context, 'Refreshing services...'),
              onExplore: () => _showSnackBar(context, 'Exploring other areas...'),
            ),
          ),
          
          _buildEmptyStateCard(
            context,
            'No Upcoming Bookings',
            NoBookingsEmptyState(
              isUpcoming: true,
              onBrowseServices: () => _showSnackBar(context, 'Browsing services...'),
            ),
          ),
          
          _buildEmptyStateCard(
            context,
            'No Booking History',
            NoBookingsEmptyState(
              isUpcoming: false,
              onBrowseServices: () => _showSnackBar(context, 'Browsing services...'),
            ),
          ),
          
          _buildEmptyStateCard(
            context,
            'No Search Results',
            NoSearchResultsEmptyState(
              searchQuery: 'Plumbing repair',
              onClearSearch: () => _showSnackBar(context, 'Clearing search...'),
              onBrowseAll: () => _showSnackBar(context, 'Browsing all services...'),
            ),
          ),
          
          _buildEmptyStateCard(
            context,
            'No Favorites Yet',
            NoFavoritesEmptyState(
              onBrowseServices: () => _showSnackBar(context, 'Discovering services...'),
            ),
          ),
          
          _buildEmptyStateCard(
            context,
            'Network Error',
            NetworkErrorEmptyState(
              onRetry: () => _showSnackBar(context, 'Retrying connection...'),
            ),
          ),
          
          _buildEmptyStateCard(
            context,
            'Coming Soon',
            ComingSoonEmptyState(
              title: 'Advanced Booking',
              description: 'Schedule recurring services and set preferences. Coming soon!',
              onNotifyMe: () => _showSnackBar(context, 'You will be notified!'),
            ),
          ),
          
          _buildEmptyStateCard(
            context,
            'Generic Error',
            ErrorEmptyState(
              title: 'Something Went Wrong',
              description: 'An unexpected error occurred. Please try again or contact support.',
              onRetry: () => _showSnackBar(context, 'Retrying...'),
            ),
          ),
          
          _buildEmptyStateCard(
            context,
            'Location Access Needed',
            LocationAccessEmptyState(
              onEnableLocation: () => _showSnackBar(context, 'Opening location settings...'),
              onManualLocation: () => _showSnackBar(context, 'Enter location manually...'),
            ),
          ),
          
          _buildEmptyStateCard(
            context,
            'Custom Empty State',
            EmptyStateWidget(
              icon: Icons.celebration,
              title: 'All Caught Up!',
              description: 'You have completed all your tasks. Take a well-deserved break!',
              iconColor: AppColors.success,
              actionText: 'Add New Task',
              onActionPressed: () => _showSnackBar(context, 'Adding new task...'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyStateCard(BuildContext context, String title, Widget emptyState) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              title,
              style: AppTextStyles.h5.copyWith(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          
          Container(
            height: 400,
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(16),
                bottomRight: Radius.circular(16),
              ),
            ),
            child: emptyState,
          ),
        ],
      ),
    );
  }

  void _showSnackBar(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      ),
    );
  }
}