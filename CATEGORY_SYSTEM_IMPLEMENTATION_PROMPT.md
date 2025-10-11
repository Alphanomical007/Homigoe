# 🚀 CATEGORY SYSTEM IMPLEMENTATION - Complete Implementation Guide

## 📋 EXECUTIVE SUMMARY

This document provides a complete, step-by-step implementation guide to transform the Homigo customer app into a professional multi-level service catalog system similar to Urban Company, with support for unlimited service categories.

**Current State:** Single-level service categories with basic navigation
**Target State:** 3-level hierarchical category system (Main → Sub → Service) with professional UI/UX

---

## 🎯 PROJECT OBJECTIVES

### Primary Goals:
1. ✅ Implement 3-level category hierarchy without breaking existing code
2. ✅ Create separate, dedicated pages for each level (no v3 confusion)
3. ✅ Add new service categories (including Car Wash)
4. ✅ Professional UI matching Urban Company quality
5. ✅ Maintain all existing features (cart, booking, search)
6. ✅ Prepare for admin panel integration (future)

### Success Criteria:
- [x] Category navigation works smoothly (Home → Main Category → Sub Category → Service Detail)
- [x] All services display with images, pricing, ratings
- [x] Add to cart functionality preserved
- [x] No z-index/overlay issues
- [x] Breadcrumb navigation implemented
- [x] Search works across all levels
- [x] Code follows existing architecture patterns

---

## 📊 CURRENT CODE ANALYSIS

### Existing Structure:

```
apps/customer_app/lib/
├── features/
│   ├── home/
│   │   ├── domain/models/
│   │   │   └── service_category.dart (Main categories only - 8 services)
│   │   └── presentation/
│   │       ├── pages/
│   │       │   └── home_page_v2.dart (Current home with category grid)
│   │       └── widgets/
│   │           └── service_category_card.dart
│   ├── services/
│   │   ├── domain/models/
│   │   │   └── sub_service.dart (Flat sub-services, no hierarchy)
│   │   └── presentation/
│   │       ├── pages/
│   │       │   ├── service_detail_page.dart
│   │       │   └── service_detail_page_v2.dart
│   │       └── providers/
│   ├── cart/ (Existing - DO NOT MODIFY)
│   ├── booking/ (Existing - DO NOT MODIFY)
│   ├── search/ (Existing - integrate with categories)
│   └── shell/ (Existing - DO NOT MODIFY)
└── data/models/
    └── service_model.dart (Firestore service model)
```

### Key Observations:
1. **ServiceCategory** (home page) - Only contains main categories (Cleaning, AC, Plumbing, etc.)
2. **SubService** (service detail) - Flat list of sub-services per main category
3. **NO hierarchical relationship** - Missing: Main → Sub Category → Service
4. **Current flow:** Home → Service Detail (direct, skips sub-categories)
5. **service_detail_page_v2.dart exists** - Don't create v3, create NEW files

---

## 🏗️ NEW ARCHITECTURE DESIGN

### 3-Level Hierarchy Structure:

```
LEVEL 1: Main Categories (Root level on home page)
├── Home Services
├── Personal Care
├── Car Wash (NEW)
├── Hyper-Local Delivery
└── Installation Services

LEVEL 2: Sub Categories (Category pages)
├── Home Services →
│   ├── Express Home Cleaning
│   ├── AC Service & Repair
│   ├── Plumber on Demand
│   ├── Electrician on Demand
│   └── On-demand Carpenter
├── Personal Care →
│   ├── Salon at Home - Women's Services
│   ├── Salon at Home - Men's Services
│   └── Men's Grooming
└── Car Wash →
    ├── Exterior Services
    ├── Interior Services
    └── Full Detailing

LEVEL 3: Services (Actual bookable services)
├── Plumber on Demand →
│   ├── Tap/Mixer Repair (₹349, 45 min, 4.5★)
│   ├── Drain Cleaning (₹599, 60 min, 4.3★)
│   ├── Toilet Installation (₹1,299, 120 min, 4.6★)
│   └── Bathroom Fitting (₹899, 90 min, 4.4★)
└── Salon at Home - Women's →
    ├── Haircut & Styling (₹299, 45 min, 4.6★)
    ├── Hair Spa Treatment (₹799, 90 min, 4.8★)
    ├── Facial (₹499, 60 min, 4.7★)
    └── Manicure & Pedicure (₹399, 75 min, 4.5★)
```

---

## 📦 NEW FILES TO CREATE

### 1. Data Models (Domain Layer)

#### File: `lib/features/categories/domain/models/main_category.dart`
```dart
/// Main category (Level 1) - Root categories shown on home page
class MainCategory {
  final String id;
  final String name;
  final String description;
  final String imageUrl;
  final IconData icon;
  final Gradient gradient;
  final int displayOrder;
  final bool isActive;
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
    this.subCategories = const [],
  });
}
```

#### File: `lib/features/categories/domain/models/sub_category.dart`
```dart
/// Sub category (Level 2) - Shown on category detail page
class SubCategory {
  final String id;
  final String parentCategoryId;
  final String name;
  final String description;
  final String imageUrl;
  final int displayOrder;
  final bool isActive;
  final int serviceCount;
  final List<Service> services;

  const SubCategory({
    required this.id,
    required this.parentCategoryId,
    required this.name,
    required this.description,
    required this.imageUrl,
    this.displayOrder = 0,
    this.isActive = true,
    this.serviceCount = 0,
    this.services = const [],
  });
}
```

