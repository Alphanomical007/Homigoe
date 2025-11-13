import 'package:flutter/material.dart';

import 'package:customer_app/config/ui_toggle.dart';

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
    if (USE_V2_UI) {
      final service = Service(
        id: serviceName.toLowerCase().replaceAll(' ', '-'),
        subCategoryId: '',
        name: serviceName,
        description: serviceDescription,
        imageUrl: '', // Will use icon/gradient as fallback
        basePrice: 0,
        durationMinutes: 0,
        includes: const [],
        badges: const [],
        variants: const [],
      );

      debugPrint('UI-Toggle: ServiceDetailPage -> V3 for $serviceName');
      return ServiceDetailPageV3(service: service);
    }

    debugPrint('UI-Toggle: ServiceDetailPage -> legacy for $serviceName');
    return _LegacyServiceDetailView(
      serviceName: serviceName,
      serviceDescription: serviceDescription,
      serviceIcon: serviceIcon,
      serviceGradient: serviceGradient,
    );
  }
}

class _LegacyServiceDetailView extends StatelessWidget {
  final String serviceName;
  final String serviceDescription;
  final IconData serviceIcon;
  final Gradient serviceGradient;

  const _LegacyServiceDetailView({
    required this.serviceName,
    required this.serviceDescription,
    required this.serviceIcon,
    required this.serviceGradient,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(serviceName)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: serviceGradient,
                borderRadius: BorderRadius.circular(24),
              ),
              child: SizedBox(
                height: 180,
                width: double.infinity,
                child: Icon(
                  serviceIcon,
                  color: Colors.white.withValues(alpha: 0.85),
                  size: 72,
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              serviceName,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Text(
              serviceDescription,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 24),
            Text(
              'Need more details? Enable the new UI toggle to explore the redesigned experience.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}
