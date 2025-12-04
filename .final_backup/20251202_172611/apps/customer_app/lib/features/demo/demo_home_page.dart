import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../shared/theme/app_text_styles.dart';
import '../../demo/rating_demo_page.dart';
import '../booking/presentation/pages/booking_flow_page.dart';
import '../bookings/presentation/pages/my_bookings_page.dart';
import '../services/data/services_repository.dart';
import '../../data/models/service_model.dart';
import '../empty_states/presentation/widgets/empty_state_widgets.dart';
import '../../config/payment_config.dart';
import '../booking/application/booking_flow_coordinator.dart';

/// Standalone demo home page with dynamic services
class DemoHomePage extends ConsumerWidget {
  const DemoHomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: _buildAppBar(context),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              
              // Welcome message
              _buildWelcomeSection(),
              
              const SizedBox(height: 40),
              
              // Services section  
              _buildDynamicServicesSection(context, ref),
              
              const Spacer(),
              
              // Quick access section
              _buildQuickAccessSection(context),
              
              const SizedBox(width: 16),
              
              // My Bookings quick access
              _buildMyBookingsButton(context),
              
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  /// Build the custom app bar
  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return AppBar(
      backgroundColor: AppColors.primary,
      elevation: 0,
      title: Text(
        'Hello, Demo User!',
        style: AppTextStyles.h3.copyWith(
          color: AppColors.textOnPrimary,
          fontWeight: FontWeight.w600,
        ),
      ),
      actions: [
        IconButton(
          icon: const Icon(
            Icons.notifications_outlined,
            color: AppColors.textOnPrimary,
          ),
          onPressed: () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Notifications feature coming soon!'),
                duration: Duration(seconds: 2),
              ),
            );
          },
        ),
        PopupMenuButton<String>(
          icon: const Icon(
            Icons.menu,
            color: AppColors.textOnPrimary,
          ),
          onSelected: (value) async {
            switch (value) {
              case 'profile':
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Profile feature coming soon!'),
                    duration: Duration(seconds: 2),
                  ),
                );
                break;
              case 'history':
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const MyBookingsPage(),
                  ),
                );
                break;
              case 'rating_demo':
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const RatingDemoPage(),
                  ),
                );
                break;
              case 'logout':
                await _showLogoutDialog(context);
                break;
            }
          },
          itemBuilder: (context) => [
            const PopupMenuItem(
              value: 'profile',
              child: ListTile(
                leading: Icon(Icons.person_outline),
                title: Text('Profile'),
                contentPadding: EdgeInsets.zero,
              ),
            ),
            const PopupMenuItem(
              value: 'history',
              child: ListTile(
                leading: Icon(Icons.history),
                title: Text('Booking History'),
                contentPadding: EdgeInsets.zero,
              ),
            ),
            const PopupMenuItem(
              value: 'rating_demo',
              child: ListTile(
                leading: Icon(Icons.star_rate),
                title: Text('Rating Demo'),
                contentPadding: EdgeInsets.zero,
              ),
            ),
            const PopupMenuDivider(),
            const PopupMenuItem(
              value: 'logout',
              child: ListTile(
                leading: Icon(Icons.logout, color: Colors.red),
                title: Text('Logout', style: TextStyle(color: Colors.red)),
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ],
        ),
      ],
    );
  }

  /// Build welcome section
  Widget _buildWelcomeSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'What service do you need today?',
          style: AppTextStyles.h4.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Choose from our professional home services',
          style: AppTextStyles.bodyMedium.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  /// Build services section with service cards
  // ignore: unused_element
  Widget _buildServicesSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Our Services',
          style: AppTextStyles.h3.copyWith(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 24),
        
        // Service cards
        _buildServiceCard(
          context: context,
          title: 'AC Service & Repair',
          description: 'Professional AC installation, maintenance, and repair services',
          icon: Icons.ac_unit,
          gradient: const LinearGradient(
            colors: [Color(0xFF4FC3F7), Color(0xFF29B6F6)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          onTap: () => _navigateToService(context, 'AC Service & Repair'),
        ),
        
        const SizedBox(height: 20),
        
        _buildServiceCard(
          context: context,
          title: 'Express Home Cleaning',
          description: 'Quick and thorough cleaning services for your home',
          icon: Icons.cleaning_services,
          gradient: const LinearGradient(
            colors: [Color(0xFF66BB6A), Color(0xFF4CAF50)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          onTap: () => _navigateToService(context, 'Express Home Cleaning'),
        ),
      ],
    );
  }

  /// Build individual service card
  Widget _buildServiceCard({
    required BuildContext context,
    required String title,
    required String description,
    required IconData icon,
    required Gradient gradient,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 45,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.1),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Card(
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Container(
            decoration: BoxDecoration(
              gradient: gradient,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Padding(
              padding: const EdgeInsets.all(10.0),
              child: Row(
                children: [
                  // Icon section
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(
                      icon,
                      size: 24,
                      color: Colors.white,
                    ),
                  ),
                  
                  const SizedBox(width: 10),
                  
                  // Text section
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          title,
                          style: AppTextStyles.bodySmall.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 9,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          description,
                          style: AppTextStyles.bodySmall.copyWith(
                            color: Colors.white.withValues(alpha: 0.9),
                            fontSize: 7,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  
                  // Arrow icon
                  Icon(
                    Icons.arrow_forward_ios,
                    color: Colors.white.withValues(alpha: 0.8),
                    size: 16,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Build quick access section
  Widget _buildQuickAccessSection(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.primary.withValues(alpha: 0.1),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.phone,
            color: AppColors.primary,
            size: 24,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Need Help?',
                  style: AppTextStyles.labelLarge.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  'Contact our support team',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Support contact feature coming soon!'),
                  duration: Duration(seconds: 2),
                ),
              );
            },
            child: Text(
              'Call Now',
              style: AppTextStyles.buttonMedium.copyWith(
                color: AppColors.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Build My Bookings quick access button
  Widget _buildMyBookingsButton(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.primary,
            AppColors.primary.withValues(alpha: 0.8),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.3),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const MyBookingsPage(),
            ),
          );
        },
        borderRadius: BorderRadius.circular(12),
        child: Row(
          children: [
            Icon(
              Icons.bookmark_border,
              color: AppColors.textOnPrimary,
              size: 24,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'My Bookings',
                    style: AppTextStyles.labelLarge.copyWith(
                      color: AppColors.textOnPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    'View and manage your bookings',
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.textOnPrimary.withValues(alpha: 0.9),
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios,
              color: AppColors.textOnPrimary.withValues(alpha: 0.8),
              size: 16,
            ),
          ],
        ),
      ),
    );
  }

  /// Build services section with dynamic service loading
  Widget _buildDynamicServicesSection(BuildContext context, WidgetRef ref) {
    final servicesAsync = ref.watch(activeServicesProvider);
    
    return servicesAsync.when(
      data: (services) {
        if (services.isEmpty) {
          return _buildEmptyServicesState(context, ref);
        }
        
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Our Services',
              style: AppTextStyles.h3.copyWith(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 24),
            
            // Top 3 featured services in main cards
            ..._buildFeaturedServices(context, ref, services.take(3).toList()),
            
            if (services.length > 3) ...[
              const SizedBox(height: 32),
              
              // "More Services" section
              Text(
                'More Services',
                style: AppTextStyles.h4.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 16),
              
              // Horizontal scrollable list of remaining services
              SizedBox(
                height: 100,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: services.length - 3,
                  itemBuilder: (context, index) {
                    final service = services[index + 3];
                    return _buildCompactServiceCard(context, ref, service);
                  },
                ),
              ),
            ],
          ],
        );
      },
      loading: () => _buildServicesLoadingState(),
      error: (error, stack) => _buildServicesErrorState(context, ref, error),
    );
  }

  /// Build featured service cards (top 3)
  List<Widget> _buildFeaturedServices(BuildContext context, WidgetRef ref, List<ServiceModel> services) {
    return services.asMap().entries.map((entry) {
      final index = entry.key;
      final service = entry.value;
      return Column(
        children: [
          if (index > 0) const SizedBox(height: 20),
          _buildDynamicServiceCard(
            context: context,
            service: service,
            gradient: _getServiceGradient(index),
            onTap: () => _navigateToServiceModel(context, ref, service),
          ),
        ],
      );
    }).toList();
  }

  /// Build compact service card for horizontal scroll
  Widget _buildCompactServiceCard(BuildContext context, WidgetRef ref, ServiceModel service) {
    return Container(
      width: 160,
      margin: const EdgeInsets.only(right: 16),
      child: GestureDetector(
        onTap: () => _navigateToServiceModel(context, ref, service),
        child: Card(
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.primary.withValues(alpha: 0.7),
                  AppColors.primaryDark.withValues(alpha: 0.8),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    _getServiceIcon(service.icon),
                    color: Colors.white,
                    size: 24,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    service.serviceName,
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Build dynamic service card for ServiceModel
  Widget _buildDynamicServiceCard({
    required BuildContext context,
    required ServiceModel service,
    required Gradient gradient,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 45,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.1),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Card(
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Container(
            decoration: BoxDecoration(
              gradient: gradient,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Padding(
              padding: const EdgeInsets.all(10.0),
              child: Row(
                children: [
                  // Icon section
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(
                      _getServiceIcon(service.icon),
                      size: 24,
                      color: Colors.white,
                    ),
                  ),
                  
                  const SizedBox(width: 10),
                  
                  // Text section
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          service.serviceName,
                          style: AppTextStyles.bodySmall.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 9,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          service.description,
                          style: AppTextStyles.bodySmall.copyWith(
                            color: Colors.white.withValues(alpha: 0.9),
                            fontSize: 7,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          service.priceDetails.isNotEmpty ? service.priceDetails : service.formattedBasePrice,
                          style: AppTextStyles.bodySmall.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                            fontSize: 8,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  
                  // Arrow icon
                  Icon(
                    Icons.arrow_forward_ios,
                    color: Colors.white.withValues(alpha: 0.8),
                    size: 16,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Build empty services state
  Widget _buildEmptyServicesState(BuildContext context, WidgetRef ref) {
    return NoServicesEmptyState(
      onRefresh: () {
        // Trigger a refresh of services
        ref.invalidate(activeServicesProvider);
      },
      onExplore: () {
        // Navigate to service categories or location selection
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Explore feature coming soon!'),
          ),
        );
      },
    );
  }

  /// Build services loading state
  Widget _buildServicesLoadingState() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Our Services',
          style: AppTextStyles.h3.copyWith(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 24),
        const Center(
          child: CircularProgressIndicator(),
        ),
        const SizedBox(height: 16),
        Center(
          child: Text(
            'Loading services...',
            style: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ),
      ],
    );
  }

  /// Build services error state
  Widget _buildServicesErrorState(BuildContext context, WidgetRef ref, Object error) {
    // Check if it's a network error
    final isNetworkError = error.toString().toLowerCase().contains('network') ||
                          error.toString().toLowerCase().contains('connection') ||
                          error.toString().toLowerCase().contains('timeout');
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Our Services',
          style: AppTextStyles.h3.copyWith(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 24),
        
        // Use enhanced error state
        if (isNetworkError)
          NetworkErrorEmptyState(
            onRetry: () {
              ref.invalidate(activeServicesProvider);
            },
          )
        else
          ErrorEmptyState(
            title: 'Unable to Load Services',
            description: 'Something went wrong while loading services. Please try again.',
            onRetry: () {
              ref.invalidate(activeServicesProvider);
            },
          ),
      ],
    );
  }

  /// Get gradient for featured services
  LinearGradient _getServiceGradient(int index) {
    final gradients = [
      const LinearGradient(
        colors: [Color(0xFF4FC3F7), Color(0xFF29B6F6)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      const LinearGradient(
        colors: [Color(0xFF66BB6A), Color(0xFF4CAF50)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      const LinearGradient(
        colors: [Color(0xFFFF7043), Color(0xFFFF5722)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
    ];
    return gradients[index % gradients.length];
  }

  /// Get icon for service
  IconData _getServiceIcon(String iconName) {
    switch (iconName) {
      case 'ac_unit':
        return Icons.ac_unit;
      case 'cleaning_services':
        return Icons.cleaning_services;
      case 'electrical_services':
        return Icons.electrical_services;
      case 'plumbing':
        return Icons.plumbing;
      case 'delivery_dining':
        return Icons.delivery_dining;
      case 'home_filled':
        return Icons.home;
      case 'format_paint':
        return Icons.format_paint;
      case 'home_repair_service':
        return Icons.home_repair_service;
      case 'chair':
        return Icons.chair;
      case 'grass':
        return Icons.grass;
      case 'pest_control':
        return Icons.pest_control;
      case 'carpenter':
        return Icons.carpenter;
      case 'school':
        return Icons.school;
      case 'local_laundry_service':
        return Icons.local_laundry_service;
      case 'moving':
        return Icons.moving;
      case 'content_cut':
        return Icons.content_cut;
      case 'computer':
        return Icons.computer;
      default:
        return Icons.build;
    }
  }

  /// Navigate to service booking (ServiceModel version)
  Future<void> _navigateToServiceModel(BuildContext context, WidgetRef ref, ServiceModel service) async {
    final request = await BookingSheet.show(
      context,
      serviceName: service.serviceName,
      suggestedAddress: 'Demo Residence',
    );

    if (!context.mounted || request == null) return;

    final coordinator = ref.read(bookingFlowCoordinatorProvider);
    final amount = _deriveServiceAmount(service);
    await coordinator.startBooking(
      context: context,
      request: request,
      amount: amount,
      currency: PaymentConfig.currency,
      serviceIconKey: _mapServiceIconKey(service.icon),
      serviceDescription: service.description,
      serviceCategory: service.category,
    );
  }

  double _deriveServiceAmount(ServiceModel service) {
    if (service.basePrice > 0) {
      return service.basePriceInDollars;
    }
    switch (service.priceModel) {
      case 'hourly':
      case 'per_item':
        return 1299;
      case 'quote_based':
        return 1499;
      case 'fixed':
      default:
        return 999;
    }
  }

  String _mapServiceIconKey(String iconName) {
    switch (iconName) {
      case 'ac_unit':
        return 'ac';
      case 'cleaning_services':
        return 'cleaning';
      case 'electrical_services':
      case 'electric_bolt':
        return 'electrical';
      case 'plumbing':
        return 'plumbing';
      case 'home_repair_service':
        return 'home_repair_service';
      case 'format_paint':
        return 'painting';
      case 'chair':
      case 'chair_alt_outlined':
        return 'furniture';
      default:
        return 'general';
    }
  }

  /// Navigate to specific service
  Future<void> _navigateToService(BuildContext context, String serviceName) async {
    final request = await BookingSheet.show(
      context,
      serviceName: serviceName,
      suggestedAddress: 'Demo Residence',
    );

    if (!context.mounted || request == null) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Booking started for ${request.serviceName} on ${request.formattedDate}.',
        ),
      ),
    );
  }
  
  /// Show logout confirmation dialog
  Future<void> _showLogoutDialog(BuildContext context) async {
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(
              foregroundColor: Colors.red,
            ),
            child: const Text('Logout'),
          ),
        ],
      ),
    );

    if (shouldLogout == true && context.mounted) {
      Navigator.of(context).pushNamedAndRemoveUntil('/', (route) => false);
    }
  }
}