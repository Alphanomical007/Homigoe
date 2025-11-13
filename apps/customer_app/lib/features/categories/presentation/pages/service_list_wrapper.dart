import 'package:flutter/material.dart';

import '../../../../config/ui_toggle.dart';
import '../../domain/models/main_category.dart';
import '../../domain/models/sub_category.dart';
import 'services_listing_wrapper.dart' as modern_bridge;

/// Wrapper to make the routing table uniform while we finish the V2 rollout.
class ServiceListWrapper extends StatelessWidget {
  final MainCategory mainCategory;
  final SubCategory subCategory;

  const ServiceListWrapper({
    super.key,
    required this.mainCategory,
    required this.subCategory,
  });

  @override
  Widget build(BuildContext context) {
    debugPrint(
      'UI-Toggle: ServiceListWrapper -> USE_V2_UI=$USE_V2_UI (subcategory: ${subCategory.name})',
    );
    // Reuse the existing wrapper so we avoid duplicating logic.
    return modern_bridge.ServicesListingWrapper(
      mainCategory: mainCategory,
      subCategory: subCategory,
    );
  }
}
