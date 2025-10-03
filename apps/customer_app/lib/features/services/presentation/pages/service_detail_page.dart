import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../booking/application/booking_flow_coordinator.dart';
import '../../../../shared/theme/app_colors.dart';
import '../../../../shared/theme/app_text_styles.dart';
import '../../../booking/presentation/pages/booking_flow_page.dart';
import '../../../../config/payment_config.dart';

/// Service detail page that shows information about a specific service
class ServiceDetailPage extends ConsumerWidget {
  final String serviceName;
  final String serviceDescription;
  final IconData serviceIcon;
  final Gradient serviceGradient;

  const ServiceDetailPage({
    super.key,
    required this.serviceName,
    required this.serviceDescription,
    required this.serviceIcon,
    required this.serviceGradient,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          // Custom app bar with service icon and gradient
          SliverAppBar(
            expandedHeight: 250,
            pinned: true,
            backgroundColor: AppColors.primary,
            iconTheme: const IconThemeData(color: Colors.white),
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: serviceGradient,
                ),
                child: SafeArea(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(height: 60), // Space for app bar
                      Container(
                        width: 100,
                        height: 100,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Icon(
                          serviceIcon,
                          size: 50,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        serviceName,
                        style: AppTextStyles.h2.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          
          // Service content
          SliverSafeArea(
            top: false,
            sliver: SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24.0, 24.0, 24.0, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Service description
                    _buildServiceDescription(),
                    
                    const SizedBox(height: 32),
                    
                    // Service features
                    _buildServiceFeatures(),
                    
                    const SizedBox(height: 32),
                    
                    // Pricing information
                    _buildPricingInfo(),
                    
                    const SizedBox(height: 32),
                    
                    // Book service button
                    _buildBookServiceButton(context, ref),
                    
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildServiceDescription() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'About This Service',
          style: AppTextStyles.h4.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          serviceDescription,
          style: AppTextStyles.bodyLarge.copyWith(
            height: 1.6,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Our professional technicians are trained to provide high-quality service with attention to detail. We ensure customer satisfaction with every job.',
          style: AppTextStyles.bodyMedium.copyWith(
            color: AppColors.textSecondary,
            height: 1.6,
          ),
        ),
      ],
    );
  }

  Widget _buildServiceFeatures() {
    final features = _getServiceFeatures();
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'What\'s Included',
          style: AppTextStyles.h4.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        ...features.map((feature) => Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                margin: const EdgeInsets.only(top: 4),
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  color: AppColors.success,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.check,
                  color: Colors.white,
                  size: 14,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  feature,
                  style: AppTextStyles.bodyMedium.copyWith(
                    height: 1.5,
                  ),
                ),
              ),
            ],
          ),
        )),
      ],
    );
  }

  Widget _buildPricingInfo() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.primary.withValues(alpha: 0.1),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Pricing',
            style: AppTextStyles.h5.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Text(
                'Starting from ',
                style: AppTextStyles.bodyMedium.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              Text(
                '\$${_getStartingPrice()}',
                style: AppTextStyles.h4.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Final price depends on service requirements and location',
            style: AppTextStyles.bodySmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBookServiceButton(BuildContext context, WidgetRef ref) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: () async {
          final request = await BookingSheet.show(
            context,
            serviceName: serviceName,
            suggestedAddress: '17 Cherry Tree Lane',
          );

          if (!context.mounted || request == null) return;
          final coordinator = ref.read(bookingFlowCoordinatorProvider);
          await coordinator.startBooking(
            context: context,
            request: request,
            amount: _getStartingPriceValue(),
            currency: PaymentConfig.currency,
            serviceIconKey: _mapIconToKey(serviceIcon),
            serviceDescription: serviceDescription,
          );
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 2,
        ),
        child: Text(
          'Book $serviceName',
          style: AppTextStyles.buttonLarge,
        ),
      ),
    );
  }

  List<String> _getServiceFeatures() {
    switch (serviceName) {
      case 'AC Service & Repair':
        return [
          'Complete AC system inspection',
          'Filter cleaning and replacement',
          'Refrigerant level check',
          'Performance optimization',
          'Emergency repair services',
          '90-day warranty on repairs',
        ];
      case 'Express Home Cleaning':
        return [
          'Deep cleaning of all rooms',
          'Kitchen and bathroom sanitization',
          'Dusting and vacuuming',
          'Window and mirror cleaning',
          'Eco-friendly cleaning products',
          'Flexible scheduling options',
        ];
      default:
        return [
          'Professional service',
          'Experienced technicians',
          'Quality guarantee',
          'Flexible scheduling',
        ];
    }
  }

  String _getStartingPrice() {
    switch (serviceName) {
      case 'AC Service & Repair':
        return _getStartingPriceValue().toStringAsFixed(0);
      case 'Express Home Cleaning':
        return _getStartingPriceValue().toStringAsFixed(0);
      default:
        return _getStartingPriceValue().toStringAsFixed(0);
    }
  }

  double _getStartingPriceValue() {
    switch (serviceName) {
      case 'AC Service & Repair':
        return 1499;
      case 'Express Home Cleaning':
        return 1299;
      case 'Plumbing Repair':
        return 899;
      case 'Electrical Work':
        return 999;
      case 'House Painting':
        return 2499;
      default:
        return 999;
    }
  }

  String _mapIconToKey(IconData icon) {
    if (icon == Icons.ac_unit) return 'ac';
    if (icon == Icons.cleaning_services) return 'cleaning';
    if (icon == Icons.plumbing) return 'plumbing';
    if (icon == Icons.electrical_services) return 'electrical';
    if (icon == Icons.format_paint) return 'painting';
    return 'home_repair_service';
  }
}