#### File: `lib/features/categories/domain/models/service.dart`
```dart
/// Service (Level 3) - Actual bookable service with variants
class Service {
  final String id;
  final String subCategoryId;
  final String name;
  final String description;
  final String imageUrl;
  final double basePrice;
  final String priceModel; // 'fixed', 'hourly', 'quote_based'
  final int durationMinutes;
  final double rating;
  final int reviewCount;
  final bool isPopular;
  final List<String> includes;
  final List<ServiceVariant> variants;

  const Service({
    required this.id,
    required this.subCategoryId,
    required this.name,
    required this.description,
    required this.imageUrl,
    required this.basePrice,
    this.priceModel = 'fixed',
    required this.durationMinutes,
    this.rating = 0.0,
    this.reviewCount = 0,
    this.isPopular = false,
    this.includes = const [],
    this.variants = const [],
  });

  String get formattedPrice {
    switch (priceModel) {
      case 'hourly':
        return '₹${basePrice.toStringAsFixed(0)}/hr';
      case 'quote_based':
        return 'Get Quote';
      case 'fixed':
      default:
        return '₹${basePrice.toStringAsFixed(0)}';
    }
  }

  String get formattedDuration {
    if (durationMinutes < 60) return '${durationMinutes}min';
    final hours = durationMinutes ~/ 60;
    final minutes = durationMinutes % 60;
    return minutes == 0 ? '${hours}h' : '${hours}h ${minutes}min';
  }

  String get ratingText {
    if (reviewCount == 0) return 'New';
    return '${rating.toStringAsFixed(1)}★ ($reviewCount)';
  }
}
```

#### File: `lib/features/categories/domain/models/service_variant.dart`
```dart
/// Service variant (pricing tiers - e.g., 1BHK, 2BHK for cleaning)
class ServiceVariant {
  final String id;
  final String serviceId;
  final String name;
  final String description;
  final double price;
  final bool isDefault;

  const ServiceVariant({
    required this.id,
    required this.serviceId,
    required this.name,
    required this.description,
    required this.price,
    this.isDefault = false,
  });
}
```

---

### 2. Mock Data Repository

