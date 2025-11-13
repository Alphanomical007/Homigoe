import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../data/models/service_model.dart';
import '../../../services/presentation/providers/services_provider.dart';
import '../../../services/presentation/pages/service_detail_wrapper.dart';
import '../../../categories/domain/models/service.dart' as domain_service;

/// A dynamic, visually appealing grid of services fetched from Firestore.
/// 
/// This widget displays services in a 2-column grid layout with:
/// - Real-time updates from Firestore via StreamProvider
/// - Professional loading states with shimmer effects
/// - Graceful error handling with retry functionality
/// - Empty state handling
/// - Smooth navigation to service details
class ServiceGrid extends ConsumerWidget {
  const ServiceGrid({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final servicesStream = ref.watch(servicesStreamProvider);

    return servicesStream.when(
      // Loading state - show shimmer skeleton loaders
      loading: () => const _ServiceGridSkeleton(),
      
      // Error state - show error message with retry button
      error: (error, stackTrace) => _ErrorState(
        message: 'Could not load services',
        onRetry: () {
          // Invalidate the provider to retry
          ref.invalidate(servicesStreamProvider);
        },
      ),
      
      // Success state - show actual services or empty state
      data: (services) {
        if (services.isEmpty) {
          return const _EmptyState();
        }

        return GridView.count(
          crossAxisCount: 2,
          crossAxisSpacing: 16.0,
          mainAxisSpacing: 16.0,
          childAspectRatio: 0.9,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16.0),
          children: services.map((service) {
            return ServiceCard(service: service);
          }).toList(),
        );
      },
    );
  }
}

/// Individual service card widget with professional design and interactions.
/// 
/// Features:
/// - Material Design 3 Card styling
/// - InkWell ripple effect on tap
/// - Large, clear icon display
/// - Centered text with proper typography
/// - Smooth navigation to service details
class ServiceCard extends StatelessWidget {
  final ServiceModel service;

  const ServiceCard({
    super.key,
    required this.service,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      elevation: 2,
      child: InkWell(
        onTap: () {
          // Navigate to service detail page with required parameters
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ServiceDetailWrapper(
                service: domain_service.Service(
                  id: service.id,
                  subCategoryId: service.category,
                  name: service.serviceName,
                  description: service.description,
                  imageUrl: service.icon,
                  basePrice: service.basePrice / 100.0,
                  durationMinutes: service.estimatedDurationMinutes,
                  includes: const [],
                  badges: const [],
                  variants: const [],
                ),
                legacyIcon: _getIconData(service.icon),
                legacyGradient: _getServiceGradient(theme),
              ),
            ),
          );
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Service Icon
              _buildServiceIcon(theme),
              
              const SizedBox(height: 12),
              
              // Service Name
              Text(
                service.serviceName,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              
              const SizedBox(height: 4),
              
              // Service price
              Text(
                '\$${(service.basePrice / 100).toStringAsFixed(0)}+',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Builds the service icon with proper styling
  Widget _buildServiceIcon(ThemeData theme) {
    // If icon is a URL, use NetworkImage
    if (service.icon.startsWith('http')) {
      return CircleAvatar(
        radius: 28,
        backgroundColor: theme.colorScheme.primaryContainer,
        child: ClipOval(
          child: Image.network(
            service.icon,
            width: 48,
            height: 48,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              return Icon(
                Icons.home_repair_service_rounded,
                size: 32,
                color: theme.colorScheme.primary,
              );
            },
          ),
        ),
      );
    }

    // If icon is an asset path
    if (service.icon.startsWith('assets/')) {
      return CircleAvatar(
        radius: 28,
        backgroundColor: theme.colorScheme.primaryContainer,
        child: ClipOval(
          child: Image.asset(
            service.icon,
            width: 48,
            height: 48,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              return Icon(
                Icons.home_repair_service_rounded,
                size: 32,
                color: theme.colorScheme.primary,
              );
            },
          ),
        ),
      );
    }

    // If icon is an icon name/emoji, display as text
    return Container(
      width: 56,
      height: 56,
      decoration: BoxDecoration(
        color: theme.colorScheme.primaryContainer,
        shape: BoxShape.circle,
      ),
      child: Center(
        child: Text(
          service.icon,
          style: const TextStyle(fontSize: 32),
        ),
      ),
    );
  }

  /// Converts string icon name to IconData
  IconData _getIconData(String iconName) {
    // Map common service icon names to Material Icons
    const iconMap = {
      'cleaning': Icons.cleaning_services_rounded,
      'plumbing': Icons.plumbing_rounded,
      'electrical': Icons.electrical_services_rounded,
      'painting': Icons.format_paint_rounded,
      'carpentry': Icons.carpenter_rounded,
      'landscaping': Icons.grass_rounded,
      'hvac': Icons.ac_unit_rounded,
      'moving': Icons.local_shipping_rounded,
      'appliance': Icons.kitchen_rounded,
      'handyman': Icons.handyman_rounded,
    };

    return iconMap[iconName.toLowerCase()] ?? Icons.home_repair_service_rounded;
  }

  /// Generates a gradient for the service based on theme
  Gradient _getServiceGradient(ThemeData theme) {
    return LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        theme.colorScheme.primary,
        theme.colorScheme.primary.withValues(alpha: 0.7),
      ],
    );
  }
}

