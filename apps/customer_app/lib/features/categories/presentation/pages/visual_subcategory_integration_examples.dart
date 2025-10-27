// ⚠️ THIS IS AN EXAMPLE/REFERENCE FILE ONLY ⚠️
// This file contains integration pattern examples and is NOT meant to compile.
// It demonstrates various ways to integrate VisualSubcategoryPage into your app.
// Copy and adapt the patterns that fit your use case into your actual code.

// Example: How to integrate VisualSubcategoryPage into your existing navigation

// ignore_for_file: undefined_class, undefined_identifier, unused_element, undefined_method, invalid_use_of_visible_for_testing_member, use_build_context_synchronously

import 'package:flutter/material.dart';
import '../../domain/models/main_category.dart';
import 'visual_subcategory_page.dart';

// The following example classes reference non-existent types for demonstration purposes

/// Example 1: Replace in MainCategoryCard onTap
class MainCategoryCard extends StatelessWidget {
  final MainCategory category;
  
  const MainCategoryCard({super.key, required this.category});
  
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        // OLD WAY:
        // Navigator.of(context).push(
        //   MaterialPageRoute(
        //     builder: (_) => SubCategoriesPage(mainCategory: category),
        //   ),
        // );
        
        // NEW WAY:
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => VisualSubcategoryPage(mainCategory: category),
          ),
        );
      },
      child: Card(
        child: Column(
          children: [
            Image.network(category.imageUrl),
            Text(category.name),
          ],
        ),
      ),
    );
  }
}

/// Example 2: Feature flag for gradual rollout
class CategoryNavigationService {
  static const bool useVisualExperience = true; // Set via remote config
  
  static void navigateToSubcategories(
    BuildContext context,
    MainCategory mainCategory,
  ) {
    if (useVisualExperience) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => VisualSubcategoryPage(mainCategory: mainCategory),
        ),
      );
    } else {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => SubCategoriesPage(mainCategory: mainCategory),
        ),
      );
    }
  }
}

/// Example 3: A/B testing integration
class CategoryService {
  Future<void> openCategory(
    BuildContext context,
    MainCategory category,
  ) async {
    // Log experiment exposure
    final variant = await FirebaseRemoteConfig.instance.getString('subcategory_experience');
    
    // Track which experience user sees
    FirebaseAnalytics.instance.logEvent(
      name: 'category_opened',
      parameters: {
        'category_id': category.id,
        'experience_variant': variant, // 'visual' or 'grid'
      },
    );
    
    // Navigate to appropriate page
    if (variant == 'visual') {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => VisualSubcategoryPage(mainCategory: category),
        ),
      );
    } else {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => SubCategoriesPage(mainCategory: category),
        ),
      );
    }
  }
}

/// Example 4: Deep linking support
class DeepLinkHandler {
  static Route<dynamic>? handleRoute(RouteSettings settings) {
    if (settings.name?.startsWith('/category/') ?? false) {
      final categoryId = settings.name?.split('/').last;
      
      // Fetch category from provider/repository
      return MaterialPageRoute(
        builder: (context) => FutureBuilder<MainCategory>(
          future: CategoryRepository.instance.getCategoryById(categoryId!),
          builder: (context, snapshot) {
            if (snapshot.hasData) {
              return VisualSubcategoryPage(mainCategory: snapshot.data!);
            }
            return const CircularProgressIndicator();
          },
        ),
      );
    }
    return null;
  }
}