#### File: `lib/features/categories/data/mock_category_repository.dart`
```dart
/// Mock data for demo mode - Will be replaced with Firestore later
class MockCategoryRepository {
  
  // MAIN CATEGORIES (Level 1)
  static List<MainCategory> getMainCategories() {
    return [
      MainCategory(
        id: 'home_services',
        name: 'Home Services',
        description: 'Essential home maintenance & repair services',
        imageUrl: 'https://images.unsplash.com/photo-1581578731548-c64695cc6952',
        icon: Icons.home_repair_service,
        gradient: LinearGradient(
          colors: [Color(0xFF667eea), Color(0xFF764ba2)],
        ),
        displayOrder: 1,
        subCategories: _homeServicesSubCategories,
      ),
      MainCategory(
        id: 'personal_care',
        name: 'Personal Care',
        description: 'Beauty & grooming services at your doorstep',
        imageUrl: 'https://images.unsplash.com/photo-1560066984-138dadb4c035',
        icon: Icons.spa,
        gradient: LinearGradient(
          colors: [Color(0xFFf093fb), Color(0xFFf5576c)],
        ),
        displayOrder: 2,
        subCategories: _personalCareSubCategories,
      ),
      MainCategory(
        id: 'car_wash',
        name: 'Car Wash',
        description: 'Professional car cleaning & detailing',
        imageUrl: 'https://images.unsplash.com/photo-1520340356584-f9917d1eea6f',
        icon: Icons.directions_car,
        gradient: LinearGradient(
          colors: [Color(0xFF11998e), Color(0xFF38ef7d)],
        ),
        displayOrder: 3,
        subCategories: _carWashSubCategories,
      ),
      MainCategory(
        id: 'delivery',
        name: 'Hyper-Local Delivery',
        description: 'Fast delivery for anything, anywhere',
        imageUrl: 'https://images.unsplash.com/photo-1566576721346-d4a3b4eaeb55',
        icon: Icons.delivery_dining,
        gradient: LinearGradient(
          colors: [Color(0xFF4facfe), Color(0xFF00f2fe)],
        ),
        displayOrder: 4,
        subCategories: _deliverySubCategories,
      ),
    ];
  }

  // SUB CATEGORIES - HOME SERVICES
  static final List<SubCategory> _homeServicesSubCategories = [
    SubCategory(
      id: 'cleaning',
      parentCategoryId: 'home_services',
      name: 'Express Home Cleaning',
      description: 'Professional deep cleaning with eco-friendly products',
      imageUrl: 'https://images.unsplash.com/photo-1585421514738-01798e348b17',
      displayOrder: 1,
      services: _cleaningServices,
    ),
    SubCategory(
      id: 'ac_service',
      parentCategoryId: 'home_services',
      name: 'AC Service & Repair',
      description: 'Expert AC servicing, repair, and installation',
      imageUrl: 'https://images.unsplash.com/photo-1628744876497-eb30460be9f6',
      displayOrder: 2,
      services: _acServices,
    ),
    SubCategory(
      id: 'plumber',
      parentCategoryId: 'home_services',
      name: 'Plumber on Demand',
      description: 'Quick and reliable plumbing solutions',
      imageUrl: 'https://images.unsplash.com/photo-1607472586893-edb57bdc0e39',
      displayOrder: 3,
      services: _plumberServices,
    ),
    SubCategory(
      id: 'electrician',
      parentCategoryId: 'home_services',
      name: 'Electrician on Demand',
      description: 'Licensed electricians for all electrical needs',
      imageUrl: 'https://images.unsplash.com/photo-1621905252507-b35492cc74b4',
      displayOrder: 4,
      services: _electricianServices,
    ),
    SubCategory(
      id: 'carpenter',
      parentCategoryId: 'home_services',
      name: 'On-demand Carpenter',
      description: 'Custom furniture and expert woodwork',
      imageUrl: 'https://images.unsplash.com/photo-1604580864964-0e3e6c3b5b7a',
      displayOrder: 5,
      services: _carpenterServices,
    ),
  ];

  // SUB CATEGORIES - PERSONAL CARE
  static final List<SubCategory> _personalCareSubCategories = [
    SubCategory(
      id: 'salon_women',
      parentCategoryId: 'personal_care',
      name: 'Salon at Home - Women\'s',
      description: 'Professional beauty services for women',
      imageUrl: 'https://images.unsplash.com/photo-1560066984-138dadb4c035',
      displayOrder: 1,
      services: _womensSalonServices,
    ),
    SubCategory(
      id: 'salon_men',
      parentCategoryId: 'personal_care',
      name: 'Salon at Home - Men\'s',
      description: 'Grooming services for men',
      imageUrl: 'https://images.unsplash.com/photo-1503951914875-452162b0f3f1',
      displayOrder: 2,
      services: _mensSalonServices,
    ),
    SubCategory(
      id: 'spa',
      parentCategoryId: 'personal_care',
      name: 'Spa & Massage',
      description: 'Relaxing spa treatments at home',
      imageUrl: 'https://images.unsplash.com/photo-1544161515-4ab6ce6db874',
      displayOrder: 3,
      services: _spaServices,
    ),
  ];

  // SUB CATEGORIES - CAR WASH (NEW)
  static final List<SubCategory> _carWashSubCategories = [
    SubCategory(
      id: 'car_exterior',
      parentCategoryId: 'car_wash',
      name: 'Exterior Services',
      description: 'Exterior wash, polish, and coating',
      imageUrl: 'https://images.unsplash.com/photo-1520340356584-f9917d1eea6f',
      displayOrder: 1,
      services: _carExteriorServices,
    ),
    SubCategory(
      id: 'car_interior',
      parentCategoryId: 'car_wash',
      name: 'Interior Services',
      description: 'Deep interior cleaning and sanitization',
      imageUrl: 'https://images.unsplash.com/photo-1607860108855-64acf2078ed9',
      displayOrder: 2,
      services: _carInteriorServices,
    ),
    SubCategory(
      id: 'car_detailing',
      parentCategoryId: 'car_wash',
      name: 'Full Detailing',
      description: 'Complete car detailing packages',
      imageUrl: 'https://images.unsplash.com/photo-1601362840469-51e4d8d58785',
      displayOrder: 3,
      services: _carDetailingServices,
    ),
  ];

  // SERVICES - CLEANING
  static final List<Service> _cleaningServices = [
    Service(
      id: 'basic_cleaning',
      subCategoryId: 'cleaning',
      name: 'Basic Cleaning',
      description: 'Essential cleaning for all rooms',
      imageUrl: 'https://images.unsplash.com/photo-1585421514738-01798e348b17',
      basePrice: 499,
      durationMinutes: 120,
      rating: 4.5,
      reviewCount: 1250,
      isPopular: true,
      includes: [
        'Dusting all surfaces',
        'Vacuum cleaning',
        'Mopping floors',
        'Bathroom cleaning',
      ],
      variants: [
        ServiceVariant(
          id: 'basic_1bhk',
          serviceId: 'basic_cleaning',
          name: '1 BHK',
          description: 'Suitable for 1 bedroom apartments',
          price: 499,
          isDefault: true,
        ),
        ServiceVariant(
          id: 'basic_2bhk',
          serviceId: 'basic_cleaning',
          name: '2 BHK',
          description: 'Suitable for 2 bedroom apartments',
          price: 699,
        ),
        ServiceVariant(
          id: 'basic_3bhk',
          serviceId: 'basic_cleaning',
          name: '3 BHK',
          description: 'Suitable for 3 bedroom apartments',
          price: 899,
        ),
      ],
    ),
    Service(
      id: 'deep_cleaning',
      subCategoryId: 'cleaning',
      name: 'Deep Cleaning',
      description: 'Intensive cleaning including hard-to-reach areas',
      imageUrl: 'https://images.unsplash.com/photo-1581578731548-c64695cc6952',
      basePrice: 1499,
      durationMinutes: 240,
      rating: 4.7,
      reviewCount: 890,
      isPopular: true,
      includes: [
        'All basic cleaning services',
        'Kitchen deep clean',
        'Bathroom scrubbing',
        'Balcony cleaning',
        'Window cleaning',
      ],
      variants: [
        ServiceVariant(
          id: 'deep_1bhk',
          serviceId: 'deep_cleaning',
          name: '1 BHK',
          description: 'Complete deep cleaning',
          price: 1499,
          isDefault: true,
        ),
        ServiceVariant(
          id: 'deep_2bhk',
          serviceId: 'deep_cleaning',
          name: '2 BHK',
          description: 'Complete deep cleaning',
          price: 1999,
        ),
        ServiceVariant(
          id: 'deep_3bhk',
          serviceId: 'deep_cleaning',
          name: '3 BHK',
          description: 'Complete deep cleaning',
          price: 2499,
        ),
      ],
    ),
    // Add more cleaning services...
  ];

  // SERVICES - PLUMBER
  static final List<Service> _plumberServices = [
    Service(
      id: 'tap_repair',
      subCategoryId: 'plumber',
      name: 'Tap/Mixer Repair',
      description: 'Fix dripping taps and mixer issues',
      imageUrl: 'https://images.unsplash.com/photo-1607472586893-edb57bdc0e39',
      basePrice: 349,
      durationMinutes: 45,
      rating: 4.5,
      reviewCount: 680,
      isPopular: true,
      includes: [
        'Inspection',
        'Leak detection',
        'Repair or replacement',
        'Testing',
      ],
    ),
    Service(
      id: 'drain_cleaning',
      subCategoryId: 'plumber',
      name: 'Drain Cleaning',
      description: 'Clear blocked drains and pipes',
      imageUrl: 'https://images.unsplash.com/photo-1584622650111-993a426fbf0a',
      basePrice: 599,
      durationMinutes: 60,
      rating: 4.3,
      reviewCount: 420,
      includes: [
        'Inspection',
        'Blockage removal',
        'Pipe cleaning',
        'Anti-clog treatment',
      ],
    ),
    Service(
      id: 'toilet_installation',
      subCategoryId: 'plumber',
      name: 'Toilet Installation',
      description: 'Complete toilet fitting and plumbing',
      imageUrl: 'https://images.unsplash.com/photo-1620626011761-996317b8d101',
      basePrice: 1299,
      durationMinutes: 120,
      rating: 4.6,
      reviewCount: 290,
      includes: [
        'Old toilet removal',
        'New toilet installation',
        'Plumbing connections',
        'Testing & cleanup',
      ],
    ),
    // Add more plumber services...
  ];

  // SERVICES - CAR WASH (NEW)
  static final List<Service> _carExteriorServices = [
    Service(
      id: 'basic_wash',
      subCategoryId: 'car_exterior',
      name: 'Basic Car Wash',
      description: 'Exterior foam wash with shampoo',
      imageUrl: 'https://images.unsplash.com/photo-1520340356584-f9917d1eea6f',
      basePrice: 299,
      durationMinutes: 30,
      rating: 4.4,
      reviewCount: 520,
      isPopular: true,
      includes: [
        'Exterior foam wash',
        'Tire cleaning',
        'Window cleaning',
        'Drying with microfiber',
      ],
      variants: [
        ServiceVariant(
          id: 'wash_sedan',
          serviceId: 'basic_wash',
          name: 'Sedan/Hatchback',
          description: 'For standard cars',
          price: 299,
          isDefault: true,
        ),
        ServiceVariant(
          id: 'wash_suv',
          serviceId: 'basic_wash',
          name: 'SUV/MUV',
          description: 'For larger vehicles',
          price: 399,
        ),
      ],
    ),
    Service(
      id: 'ceramic_coating',
      subCategoryId: 'car_exterior',
      name: 'Ceramic Coating',
      description: 'Professional ceramic paint protection',
      imageUrl: 'https://images.unsplash.com/photo-1601362840469-51e4d8d58785',
      basePrice: 8999,
      durationMinutes: 480,
      rating: 4.8,
      reviewCount: 180,
      isPopular: true,
      includes: [
        'Paint correction',
        '9H ceramic coating',
        '3-year warranty',
        'Water repellent finish',
      ],
    ),
    // Add more car exterior services...
  ];

  static final List<Service> _carInteriorServices = [
    Service(
      id: 'interior_clean',
      subCategoryId: 'car_interior',
      name: 'Interior Deep Cleaning',
      description: 'Complete interior vacuum and sanitization',
      imageUrl: 'https://images.unsplash.com/photo-1607860108855-64acf2078ed9',
      basePrice: 599,
      durationMinutes: 60,
      rating: 4.5,
      reviewCount: 380,
      isPopular: true,
      includes: [
        'Vacuum cleaning',
        'Dashboard polishing',
        'Seat cleaning',
        'Odor removal',
      ],
    ),
    // Add more car interior services...
  ];

  // Helper methods
  static MainCategory? getCategoryById(String id) {
    try {
      return getMainCategories().firstWhere((cat) => cat.id == id);
    } catch (e) {
      return null;
    }
  }

  static SubCategory? getSubCategoryById(String id) {
    for (var category in getMainCategories()) {
      try {
        return category.subCategories.firstWhere((sub) => sub.id == id);
      } catch (e) {
        continue;
      }
    }
    return null;
  }

  static Service? getServiceById(String id) {
    for (var category in getMainCategories()) {
      for (var subCategory in category.subCategories) {
        try {
          return subCategory.services.firstWhere((service) => service.id == id);
        } catch (e) {
          continue;
        }
      }
    }
    return null;
  }
}
```