/// Skeleton loader for the service grid while data is being fetched.
/// 
/// Uses shimmer effect to create professional loading animation
/// with the exact same layout as the actual grid.
class _ServiceGridSkeleton extends StatelessWidget {
  const _ServiceGridSkeleton();

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 2,
      crossAxisSpacing: 16.0,
      mainAxisSpacing: 16.0,
      childAspectRatio: 0.9,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16.0),
      children: List.generate(6, (index) {
        return _SkeletonCard();
      }),
    );
  }
}

/// Custom animated skeleton loader card
class _SkeletonCard extends StatefulWidget {
  const _SkeletonCard();

  @override
  State<_SkeletonCard> createState() => _SkeletonCardState();
}

class _SkeletonCardState extends State<_SkeletonCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat(reverse: true);
    
    _animation = Tween<double>(begin: 0.3, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Card(
          elevation: 2,
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Circular shimmer for icon
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceContainerHighest
                        .withValues(alpha: _animation.value * 0.5),
                    shape: BoxShape.circle,
                  ),
                ),
                
                const SizedBox(height: 12),
                
                // Rectangle shimmer for service name
                Container(
                  width: double.infinity,
                  height: 16,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceContainerHighest
                        .withValues(alpha: _animation.value * 0.5),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                
                const SizedBox(height: 8),
                
                // Smaller rectangle shimmer for price
                Container(
                  width: 60,
                  height: 14,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceContainerHighest
                        .withValues(alpha: _animation.value * 0.5),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Error state widget with retry functionality.
/// 
/// Displays a user-friendly error message and a retry button
/// to allow users to attempt reloading the services.
class _ErrorState extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorState({
    required this.message,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline_rounded,
              size: 64,
              color: theme.colorScheme.error,
            ),
            
            const SizedBox(height: 16),
            
            Text(
              message,
              style: theme.textTheme.titleMedium?.copyWith(
                color: theme.colorScheme.onSurface,
              ),
              textAlign: TextAlign.center,
            ),
            
            const SizedBox(height: 8),
            
            Text(
              'Please check your connection and try again',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
              ),
              textAlign: TextAlign.center,
            ),
            
            const SizedBox(height: 24),
            
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Retry'),
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Empty state widget for when no services are available.
/// 
/// Displays a friendly message to inform users that
/// no services are currently available.
class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.inbox_outlined,
              size: 80,
              color: theme.colorScheme.onSurface.withValues(alpha: 0.3),
            ),
            
            const SizedBox(height: 16),
            
            Text(
              'No services available',
              style: theme.textTheme.titleLarge?.copyWith(
                color: theme.colorScheme.onSurface,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
            
            const SizedBox(height: 8),
            
            Text(
              'No services are available at the moment.\nPlease check back later.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
