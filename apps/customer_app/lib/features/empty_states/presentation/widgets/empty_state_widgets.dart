import 'package:flutter/material.dart';
import '../../../../shared/theme/design_tokens.dart';

/// Reusable empty state widget with customizable content
class EmptyStateWidget extends StatelessWidget {
  final IconData? icon;
  final String title;
  final String description;
  final String? actionText;
  final VoidCallback? onActionPressed;
  final Widget? customIllustration;
  final Color? iconColor;
  final double iconSize;
  final List<Widget>? additionalActions;

  const EmptyStateWidget({
    super.key,
    this.icon,
    required this.title,
    required this.description,
    this.actionText,
    this.onActionPressed,
    this.customIllustration,
    this.iconColor,
    this.iconSize = 80,
    this.additionalActions,
  }) : assert(icon != null || customIllustration != null, 
         'Either icon or customIllustration must be provided');

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Custom illustration or icon
            if (customIllustration != null)
              customIllustration!
            else if (icon != null)
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  color: (iconColor ?? DesignTokens.primary).withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  icon!,
                  size: iconSize,
                  color: iconColor ?? DesignTokens.primary,
                ),
              ),
            
            const SizedBox(height: 32),
            
            // Title
            Text(
              title,
              style: DesignTokens.headlineLarge.copyWith(
                color: DesignTokens.textHigh,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            
            const SizedBox(height: 12),
            
            // Description
            Text(
              description,
              style: DesignTokens.bodyLarge.copyWith(
                color: DesignTokens.textMuted,
                height: 1.5,
              ),
              textAlign: TextAlign.center,
            ),
            
            const SizedBox(height: 32),
            
            // Action button
            if (actionText != null && onActionPressed != null)
              SizedBox(
                width: 200,
                child: ElevatedButton(
                  onPressed: onActionPressed,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: DesignTokens.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    actionText!,
                    style: DesignTokens.labelLarge.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            
            // Additional actions
            if (additionalActions != null) ...[
              const SizedBox(height: 16),
              ...additionalActions!,
            ],
          ],
        ),
      ),
    );
  }
}

/// No services available empty state
class NoServicesEmptyState extends StatelessWidget {
  final VoidCallback? onRefresh;
  final VoidCallback? onExplore;

  const NoServicesEmptyState({
    super.key,
    this.onRefresh,
    this.onExplore,
  });

  @override
  Widget build(BuildContext context) {
    return EmptyStateWidget(
      icon: Icons.build_circle_outlined,
      title: 'No Services Available',
      description: 'We\'re working hard to bring services to your area. Check back soon or explore other categories.',
      actionText: 'Refresh',
      onActionPressed: onRefresh,
      iconColor: DesignTokens.primary,
      additionalActions: [
        if (onExplore != null)
          TextButton.icon(
            onPressed: onExplore,
            icon: const Icon(Icons.explore),
            label: const Text('Explore Other Areas'),
            style: TextButton.styleFrom(
              foregroundColor: DesignTokens.primary,
            ),
          ),
      ],
    );
  }
}

/// No bookings empty state
class NoBookingsEmptyState extends StatelessWidget {
  final VoidCallback? onBrowseServices;
  final bool isUpcoming;

  const NoBookingsEmptyState({
    super.key,
    this.onBrowseServices,
    this.isUpcoming = true,
  });

  @override
  Widget build(BuildContext context) {
    return EmptyStateWidget(
      customIllustration: _buildBookingIllustration(),
      title: isUpcoming ? 'No Upcoming Bookings' : 'No Booking History',
      description: isUpcoming 
          ? 'You don\'t have any upcoming bookings. Book a service to get started!'
          : 'You haven\'t booked any services yet. Discover amazing providers in your area.',
      actionText: 'Browse Services',
      onActionPressed: onBrowseServices,
    );
  }

  Widget _buildBookingIllustration() {
    return Stack(
      alignment: Alignment.center,
      children: [
        Container(
          width: 140,
          height: 140,
          decoration: BoxDecoration(
            color: DesignTokens.primary.withValues(alpha: 0.1),
            shape: BoxShape.circle,
          ),
        ),
        Container(
          width: 100,
          height: 100,
          decoration: BoxDecoration(
            color: DesignTokens.primary.withValues(alpha: 0.2),
            shape: BoxShape.circle,
          ),
        ),
        Icon(
          isUpcoming ? Icons.calendar_today_outlined : Icons.history,
          size: 60,
          color: DesignTokens.primary,
        ),
      ],
    );
  }
}

/// No search results empty state
class NoSearchResultsEmptyState extends StatelessWidget {
  final String searchQuery;
  final VoidCallback? onClearSearch;
  final VoidCallback? onBrowseAll;

  const NoSearchResultsEmptyState({
    super.key,
    required this.searchQuery,
    this.onClearSearch,
    this.onBrowseAll,
  });

  @override
  Widget build(BuildContext context) {
    return EmptyStateWidget(
      icon: Icons.search_off,
      title: 'No Results Found',
      description: 'We couldn\'t find any services matching "$searchQuery". Try different keywords or browse all services.',
      actionText: 'Browse All Services',
      onActionPressed: onBrowseAll,
      iconColor: DesignTokens.textMuted,
      additionalActions: [
        if (onClearSearch != null)
          TextButton.icon(
            onPressed: onClearSearch,
            icon: const Icon(Icons.clear),
            label: const Text('Clear Search'),
            style: TextButton.styleFrom(
              foregroundColor: DesignTokens.textMuted,
            ),
          ),
      ],
    );
  }
}

/// No favorites empty state
class NoFavoritesEmptyState extends StatelessWidget {
  final VoidCallback? onBrowseServices;