---

### 3. Presentation Pages

#### File: `lib/features/categories/presentation/pages/main_categories_page.dart`
```dart
/// NOT NEEDED - Use existing home_page_v2.dart
/// Just update home page to navigate to sub_categories_page
```

#### File: `lib/features/categories/presentation/pages/sub_categories_page.dart`
```dart
import 'package:flutter/material.dart';
import '../../domain/models/main_category.dart';
import '../../domain/models/sub_category.dart';
import '../../data/mock_category_repository.dart';
import '../widgets/sub_category_card.dart';
import '../widgets/breadcrumb_navigation.dart';
import 'services_listing_page.dart';

/// Sub-categories page (Level 2)
/// Shows list of sub-categories for a selected main category
class SubCategoriesPage extends StatelessWidget {
  final String categoryId;
  
  const SubCategoriesPage({
    super.key,
    required this.categoryId,
  });

  @override
  Widget build(BuildContext context) {
    final category = MockCategoryRepository.getCategoryById(categoryId);
    
    if (category == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Category Not Found')),
        body: const Center(child: Text('Category not found')),
      );
    }

    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      body: CustomScrollView(
        slivers: [
          // App Bar with hero image
          SliverAppBar(
            expandedHeight: 200,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(category.name),
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Image.network(
                    category.imageUrl,
                    fit: BoxFit.cover,
                  ),
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Colors.black.withOpacity(0.7),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          
          // Breadcrumb
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: BreadcrumbNavigation(
                items: [
                  BreadcrumbItem(label: 'Home', onTap: () => Navigator.pop(context)),
                  BreadcrumbItem(label: category.name),
                ],
              ),
            ),
          ),

          // Description
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                category.description,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 24)),

          // Sub-categories grid
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.85,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
              ),
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final subCategory = category.subCategories[index];
                  return SubCategoryCard(
                    subCategory: subCategory,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => ServicesListingPage(
                            subCategoryId: subCategory.id,
                          ),
                        ),
                      );
                    },
                  );
                },
                childCount: category.subCategories.length,
              ),
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 100)),
        ],
      ),
    );
  }
}
```

