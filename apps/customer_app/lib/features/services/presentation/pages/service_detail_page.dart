import 'package:flutter/material.dart';
import '../../../home/domain/models/service_category.dart';
import 'service_detail_page_v2.dart';

/// Legacy service detail page - redirects to V2 with converted data
/// This maintains backward compatibility with existing code that uses
/// the old ServiceDetailPage constructor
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
    // Convert legacy parameters to ServiceCategory for V2
    final category = ServiceCategory(
      id: serviceName.toLowerCase().replaceAll(' ', '-'),
      name: serviceName,
      description: serviceDescription,
      imageUrl: '', // Will fall back to gradient in V2
      icon: serviceIcon,
      gradient: serviceGradient,
    );

    // Redirect to V2 implementation
    return ServiceDetailPageV2(category: category);
  }
}
