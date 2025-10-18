import 'package:flutter/material.dart';
import '../../../categories/domain/models/service.dart';
import 'service_detail_page_v3.dart';

/// Router/Adapter that maintains backward compatibility
/// Converts legacy ServiceCategory-based calls to V3
class ServiceDetailPage extends StatelessWidget {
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
  Widget build(BuildContext context) {
    // Convert legacy parameters to Service model for V3
    final service = Service(
      id: serviceName.toLowerCase().replaceAll(' ', '-'),
      subCategoryId: '',
      name: serviceName,
      description: serviceDescription,
      imageUrl: '', // Will use icon/gradient as fallback
      basePrice: 0,
      durationMinutes: 0,
      includes: [],
      badges: [],
      variants: const [],
    );

    // Redirect to V3 implementation
    return ServiceDetailPageV3(service: service);
  }
}