#### File: `lib/features/categories/presentation/pages/services_listing_page.dart`
```dart
import 'package:flutter/material.dart';
import '../../domain/models/sub_category.dart';
import '../../domain/models/service.dart';
import '../../data/mock_category_repository.dart';
import '../widgets/service_card.dart';
import '../widgets/breadcrumb_navigation.dart';
import 'service_detail_page.dart';

/// Services listing page (Level 3)
/// Shows all services for a selected sub-category
class ServicesListingPage extends StatefulWidget {
  final String subCategoryId;
  
  const ServicesListingPage({
    super.key,
    required this.subCategoryId,
  });

  @override
  State<ServicesListingPage> createState() => _ServicesListingPageState();
}

class _ServicesListingPageState extends State<ServicesListingPage> {
  String _sortBy = 'popular'; // 'popular', 'price_low', 'price_high', 'rating'
  
  @override
  Widget build(BuildContext context) {
    final subCategory = MockCategoryRepository.getSubCategoryById(widget.subCategoryId);
    
    if (subCategory == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Not Found')),
        body: const Center(child: Text('Sub-category not found')),
      );
    }

    // Sort services
    final services = List<Service>.from(subCategory.services);
    _sortServices(services);

    // Get parent category for breadcrumb
    final parentCategory = MockCategoryRepository.getMainCategories()
        .firstWhere((cat) => cat.id == subCategory.parentCategoryId);

    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: AppBar(
        title: Text(subCategory.name),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.sort),
            onSelected: (value) {
              setState(() {
                _sortBy = value;
              });
            },
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'popular', child: Text('Most Popular')),
              const PopupMenuItem(value: 'rating', child: Text('Highest Rated')),
              const PopupMenuItem(value: 'price_low', child: Text('Price: Low to High')),
              const PopupMenuItem(value: 'price_high', child: Text('Price: High to Low')),
            ],
          ),
        ],
      ),
      body: CustomScrollView(
        slivers: [
          // Breadcrumb
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: BreadcrumbNavigation(
                items: [
                  BreadcrumbItem(
                    label: 'Home',
                    onTap: () => Navigator.popUntil(context, (route) => route.isFirst),
                  ),
                  BreadcrumbItem(
                    label: parentCategory.name,
                    onTap: () => Navigator.pop(context),
                  ),
                  BreadcrumbItem(label: subCategory.name),
                ],
              ),
            ),
          ),

          // Services list
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final service = services[index];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: ServiceCard(
                      service: service,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => ServiceDetailPage(
                              serviceId: service.id,
                            ),
                          ),
                        );
                      },
                      onAddToCart: () {
                        _addToCart(context, service);
                      },
                    ),
                  );
                },
                childCount: services.length,
              ),
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 100)),
        ],
      ),
    );
  }

  void _sortServices(List<Service> services) {
    switch (_sortBy) {
      case 'popular':
        services.sort((a, b) => b.reviewCount.compareTo(a.reviewCount));
        break;
      case 'rating':
        services.sort((a, b) => b.rating.compareTo(a.rating));
        break;
      case 'price_low':
        services.sort((a, b) => a.basePrice.compareTo(b.basePrice));
        break;
      case 'price_high':
        services.sort((a, b) => b.basePrice.compareTo(a.basePrice));
        break;
    }
  }

  void _addToCart(BuildContext context, Service service) {
    // TODO: Integrate with existing cart system
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${service.name} added to cart')),
    );
  }
}
```

