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
}