  const NoFavoritesEmptyState({
    super.key,
    this.onBrowseServices,
  });

  @override
  Widget build(BuildContext context) {
    return EmptyStateWidget(
      customIllustration: _buildFavoritesIllustration(),
      title: 'No Favorites Yet',
      description: 'Save your favorite providers and services for quick access. Start exploring and add your favorites!',
      actionText: 'Discover Services',
      onActionPressed: onBrowseServices,
    );
  }

  Widget _buildFavoritesIllustration() {
    return Stack(
      alignment: Alignment.center,
      children: [
        Container(
          width: 140,
          height: 140,
          decoration: BoxDecoration(
            color: DesignTokens.error.withValues(alpha: 0.1),
            shape: BoxShape.circle,
          ),
        ),
        Icon(
          Icons.favorite_border,
          size: 70,
          color: DesignTokens.error,
        ),
        Positioned(
          top: 20,
          right: 30,
          child: Icon(
            Icons.add_circle,
            size: 30,
            color: DesignTokens.primary,
          ),
        ),
      ],
    );
  }
}

/// Network error empty state
class NetworkErrorEmptyState extends StatelessWidget {
  final VoidCallback? onRetry;
  final String? customMessage;

  const NetworkErrorEmptyState({
    super.key,
    this.onRetry,
    this.customMessage,
  });

  @override
  Widget build(BuildContext context) {
    return EmptyStateWidget(
      customIllustration: _buildNetworkIllustration(),
      title: 'Connection Problem',
      description: customMessage ?? 'Unable to connect to the internet. Please check your connection and try again.',
      actionText: 'Try Again',
      onActionPressed: onRetry,
    );
  }

  Widget _buildNetworkIllustration() {
    return Stack(
      alignment: Alignment.center,
      children: [
        Container(
          width: 140,
          height: 140,
          decoration: BoxDecoration(
            color: DesignTokens.error.withValues(alpha: 0.1),
            shape: BoxShape.circle,
          ),
        ),
        Icon(
          Icons.wifi_off,
          size: 70,
          color: DesignTokens.error,
        ),
        Positioned(
          bottom: 25,
          right: 25,
          child: Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: DesignTokens.error,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.close,
              color: Colors.white,
              size: 16,
            ),
          ),
        ),
      ],
    );
  }
}

/// Coming soon empty state
class ComingSoonEmptyState extends StatelessWidget {
  final String title;
  final String? description;
  final VoidCallback? onNotifyMe;

  const ComingSoonEmptyState({
    super.key,
    required this.title,
    this.description,
    this.onNotifyMe,
  });

  @override
  Widget build(BuildContext context) {
    return EmptyStateWidget(
      customIllustration: _buildComingSoonIllustration(),
      title: title,
      description: description ?? 'This feature is coming soon! We\'re working hard to bring you amazing new experiences.',
      actionText: onNotifyMe != null ? 'Notify Me' : null,
      onActionPressed: onNotifyMe,
    );
  }

  Widget _buildComingSoonIllustration() {
    return Stack(
      alignment: Alignment.center,
      children: [
        Container(
          width: 140,
          height: 140,
          decoration: BoxDecoration(
            color: DesignTokens.warning.withValues(alpha: 0.1),
            shape: BoxShape.circle,
          ),
        ),
        Icon(
          Icons.access_time,
          size: 70,
          color: DesignTokens.warning,
        ),
        Positioned(
          top: 20,
          right: 20,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: DesignTokens.primary,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              'Soon',
              style: DesignTokens.bodySmall.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Generic error empty state
class ErrorEmptyState extends StatelessWidget {
  final String title;
  final String description;
  final VoidCallback? onRetry;
  final String? retryText;

  const ErrorEmptyState({
    super.key,
    required this.title,
    required this.description,
    this.onRetry,
    this.retryText,
  });

  @override
  Widget build(BuildContext context) {
    return EmptyStateWidget(
      icon: Icons.error_outline,
      title: title,
      description: description,
      actionText: retryText ?? 'Try Again',
      onActionPressed: onRetry,
      iconColor: DesignTokens.error,
    );
  }
}

/// Location access empty state
class LocationAccessEmptyState extends StatelessWidget {
  final VoidCallback? onEnableLocation;
  final VoidCallback? onManualLocation;

  const LocationAccessEmptyState({
    super.key,
    this.onEnableLocation,
    this.onManualLocation,
  });

  @override
  Widget build(BuildContext context) {
    return EmptyStateWidget(
      customIllustration: _buildLocationIllustration(),
      title: 'Location Access Needed',
      description: 'We need access to your location to show nearby services and providers. Please enable location access.',
      actionText: 'Enable Location',
      onActionPressed: onEnableLocation,
      additionalActions: [
        if (onManualLocation != null)
          TextButton.icon(
            onPressed: onManualLocation,
            icon: const Icon(Icons.edit_location),
            label: const Text('Enter Location Manually'),
            style: TextButton.styleFrom(
              foregroundColor: DesignTokens.primary,
            ),
          ),
      ],
    );
  }

  Widget _buildLocationIllustration() {
    return Stack(
      alignment: Alignment.center,
      children: [
        Container(
          width: 140,
          height: 140,
          decoration: BoxDecoration(
            color: DesignTokens.primary.withValues(alpha: 0.1),
            shape: BoxShape.circle,
          ),
        ),
        Icon(
          Icons.location_on_outlined,
          size: 70,
          color: DesignTokens.primary,
        ),
        Positioned(
          top: 25,
          right: 25,
          child: Container(
            padding: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              color: DesignTokens.warning,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.warning,
              color: Colors.white,
              size: 16,
            ),
          ),
        ),
      ],
    );
  }
}