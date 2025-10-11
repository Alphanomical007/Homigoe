import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

/// Represents a main service category (e.g., Home Services, Personal Care)
class MainCategory {
  final String id;
  final String name;
  final String description;
  final String imageUrl;
  final IconData icon;
  final int sortOrder;
  final bool isActive;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const MainCategory({
    required this.id,
    required this.name,
    required this.description,
    required this.imageUrl,
    required this.icon,
    required this.sortOrder,
    this.isActive = true,
    this.createdAt,
    this.updatedAt,
  });

  /// Create from Firestore document
  factory MainCategory.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return MainCategory(
      id: doc.id,
      name: data['name'] ?? '',
      description: data['description'] ?? '',
      imageUrl: data['imageUrl'] ?? '',
      icon: _getIconFromString(data['iconName'] ?? 'home'),
      sortOrder: data['sortOrder'] ?? 0,
      isActive: data['isActive'] ?? true,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate(),
    );
  }

  /// Convert to Firestore document
  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'description': description,
      'imageUrl': imageUrl,
      'iconName': _getStringFromIcon(icon),
      'sortOrder': sortOrder,
      'isActive': isActive,
      'createdAt': createdAt != null ? Timestamp.fromDate(createdAt!) : FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  /// Helper to convert icon string to IconData
  static IconData _getIconFromString(String iconName) {
    switch (iconName) {
      case 'home':
        return Icons.home_repair_service;
      case 'spa':
        return Icons.spa;
      case 'car':
        return Icons.local_car_wash;
      case 'delivery':
        return Icons.delivery_dining;
      case 'build':
        return Icons.build;
      case 'cleaning':
        return Icons.cleaning_services;
      case 'ac':
        return Icons.ac_unit;
      case 'plumbing':
        return Icons.plumbing;
      case 'electrical':
        return Icons.electrical_services;
      case 'painting':
        return Icons.format_paint;
      default:
        return Icons.home_repair_service;
    }
  }

  /// Helper to convert IconData to string
  static String _getStringFromIcon(IconData icon) {
    if (icon == Icons.home_repair_service) return 'home';
    if (icon == Icons.spa) return 'spa';
    if (icon == Icons.local_car_wash) return 'car';
    if (icon == Icons.delivery_dining) return 'delivery';
    if (icon == Icons.build) return 'build';
    if (icon == Icons.cleaning_services) return 'cleaning';
    if (icon == Icons.ac_unit) return 'ac';
    if (icon == Icons.plumbing) return 'plumbing';
    if (icon == Icons.electrical_services) return 'electrical';
    if (icon == Icons.format_paint) return 'painting';
    return 'home';
  }

  MainCategory copyWith({
    String? id,
    String? name,
    String? description,
    String? imageUrl,
    IconData? icon,
    int? sortOrder,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return MainCategory(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      imageUrl: imageUrl ?? this.imageUrl,
      icon: icon ?? this.icon,
      sortOrder: sortOrder ?? this.sortOrder,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MainCategory &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => 'MainCategory(id: $id, name: $name)';
}

/// Demo data for main categories
class MainCategoryData {
  static const List<MainCategory> demoMainCategories = [
    MainCategory(
      id: 'home_services',
      name: 'Home Services',
      description: 'Cleaning, repairs, and home maintenance',
      imageUrl: 'https://images.unsplash.com/photo-1581578731548-c64695cc6952?w=400',
      icon: Icons.home_repair_service,
      sortOrder: 1,
    ),
    MainCategory(
      id: 'personal_care',
      name: 'Personal Care',
      description: 'Salon, spa, and beauty services',
      imageUrl: 'https://images.unsplash.com/photo-1560066984-138dadb4c035?w=400',
      icon: Icons.spa,
      sortOrder: 2,
    ),
    MainCategory(
      id: 'car_wash',
      name: 'Car Wash & Detailing',
      description: 'Professional car cleaning and maintenance',
      imageUrl: 'https://images.unsplash.com/photo-1601362840469-51e4d8d58785?w=400',
      icon: Icons.local_car_wash,
      sortOrder: 3,
    ),
    MainCategory(
      id: 'delivery',
      name: 'Delivery & Moving',
      description: 'Package delivery and relocation services',
      imageUrl: 'https://images.unsplash.com/photo-1566576721346-d4a3b4eaeb55?w=400',
      icon: Icons.delivery_dining,
      sortOrder: 4,
    ),
    MainCategory(
      id: 'installation',
      name: 'Installation & Repair',
      description: 'Appliance installation and technical services',
      imageUrl: 'https://images.unsplash.com/photo-1581092160562-40aa08e78837?w=400',
      icon: Icons.build,
      sortOrder: 5,
    ),
  ];
}
