import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/widgets/states/empty_state_view.dart';
import '../../../services/presentation/providers/services_provider.dart';
import '../../../services/presentation/pages/service_detail_page.dart';
import '../../../categories/domain/models/service.dart' as domain_service;
import '../../../categories/presentation/widgets/service_card.dart';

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
          return const EmptyStateView(
            title: 'No services available',
            subtitle: 'No services are available at the moment.\nPlease check back later.',
            icon: Icons.inbox_outlined,
          );
        }

        return GridView.count(
          crossAxisCount: 2,
          crossAxisSpacing: 16.0,
          mainAxisSpacing: 16.0,
          childAspectRatio: 0.9,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16.0),
          children: services.map((serviceModel) {
            // Map ServiceModel (data) to Service (domain) for the shared widget
            final service = domain_service.Service(
              id: serviceModel.id,
              subCategoryId: serviceModel.category,
              name: serviceModel.serviceName,
              description: serviceModel.description,
              imageUrl: serviceModel.icon,
              basePrice: serviceModel.basePrice / 100.0,
              durationMinutes: serviceModel.estimatedDurationMinutes,
              includes: const [],
              badges: const [],
              variants: const [],
            );
            
            return ServiceCard(
              service: service,
              onTap: () {
                 Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ServiceDetailPage(service: service),
                  ),
                );
              },
              onAddToCart: () {
                // For now, navigate to detail page as a shortcut
                // In future this should add to cart directly
                 Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ServiceDetailPage(service: service),
                  ),
                );
              },
            );
          }).toList(),
        );
      },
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

