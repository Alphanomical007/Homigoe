import 'package:flutter/material.dart';

import '../../../../shared/theme/design_tokens.dart';

class CategoryVisualSpec {
  const CategoryVisualSpec({
    required this.icon,
    required this.gradient,
    required this.order,
    this.highlight,
    this.alias,
  });

  final IconData icon;
  final Gradient gradient;
  final int order;
  final String? highlight;
  final String? alias;
}

class CategoryExperienceConfig {
  CategoryExperienceConfig._();

  static final Map<String, CategoryVisualSpec> _specById = {
    'cleaning': CategoryVisualSpec(
      icon: Icons.cleaning_services_rounded,
      order: 1,
      alias: 'Home Care',
      highlight: 'Top pick',
      gradient: LinearGradient(
        colors: [DesignTokens.primary, DesignTokens.info],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
    ),
    'appliance': CategoryVisualSpec(
      icon: Icons.kitchen_rounded,
      order: 2,
      alias: 'Appliances',
      highlight: 'Fast help',
      gradient: LinearGradient(
        colors: [DesignTokens.primaryDark, DesignTokens.primary],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
    ),
    'appliance-repair': CategoryVisualSpec(
      icon: Icons.kitchen_rounded,
      order: 2,
      alias: 'Appliances',
      highlight: 'Fast help',
      gradient: LinearGradient(
        colors: [DesignTokens.primaryDark, DesignTokens.primary],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
    ),
    'electrician': CategoryVisualSpec(
      icon: Icons.electrical_services_rounded,
      order: 3,
      alias: 'Electrician',
      highlight: 'Certified',
      gradient: LinearGradient(
        colors: [DesignTokens.warning, DesignTokens.primaryDark],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
    ),
    'plumber': CategoryVisualSpec(
      icon: Icons.plumbing_rounded,
      order: 4,
      alias: 'Plumbing',
      highlight: '24/7',
      gradient: LinearGradient(
        colors: [DesignTokens.success, DesignTokens.primaryDark],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
    ),
    'carpentry': CategoryVisualSpec(
      icon: Icons.carpenter_rounded,
      order: 5,
      alias: 'Carpentry',
      highlight: 'Trusted',
      gradient: LinearGradient(
        colors: [DesignTokens.accentPurple, DesignTokens.primaryDark],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
    ),
    'painting': CategoryVisualSpec(
      icon: Icons.format_paint_rounded,
      order: 6,
      alias: 'Painting',
      highlight: 'Premium',
      gradient: LinearGradient(
        colors: [DesignTokens.error, DesignTokens.primaryDark],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
    ),
    'beauty': CategoryVisualSpec(
      icon: Icons.content_cut_rounded,
      order: 7,
      alias: 'Beauty & Salon',
      highlight: 'Popular',
      gradient: LinearGradient(
        colors: [DesignTokens.accentPurple, DesignTokens.primary],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
    ),
    'laundry': CategoryVisualSpec(
      icon: Icons.local_laundry_service_rounded,
      order: 8,
      alias: 'Laundry',
      highlight: 'Quick',
      gradient: LinearGradient(
        colors: [DesignTokens.info, DesignTokens.primaryDark],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
    ),
    'moving': CategoryVisualSpec(
      icon: Icons.local_shipping_rounded,
      order: 9,
      alias: 'Moving',
      highlight: 'On demand',
      gradient: LinearGradient(
        colors: [DesignTokens.warning, DesignTokens.error],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
    ),
    'auto-care': CategoryVisualSpec(
      icon: Icons.directions_car_rounded,
      order: 10,
      alias: 'Auto Care',
      highlight: 'Doorstep',
      gradient: LinearGradient(
        colors: [DesignTokens.success, DesignTokens.primary],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
    ),
    'food-delivery': CategoryVisualSpec(
      icon: Icons.delivery_dining_rounded,
      order: 11,
      alias: 'Food Delivery',
      highlight: '30 min',
      gradient: LinearGradient(
        colors: [DesignTokens.error, DesignTokens.warning],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
    ),
    'grocery': CategoryVisualSpec(
      icon: Icons.local_grocery_store_rounded,
      order: 12,
      alias: 'Grocery',
      highlight: 'Instant',
      gradient: LinearGradient(
        colors: [DesignTokens.success, DesignTokens.info],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
    ),
    'medicine': CategoryVisualSpec(
      icon: Icons.local_pharmacy_rounded,
      order: 13,
      alias: 'Medicine',
      highlight: '24x7',
      gradient: LinearGradient(
        colors: [DesignTokens.primaryDark, DesignTokens.error],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
    ),
    'travel': CategoryVisualSpec(
      icon: Icons.hotel_rounded,
      order: 14,
      alias: 'Travel',
      highlight: 'Deals',
      gradient: LinearGradient(
        colors: [DesignTokens.info, DesignTokens.accentPurple],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
    ),
    'mobility': CategoryVisualSpec(
      icon: Icons.local_taxi_rounded,
      order: 15,
      alias: 'Ride',
      highlight: 'Go now',
      gradient: LinearGradient(
        colors: [DesignTokens.warning, DesignTokens.primary],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
    ),
    'entertainment': CategoryVisualSpec(
      icon: Icons.movie_rounded,
      order: 16,
      alias: 'Leisure',
      highlight: 'Hot',
      gradient: LinearGradient(
        colors: [DesignTokens.accentPurple, DesignTokens.error],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
    ),
    'dineout': CategoryVisualSpec(
      icon: Icons.dining_rounded,
      order: 17,
      alias: 'Dineout',
      highlight: 'Book',
      gradient: LinearGradient(
        colors: [DesignTokens.error, DesignTokens.warning],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
    ),
    'restaurants': CategoryVisualSpec(
      icon: Icons.restaurant_rounded,
      order: 18,
      alias: 'Restaurants',
      highlight: 'Dine',
      gradient: LinearGradient(
        colors: [DesignTokens.error, DesignTokens.accentPurple],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
    ),
  };

  static const List<IconData> _fallbackIcons = <IconData>[
    Icons.miscellaneous_services_rounded,
    Icons.home_repair_service_rounded,
    Icons.handyman_rounded,
    Icons.construction_rounded,
    Icons.design_services_rounded,
  ];

  static CategoryVisualSpec resolve({
    required String categoryId,
    required int fallbackIndex,
  }) {
    final direct = _specById[categoryId];
    if (direct != null) return direct;

    final icon = _fallbackIcons[fallbackIndex % _fallbackIcons.length];
    return CategoryVisualSpec(
      icon: icon,
      order: 100 + fallbackIndex,
      gradient: const LinearGradient(
        colors: [DesignTokens.textMuted, DesignTokens.textMedium],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
    );
  }
}