#### File: `lib/features/categories/presentation/pages/service_detail_page.dart`
```dart
/// Enhanced service detail page with variant selection
/// This will replace or enhance the existing service_detail_page_v2.dart
/// Includes:
/// - Image gallery
/// - Variant selector (if multiple variants)
/// - What's included section
/// - Add to cart with quantity
/// - Related services
/// - Reviews section
```

---

### 4. UI Widgets

#### File: `lib/features/categories/presentation/widgets/sub_category_card.dart`
```dart
import 'package:flutter/material.dart';
import '../../domain/models/sub_category.dart';

class SubCategoryCard extends StatelessWidget {
  final SubCategory subCategory;
  final VoidCallback onTap;

  const SubCategoryCard({
    super.key,
    required this.subCategory,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Card(
      clipBehavior: Clip.antiAlias,
      elevation: 2,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image
            Expanded(
              flex: 3,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.network(
                    subCategory.imageUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        color: theme.colorScheme.surfaceVariant,
                        child: Icon(
                          Icons.image_not_supported,
                          size: 48,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      );
                    },
                  ),
                  // Service count badge
                  if (subCategory.serviceCount > 0)
                    Positioned(
                      top: 8,
                      right: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.primaryContainer,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '${subCategory.serviceCount} services',
                          style: theme.textTheme.labelSmall,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            
            // Content
            Expanded(
              flex: 2,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      subCategory.name,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subCategory.description,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
```

#### File: `lib/features/categories/presentation/widgets/service_card.dart`
```dart
import 'package:flutter/material.dart';
import '../../domain/models/service.dart';

class ServiceCard extends StatelessWidget {
  final Service service;
  final VoidCallback onTap;
  final VoidCallback onAddToCart;

  const ServiceCard({
    super.key,
    required this.service,
    required this.onTap,
    required this.onAddToCart,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Card(
      clipBehavior: Clip.antiAlias,
      elevation: 2,
      child: InkWell(
        onTap: onTap,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image
            Container(
              width: 120,
              height: 140,
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceVariant,
              ),
              child: Image.network(
                service.imageUrl,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Icon(
                    Icons.image_not_supported,
                    size: 48,
                    color: theme.colorScheme.onSurfaceVariant,
                  );
                },
              ),
            ),
            
            // Content
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Title & popular badge
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            service.name,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (service.isPopular)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.primaryContainer,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              'Popular',
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: theme.colorScheme.onPrimaryContainer,
                              ),
                            ),
                          ),
                      ],
                    ),
                    
                    const SizedBox(height: 4),
                    
                    // Rating
                    Row(
                      children: [
                        Icon(
                          Icons.star,
                          size: 16,
                          color: Colors.amber[700],
                        ),
                        const SizedBox(width: 4),
                        Text(
                          service.ratingText,
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                    
                    const SizedBox(height: 8),
                    
                    // Duration
                    Row(
                      children: [
                        Icon(
                          Icons.access_time,
                          size: 14,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          service.formattedDuration,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                    
                    const SizedBox(height: 12),
                    
                    // Price & Add button
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          service.formattedPrice,
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: theme.colorScheme.primary,
                          ),
                        ),
                        FilledButton.tonalIcon(
                          onPressed: onAddToCart,
                          icon: const Icon(Icons.add_shopping_cart, size: 18),
                          label: const Text('Add'),
                          style: FilledButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
```

#### File: `lib/features/categories/presentation/widgets/breadcrumb_navigation.dart`
```dart
import 'package:flutter/material.dart';

class BreadcrumbItem {
  final String label;
  final VoidCallback? onTap;

  const BreadcrumbItem({
    required this.label,
    this.onTap,
  });
}

class BreadcrumbNavigation extends StatelessWidget {
  final List<BreadcrumbItem> items;

  const BreadcrumbNavigation({
    super.key,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Row(
      children: [
        for (int i = 0; i < items.length; i++) ...[
          if (i > 0)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Icon(
                Icons.chevron_right,
                size: 16,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          if (items[i].onTap != null)
            InkWell(
              onTap: items[i].onTap,
              borderRadius: BorderRadius.circular(4),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                child: Text(
                  items[i].label,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.primary,
                    decoration: TextDecoration.underline,
                  ),
                ),
              ),
            )
          else
            Text(
              items[i].label,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
            ),
        ],
      ],
    );
  }
}
```

---

## 🔄 MODIFICATIONS TO EXISTING FILES

### 1. Update Home Page Navigation

**File:** `lib/features/home/presentation/pages/home_page_v2.dart`

**Change:** Update the category card tap handler to navigate to sub-categories page

```dart
// FIND this section (around line 190):
ServiceCategoryCard(
  category: category,
  onTap: () {
    HomigoHaptics.lightImpact();
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ServiceDetailPageV2(
          serviceId: category.id,
          categoryName: category.name,
        ),
      ),
    );
  },
)

// REPLACE with:
ServiceCategoryCard(
  category: category,
  onTap: () {
    HomigoHaptics.lightImpact();
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => SubCategoriesPage(
          categoryId: category.id,
        ),
      ),
    );
  },
)

// ADD import at top:
import '../../../categories/presentation/pages/sub_categories_page.dart';
```

### 2. Update service_category.dart Model

**File:** `lib/features/home/domain/models/service_category.dart`

**Change:** Add reference to new category system (optional - for gradual migration)

