import 'package:flutter/material.dart';

/// Service category model for the home page grid
class ServiceCategory {
  final String id;
  final String name;
  final String description;
  final String imageUrl;
  final IconData icon;
  final Gradient gradient;
  final int displayOrder;
  final bool isPopular;

  const ServiceCategory({
    required this.id,
    required this.name,
    required this.description,
    required this.imageUrl,
    required this.icon,
    required this.gradient,
    this.displayOrder = 0,
    this.isPopular = false,
  });

  factory ServiceCategory.fromFirestore(Map<String, dynamic> data) {
    return ServiceCategory(
      id: data['id'] as String? ?? '',
      name: data['name'] as String? ?? '',
      description: data['description'] as String? ?? '',
      imageUrl: data['imageUrl'] as String? ?? '',
      icon: _iconFromString(data['iconName'] as String?),
      gradient: _gradientFromColors(
        data['gradientStart'] as String?,
        data['gradientEnd'] as String?,
      ),
      displayOrder: (data['displayOrder'] as num?)?.toInt() ?? 0,
      isPopular: data['isPopular'] as bool? ?? false,
    );
  }

  static IconData _iconFromString(String? iconName) {
    switch (iconName) {
      case 'cleaning_services':
        return Icons.cleaning_services;
      case 'ac_unit':
        return Icons.ac_unit;
      case 'plumbing':
        return Icons.plumbing;
      case 'electrical_services':
        return Icons.electrical_services;
      case 'format_paint':
        return Icons.format_paint;
      case 'construction':
        return Icons.construction;
      case 'chair':
        return Icons.chair;
      case 'local_laundry_service':
        return Icons.local_laundry_service;
      case 'pest_control':
        return Icons.pest_control;
      case 'yard':
        return Icons.yard;
      default:
        return Icons.home_repair_service;
    }
  }

  static Gradient _gradientFromColors(String? start, String? end) {
    final startColor = _colorFromHex(start) ?? const Color(0xFF667eea);
    final endColor = _colorFromHex(end) ?? const Color(0xFF764ba2);
    
    return LinearGradient(
      colors: [startColor, endColor],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    );
  }

  static Color? _colorFromHex(String? hexString) {
    if (hexString == null) return null;
    final buffer = StringBuffer();
    if (hexString.length == 6 || hexString.length == 7) buffer.write('ff');
    buffer.write(hexString.replaceFirst('#', ''));
    return Color(int.parse(buffer.toString(), radix: 16));
  }
}

/// Sample categories used as local seed data
class ServiceCategoryData {
  static final List<ServiceCategory> sampleCategories = [
    const ServiceCategory(
      id: 'cleaning',
      name: 'Home Cleaning',
      description: 'Professional deep cleaning for your home with eco-friendly products. Our trained experts ensure spotless results.',
      imageUrl: 'https://images.unsplash.com/photo-1585421514738-01798e348b17?w=800&q=80',
      icon: Icons.cleaning_services,
      gradient: LinearGradient(
        colors: [Color(0xFF667eea), Color(0xFF764ba2)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      displayOrder: 1,
      isPopular: true,
    ),
    const ServiceCategory(
      id: 'ac',
      name: 'AC Repair',
      description: 'Expert AC servicing, repair, and installation. Keep your home cool and comfortable all year round.',
      imageUrl: 'https://images.unsplash.com/photo-1628744876497-eb30460be9f6?w=800&q=80',
      icon: Icons.ac_unit,
      gradient: LinearGradient(
        colors: [Color(0xFF11998e), Color(0xFF38ef7d)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      displayOrder: 2,
      isPopular: true,
    ),
    const ServiceCategory(
      id: 'plumbing',
      name: 'Plumbing',
      description: 'Quick and reliable plumbing solutions. From leaky faucets to full installations - we fix it all.',
      imageUrl: 'https://images.unsplash.com/photo-1607472586893-edb57bdc0e39?w=800&q=80',
      icon: Icons.plumbing,
      gradient: LinearGradient(
        colors: [Color(0xFF4facfe), Color(0xFF00f2fe)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      displayOrder: 3,
      isPopular: true,
    ),
    const ServiceCategory(
      id: 'electrical',
      name: 'Electrical',
      description: 'Licensed electricians for all your electrical needs. Safe, certified, and reliable service guaranteed.',
      imageUrl: 'https://images.unsplash.com/photo-1621905252507-b35492cc74b4?w=800&q=80',
      icon: Icons.electrical_services,
      gradient: LinearGradient(
        colors: [Color(0xFFf093fb), Color(0xFFf5576c)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      displayOrder: 4,
      isPopular: false,
    ),
    const ServiceCategory(
      id: 'painting',
      name: 'Painting',
      description: 'Professional painting services to transform your space. Quality finishes with premium paints.',
      imageUrl: 'https://images.unsplash.com/photo-1562259949-e8e7689d7828?w=800&q=80',
      icon: Icons.format_paint,
      gradient: LinearGradient(
        colors: [Color(0xFFfa709a), Color(0xFFfee140)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      displayOrder: 5,
      isPopular: false,
    ),
    const ServiceCategory(
      id: 'carpentry',
      name: 'Carpentry',
      description: 'Custom furniture and expert woodwork. From repairs to custom builds - crafted with precision.',
      imageUrl: 'https://images.unsplash.com/photo-1604580864964-0e3e6c3b5b7a?w=800&q=80',
      icon: Icons.construction,
      gradient: LinearGradient(
        colors: [Color(0xFF30cfd0), Color(0xFF330867)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      displayOrder: 6,
      isPopular: false,
    ),
    const ServiceCategory(
      id: 'furniture',
      name: 'Furniture Assembly',
      description: 'Professional furniture assembly service. We handle IKEA, Amazon, and all brands with care.',
      imageUrl: 'https://images.unsplash.com/photo-1556228578-0d85b1a4d571?w=800&q=80',
      icon: Icons.chair,
      gradient: LinearGradient(
        colors: [Color(0xFFa8edea), Color(0xFFfed6e3)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      displayOrder: 7,
      isPopular: false,
    ),
    const ServiceCategory(
      id: 'laundry',
      name: 'Laundry Service',
      description: 'Convenient pickup, wash, fold, and delivery service. Fresh and clean clothes delivered to your door.',
      imageUrl: 'https://images.unsplash.com/photo-1517677208171-0bc6725a3e60?w=800&q=80',
      icon: Icons.local_laundry_service,
      gradient: LinearGradient(
        colors: [Color(0xFF4facfe), Color(0xFF00f2fe)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      displayOrder: 8,
      isPopular: false,
    ),
  ];
}
