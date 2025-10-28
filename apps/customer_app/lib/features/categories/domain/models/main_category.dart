import 'package:flutter/material.dart';

import 'sub_category.dart';

/// Represents the top-level category displayed on the home screen grid.
class MainCategory {
  final String id;
  final String name;
  final String description;
  final String imageUrl;
  final IconData icon;
  final Gradient gradient;
  final int displayOrder;
  final bool isActive;
  final List<String> highlights;
  final List<SubCategory> subCategories;

  const MainCategory({
    required this.id,
    required this.name,
    required this.description,
    required this.imageUrl,
    required this.icon,
    required this.gradient,
    this.displayOrder = 0,
    this.isActive = true,
    this.highlights = const [],
    this.subCategories = const [],
  });

  bool get hasSubCategories => subCategories.isNotEmpty;

  SubCategory? findSubCategory(String subCategoryId) {
    try {
      return subCategories.firstWhere((sub) => sub.id == subCategoryId);
    } catch (_) {
      return null;
    }
  }

  MainCategory copyWith({
    String? id,
    String? name,
    String? description,
    String? imageUrl,
    IconData? icon,
    Gradient? gradient,
    int? displayOrder,
    bool? isActive,
    List<String>? highlights,
    List<SubCategory>? subCategories,
  }) {
    return MainCategory(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      imageUrl: imageUrl ?? this.imageUrl,
      icon: icon ?? this.icon,
      gradient: gradient ?? this.gradient,
      displayOrder: displayOrder ?? this.displayOrder,
      isActive: isActive ?? this.isActive,
      highlights: highlights ?? this.highlights,
      subCategories: subCategories ?? this.subCategories,
    );
  }
}