```dart
// Add at the end of the file:

/// Migration helper - Maps old ServiceCategory to new MainCategory
extension ServiceCategoryExtension on ServiceCategory {
  String get categoryIdForNewSystem {
    // Map old IDs to new main category IDs
    switch (id) {
      case 'cleaning':
      case 'ac':
      case 'plumbing':
      case 'electrical':
      case 'painting':
      case 'carpentry':
        return 'home_services';
      case 'furniture':
        return 'home_services';
      case 'laundry':
        return 'personal_care';
      default:
        return 'home_services';
    }
  }
}
```

---

## 📱 NAVIGATION FLOW DIAGRAM

```
┌─────────────────────────────────────────────────────────────────┐
│ APP SHELL (Bottom Navigation)                                   │
│ [Home] [Discover] [Activity] [Cart]                            │
└─────────────────────────────────────────────────────────────────┘
              │
              ▼
┌─────────────────────────────────────────────────────────────────┐
│ HOME PAGE (home_page_v2.dart)                                   │
│ ┌─────────────────────────────────────────────────────────────┐ │
│ │ MAIN CATEGORIES GRID (Level 1)                              │ │
│ │ [Home Services] [Personal Care] [Car Wash] [Delivery]      │ │
│ └─────────────────────────────────────────────────────────────┘ │
└─────────────────────────────────────────────────────────────────┘
              │ (tap category)
              ▼
┌─────────────────────────────────────────────────────────────────┐
│ SUB-CATEGORIES PAGE (sub_categories_page.dart) **NEW**         │
│ ┌─────────────────────────────────────────────────────────────┐ │
│ │ Breadcrumb: Home > Home Services                            │ │
│ └─────────────────────────────────────────────────────────────┘ │
│ ┌─────────────────────────────────────────────────────────────┐ │
│ │ SUB-CATEGORIES GRID (Level 2)                               │ │
│ │ [Cleaning] [AC Service] [Plumber] [Electrician] [Carpenter]│ │
│ └─────────────────────────────────────────────────────────────┘ │
└─────────────────────────────────────────────────────────────────┘
              │ (tap sub-category)
              ▼
┌─────────────────────────────────────────────────────────────────┐
│ SERVICES LISTING PAGE (services_listing_page.dart) **NEW**     │
│ ┌─────────────────────────────────────────────────────────────┐ │
│ │ Breadcrumb: Home > Home Services > Plumber                  │ │
│ └─────────────────────────────────────────────────────────────┘ │
│ ┌─────────────────────────────────────────────────────────────┐ │
│ │ SERVICES LIST (Level 3)                                     │ │
│ │ [Tap Repair - ₹349] [Add]                                   │ │
│ │ [Drain Cleaning - ₹599] [Add]                               │ │
│ │ [Toilet Installation - ₹1,299] [Add]                        │ │
│ └─────────────────────────────────────────────────────────────┘ │
└─────────────────────────────────────────────────────────────────┘
              │ (tap service)
              ▼
┌─────────────────────────────────────────────────────────────────┐
│ SERVICE DETAIL PAGE (service_detail_page.dart) **ENHANCED**    │
│ ┌─────────────────────────────────────────────────────────────┐ │
│ │ Full service details with variants, images, reviews         │ │
│ │ [Select variant] [Add to Cart] [Book Now]                   │ │
│ └─────────────────────────────────────────────────────────────┘ │
└─────────────────────────────────────────────────────────────────┘
              │ (add to cart)
              ▼
┌─────────────────────────────────────────────────────────────────┐
│ CART PAGE (cart_page.dart) - EXISTING, NO CHANGES              │
└─────────────────────────────────────────────────────────────────┘
```

---

## ✅ IMPLEMENTATION CHECKLIST

### Phase 1: Data Layer (2-3 hours)
- [ ] Create `lib/features/categories/` folder structure
- [ ] Create `domain/models/main_category.dart`
- [ ] Create `domain/models/sub_category.dart`
- [ ] Create `domain/models/service.dart`
- [ ] Create `domain/models/service_variant.dart`
- [ ] Create `data/mock_category_repository.dart`
- [ ] Add all MVP service data (Home Services, Personal Care, Car Wash, Delivery)
- [ ] Add helper methods (getCategoryById, getSubCategoryById, etc.)
- [ ] Test data retrieval with simple console prints

### Phase 2: UI Widgets (1-2 hours)
- [ ] Create `presentation/widgets/sub_category_card.dart`
- [ ] Create `presentation/widgets/service_card.dart`
- [ ] Create `presentation/widgets/breadcrumb_navigation.dart`
- [ ] Create `presentation/widgets/variant_selector.dart` (for service detail)
- [ ] Test widgets in isolation with mock data

### Phase 3: Pages (3-4 hours)
- [ ] Create `presentation/pages/sub_categories_page.dart`
- [ ] Create `presentation/pages/services_listing_page.dart`
- [ ] Create `presentation/pages/service_detail_page.dart` (enhanced)
- [ ] Implement sorting functionality (popular, price, rating)
- [ ] Implement breadcrumb navigation
- [ ] Test page navigation flow

### Phase 4: Integration (2-3 hours)
- [ ] Update `home_page_v2.dart` to navigate to sub-categories page
- [ ] Connect service detail page to existing cart system
- [ ] Connect to existing booking flow
- [ ] Update search functionality to search across all levels
- [ ] Test end-to-end flow: Home → Category → Sub → Service → Cart

