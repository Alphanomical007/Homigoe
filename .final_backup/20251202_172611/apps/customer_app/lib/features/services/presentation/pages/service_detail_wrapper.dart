import 'package:flutter/material.dart';

import '../../../../config/ui_toggle.dart';
import '../../../categories/domain/models/service.dart';
import 'service_detail_page.dart' as legacy_bridge;
import 'service_detail_page_v3.dart';

/// Wrapper that chooses between the modern V3 detail page and the
/// compatibility bridge used by legacy flows.
class ServiceDetailWrapper extends StatelessWidget {
  final Service service;
  final VoidCallback? onAddToCart;
  final IconData? legacyIcon;
  final Gradient? legacyGradient;

  const ServiceDetailWrapper({
    super.key,
    required this.service,
    this.onAddToCart,
    this.legacyIcon,
    this.legacyGradient,
  });

  @override
  Widget build(BuildContext context) {
    if (USE_V2_UI) {
      debugPrint('UI-Toggle: ServiceDetailWrapper -> V3 for ${service.name}');
      return ServiceDetailPageV3(
        service: service,
        onAddToCart: onAddToCart,
      );
    }

    debugPrint('UI-Toggle: ServiceDetailWrapper -> legacy for ${service.name}');
    return legacy_bridge.ServiceDetailPage(
      serviceName: service.name,
      serviceDescription: service.description,
      serviceIcon: legacyIcon ?? Icons.design_services,
      serviceGradient: legacyGradient ?? const LinearGradient(
        colors: [Color(0xFF6078EA), Color(0xFF17EAD9)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
    );
  }
}
