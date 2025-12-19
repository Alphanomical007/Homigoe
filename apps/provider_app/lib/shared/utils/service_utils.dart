import 'package:flutter/material.dart';

class ServiceUtils {
  static IconData getIconData(String iconName) {
    switch (iconName.toLowerCase()) {
      case 'cleaning':
        return Icons.cleaning_services;
      case 'plumbing':
        return Icons.plumbing;
      case 'electrical':
        return Icons.electrical_services;
      case 'painting':
        return Icons.format_paint;
      case 'moving':
        return Icons.local_shipping;
      case 'ac':
        return Icons.ac_unit;
      default:
        return Icons.home_repair_service;
    }
  }

  static String getIconNameFromCategory(dynamic category) {
    if (category == null) {
      return 'home_repair_service';
    }
    final normalized = category.toString().toLowerCase();
    if (normalized.contains('clean')) {
      return 'cleaning_services';
    }
    if (normalized.contains('plumb')) {
      return 'plumbing';
    }
    if (normalized.contains('electric')) {
      return 'electrical_services';
    }
    if (normalized.contains('paint')) {
      return 'format_paint';
    }
    if (normalized.contains('smart')) {
      return 'home';
    }
    if (normalized.contains('ac')) {
      return 'ac_unit';
    }
    return 'home_repair_service';
  }
}