### Phase 5: Polish & Testing (2-3 hours)
- [ ] Add loading states
- [ ] Add error handling
- [ ] Add empty states
- [ ] Test all navigation scenarios
- [ ] Test add to cart from different levels
- [ ] Test breadcrumb navigation (back button behavior)
- [ ] Check for z-index/overlay issues
- [ ] Test on different screen sizes
- [ ] Performance testing (smooth 60fps scrolling)

### Phase 6: Documentation (1 hour)
- [ ] Document new file structure
- [ ] Add code comments
- [ ] Create quick reference guide
- [ ] Document data model relationships
- [ ] Add future integration notes (Firestore, admin panel)

**Total Estimated Time: 11-16 hours**

---

## 🚨 CRITICAL RULES

### DO NOT:
1. ❌ Modify any admin panel code
2. ❌ Change existing cart implementation
3. ❌ Modify booking system
4. ❌ Change authentication flow
5. ❌ Create "v3" files (create new files with clear names)
6. ❌ Break existing home page functionality
7. ❌ Modify Firebase configuration
8. ❌ Change app shell or bottom navigation

### DO:
1. ✅ Create new folder: `lib/features/categories/`
2. ✅ Use existing design system (theme, colors, spacing)
3. ✅ Follow existing code patterns
4. ✅ Test after each phase
5. ✅ Commit after each major step
6. ✅ Keep all existing features working
7. ✅ Use clear, descriptive file names
8. ✅ Add comprehensive comments

---

## 🎨 UI/UX SPECIFICATIONS

### Design System:
- **Use existing theme** from `app_theme.dart`
- **Card elevation:** 2-4 (subtle shadows)
- **Border radius:** 12-16px for cards
- **Spacing:** Follow existing `AppSpacing` constants
- **Typography:** Use `theme.textTheme.*`
- **Colors:** Use `theme.colorScheme.*`

### Responsive Design:
- **Grid:** 2 columns on mobile, 3-4 on tablet
- **Card aspect ratio:** 0.85 for sub-categories
- **Min touch target:** 48x48 dp
- **Safe area:** Respect notches and bottom bars

### Animations:
- **Hero animations:** For category images
- **Ripple effects:** On all tappable elements
- **Page transitions:** Material page route (default slide)
- **Loading:** Circular progress indicator
- **Empty state:** Friendly icon + message

---

## 🔮 FUTURE ENHANCEMENTS (Post-MVP)

### Phase 2 Features:
- [ ] Firestore integration (replace mock data)
- [ ] Admin panel connection (CRUD operations)
- [ ] Image upload from admin panel
- [ ] Service search with filters
- [ ] Favorite services
- [ ] Recently viewed services
- [ ] Popular services section on home
- [ ] Seasonal promotions
- [ ] Service recommendations

### Phase 3 Features:
- [ ] Location-based service availability
- [ ] Dynamic pricing (surge, discounts)
- [ ] Service packages/bundles
- [ ] Subscription services
- [ ] Loyalty points integration
- [ ] Provider profiles
- [ ] Service scheduling calendar
- [ ] In-app chat with providers

---

## 📞 SUPPORT & TROUBLESHOOTING

### Common Issues:

**Issue: Navigation not working**
- Solution: Check route names and context
- Ensure MaterialPageRoute is used
- Verify Navigator.push returns BuildContext

**Issue: Images not loading**
- Solution: Check network permissions
- Use errorBuilder for fallback
- Ensure URLs are valid

**Issue: Z-index/overlay problems**
- Solution: Check Stack widget usage
- Verify Material/Scaffold hierarchy
- Use positioned widgets correctly

**Issue: Cart integration not working**
- Solution: Check existing cart model
- Verify service ID mapping
- Test with existing cart_page.dart

**Issue: Breadcrumb navigation incorrect**
- Solution: Track navigation stack
- Use Navigator.popUntil correctly
- Test back button behavior

---

## 🎯 SUCCESS METRICS

### Must Pass:
- ✅ All 3 levels of navigation work smoothly
- ✅ No breaking changes to existing features
- ✅ Cart integration works seamlessly
- ✅ Booking flow uninterrupted
- ✅ No console errors or warnings
- ✅ Smooth 60fps scrolling
- ✅ All images load or show fallback
- ✅ Breadcrumb navigation accurate

### Performance:
- Page load time: < 300ms
- Image load time: < 1s
- Navigation transition: < 200ms
- Add to cart: < 100ms

---

## 📝 FINAL NOTES

This implementation guide provides a complete roadmap to transform the Homigo customer app into a professional multi-level service catalog. The architecture is designed to:

1. **Not break existing code** - All changes are additive
2. **Follow existing patterns** - Maintains code consistency
3. **Scale for future** - Ready for Firestore and admin panel
4. **Professional UX** - Matches Urban Company quality
5. **Flexible categories** - Easy to add new services

**Start with Phase 1 (Data Layer)** and proceed systematically. Test thoroughly after each phase. Commit frequently with clear messages.

**Questions or issues?** Refer to this document for guidance.

---

## 🚀 READY TO START!

**First command:**
```bash
cd apps/customer_app
mkdir -p lib/features/categories/domain/models
mkdir -p lib/features/categories/data
mkdir -p lib/features/categories/presentation/pages
mkdir -p lib/features/categories/presentation/widgets
```

**Then create the first file:**
`lib/features/categories/domain/models/main_category.dart`

Let's build an amazing super app! 🎉
