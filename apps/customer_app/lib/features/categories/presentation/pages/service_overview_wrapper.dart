import 'package:flutter/material.dart';

import '../../../../config/ui_toggle.dart';
import '../../../services/presentation/pages/service_detail_wrapper.dart';
import '../../domain/models/main_category.dart';
import '../../domain/models/service.dart';
import '../../domain/models/sub_category.dart';
import 'service_overview_page.dart';

/// Bridges the modern service overview page with the legacy detail view so we
/// can flip at runtime via the global `USE_V2_UI` toggle.
class ServiceOverviewWrapper extends StatelessWidget {
  final MainCategory mainCategory;
  final SubCategory subCategory;
  final Service service;

  const ServiceOverviewWrapper({
    super.key,
    required this.mainCategory,
    required this.subCategory,
    required this.service,
  });

  @override
  Widget build(BuildContext context) {
    debugPrint('ServiceOverviewWrapper: USE_V2_UI=$USE_V2_UI (service: ${service.name})');

    if (USE_V2_UI) {
      return ServiceOverviewPage(
        mainCategory: mainCategory,
        subCategory: subCategory,
        service: service,
      );
    }

    return ServiceDetailWrapper(
      service: service,
      legacyIcon: mainCategory.icon,
      legacyGradient: mainCategory.gradient,
    );
  }
}
