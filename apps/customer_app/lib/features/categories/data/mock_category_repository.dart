import 'package:flutter/material.dart';

import '../domain/models/main_category.dart';
import '../domain/models/service.dart';
import '../domain/models/service_variant.dart';
import '../domain/models/sub_category.dart';

/// In-memory repository that mirrors the target Firestore data model.
///
/// The mock data keeps the hierarchy small but expressive so the new UI can be
/// validated without touching production services or the cart implementation.
class MockCategoryRepository {
  const MockCategoryRepository();

  List<MainCategory> getMainCategories() => _mainCategories;

  MainCategory? getMainCategoryById(String id) {
    try {
      return _mainCategories.firstWhere((category) => category.id == id);
    } catch (_) {
      return null;
    }
  }

  SubCategory? getSubCategoryById(String id) {
    for (final category in _mainCategories) {
      try {
        return category.subCategories.firstWhere((sub) => sub.id == id);
      } catch (_) {
        continue;
      }
    }
    return null;
  }

  Service? getServiceById(String id) {
    for (final category in _mainCategories) {
      for (final subCategory in category.subCategories) {
        try {
          return subCategory.services.firstWhere((service) => service.id == id);
        } catch (_) {
          continue;
        }
      }
    }
    return null;
  }

  ({MainCategory mainCategory, SubCategory subCategory, Service service})?
      getServiceHierarchy(String serviceId) {
    for (final mainCategory in _mainCategories) {
      for (final subCategory in mainCategory.subCategories) {
        for (final service in subCategory.services) {
          if (service.id == serviceId) {
            return (
              mainCategory: mainCategory,
              subCategory: subCategory,
              service: service,
            );
          }
        }
      }
    }
    return null;
  }

  List<Service> getPopularServices({int limit = 6}) {
    final buffer = <Service>[];
    for (final category in _mainCategories) {
      for (final service in category.subCategories.expand((sub) => sub.services)) {
        if (service.isPopular) buffer.add(service);
      }
    }
    buffer.sort((a, b) => b.rating.compareTo(a.rating));
    return buffer.take(limit).toList();
  }
}

// ---------------------------------------------------------------------------
// Mock data definitions
// ---------------------------------------------------------------------------

const _mainCategories = <MainCategory>[
  MainCategory(
    id: 'home_services',
    name: 'Home Services',
    description: 'Deep cleaning, appliance care, repairs, and handyman services.',
    imageUrl: 'https://images.unsplash.com/photo-1585421514738-01798e348b17?w=800&q=80',
    icon: Icons.home_repair_service,
    gradient: LinearGradient(
      colors: [Color(0xFF667eea), Color(0xFF764ba2)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    displayOrder: 1,
    highlights: [
      'Skilled, background-verified professionals',
      'Eco-friendly products & premium equipment',
      'Upfront pricing with duration estimates',
    ],
    subCategories: [
      SubCategory(
        id: 'cleaning',
        parentCategoryId: 'home_services',
        name: 'Express Home Cleaning',
        description: 'Spotless cleaning for every corner of the house.',
        imageUrl: 'https://images.unsplash.com/photo-1584622650111-993a426fbf0a?w=800&q=80',
        displayOrder: 1,
        highlights: ['Flexible packages', 'Pet friendly'],
        services: [
          Service(
            id: 'cleaning_basic',
            subCategoryId: 'cleaning',
            name: 'Basic Cleaning',
            description: 'Dusting, sweeping, mopping, and surface disinfection for common areas.',
            imageUrl: 'https://images.unsplash.com/photo-1585421514738-01798e348b17?w=800&q=80',
            basePrice: 899,
            durationMinutes: 120,
            rating: 4.5,
            reviewCount: 1250,
            isPopular: true,
            includes: [
              'All room dusting & mopping',
              'Kitchen platform wipe down',
              'Bathroom sanitisation',
            ],
            variants: [
              ServiceVariant(id: '1bhk', name: '1 BHK', price: 899, isDefault: true),
              ServiceVariant(id: '2bhk', name: '2 BHK', price: 1299),
              ServiceVariant(id: '3bhk', name: '3 BHK', price: 1699),
            ],
          ),
          Service(
            id: 'cleaning_deep',
            subCategoryId: 'cleaning',
            name: 'Deep Cleaning',
            description: 'Intensive deep clean including heavy appliances and hard-to-reach areas.',
            imageUrl: 'https://images.unsplash.com/photo-1581578731548-c64695cc6952?w=800&q=80',
            basePrice: 1899,
            durationMinutes: 240,
            rating: 4.7,
            reviewCount: 890,
            isPopular: true,
            includes: [
              'Full kitchen degreasing',
              'Bathroom descaling',
              'Balcony & windows cleaning',
            ],
          ),
        ],
      ),
      SubCategory(
        id: 'ac_services',
        parentCategoryId: 'home_services',
        name: 'AC Service & Repair',
        description: 'Keep your cooling running efficiently round the year.',
        imageUrl: 'https://images.unsplash.com/photo-1628744876497-eb30460be9f6?w=800&q=80',
        displayOrder: 2,
        services: [
          Service(
            id: 'ac_service_standard',
            subCategoryId: 'ac_services',
            name: 'Standard AC Service',
            description: 'Filter cleaning, coil wash, gas level check, and cooling test.',
            imageUrl: 'https://images.unsplash.com/photo-1607400201889-565b1ee75f8e?w=800&q=80',
            basePrice: 699,
            durationMinutes: 75,
            rating: 4.6,
            reviewCount: 2100,
            isPopular: true,
            includes: [
              'Indoor & outdoor unit cleaning',
              'Filter wash',
              'Cooling efficiency test',
            ],
            variants: [
              ServiceVariant(id: 'window', name: 'Window AC', price: 699, isDefault: true),
              ServiceVariant(id: 'split', name: 'Split AC', price: 849),
            ],
          ),
          Service(
            id: 'ac_installation',
            subCategoryId: 'ac_services',
            name: 'AC Installation',
            description: 'Professional installation with copper piping check and vacuuming.',
            imageUrl: 'https://images.unsplash.com/photo-1631545804768-1cf784e29a8a?w=800&q=80',
            basePrice: 1499,
            durationMinutes: 150,
            rating: 4.5,
            reviewCount: 750,
            includes: [
              'Mounting indoor unit',
              'Vacuum & leak test',
              'Demo & usage guidance',
            ],
          ),
        ],
      ),
      SubCategory(
        id: 'plumbing',
        parentCategoryId: 'home_services',
        name: 'Plumber on Demand',
        description: 'From leaks to installations handled by certified plumbers.',
        imageUrl: 'https://images.unsplash.com/photo-1607472586893-edb57bdc0e39?w=800&q=80',
        displayOrder: 3,
        services: [
          Service(
            id: 'plumbing_leak_fix',
            subCategoryId: 'plumbing',
            name: 'Leak Fix & Repair',
            description: 'Fix dripping taps, replace washers, and seal minor leaks.',
            imageUrl: 'https://images.unsplash.com/photo-1607400493520-3de8b5b2616f?w=800&q=80',
            basePrice: 349,
            durationMinutes: 45,
            rating: 4.4,
            reviewCount: 680,
            includes: ['Diagnosis', 'Minor parts replacement', 'Post-repair testing'],
            isPopular: true,
          ),
          Service(
            id: 'plumbing_install',
            subCategoryId: 'plumbing',
            name: 'Fixture Installation',
            description: 'Install new faucets, shower heads, or bathroom accessories.',
            imageUrl: 'https://images.unsplash.com/photo-1620626011761-996317b8d101?w=800&q=80',
            basePrice: 799,
            durationMinutes: 90,
            rating: 4.6,
            reviewCount: 410,
            includes: ['Fixture fitting', 'Sealant application', 'Cleanup'],
          ),
        ],
      ),
    ],
  ),
  MainCategory(
    id: 'personal_care',
    name: 'Personal Care',
    description: 'Salon-quality grooming and spa services delivered at home.',
    imageUrl: 'https://images.unsplash.com/photo-1560066984-138dadb4c035?w=800&q=80',
    icon: Icons.spa,
    gradient: LinearGradient(
      colors: [Color(0xFFfe8c00), Color(0xFFf83600)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    displayOrder: 2,
    highlights: [
      'Experienced beauticians with premium products',
      'Disposable kits & strict hygiene',
    ],
    subCategories: [
      SubCategory(
        id: 'womens_salon',
        parentCategoryId: 'personal_care',
        name: "Salon at Home - Women's",
        description: 'Hair, skin, and nail care curated for women.',
        imageUrl: 'https://images.unsplash.com/photo-1600334129128-685c5582fd35?w=800&q=80',
        displayOrder: 1,
        services: [
          Service(
            id: 'womens_haircut',
            subCategoryId: 'womens_salon',
            name: 'Haircut & Styling',
            description: 'Customised haircut with blow dry and styling.',
            imageUrl: 'https://images.unsplash.com/photo-1522335789203-aabd1fc54bc9?w=800&q=80',
            basePrice: 499,
            durationMinutes: 60,
            rating: 4.8,
            reviewCount: 1450,
            isPopular: true,
            includes: ['Consultation', 'Hair wash', 'Styling'],
            variants: [
              ServiceVariant(id: 'basic', name: 'Classic Cut', price: 499, isDefault: true),
              ServiceVariant(id: 'premium', name: 'Advanced Styling', price: 799),
            ],
          ),
          Service(
            id: 'womens_facial',
            subCategoryId: 'womens_salon',
            name: 'Glow Facial Therapy',
            description: 'Brightening facial kit tailored to your skin type.',
            imageUrl: 'https://images.unsplash.com/photo-1522335789203-aabd1fc54bc9?w=800&q=80',
            basePrice: 899,
            durationMinutes: 75,
            rating: 4.7,
            reviewCount: 980,
            includes: ['Steam & exfoliation', 'Massage', 'Mask & serum'],
          ),
        ],
      ),
      SubCategory(
        id: 'mens_grooming',
        parentCategoryId: 'personal_care',
        name: "Salon at Home - Men's",
        description: 'Professional grooming and beard styling.',
        imageUrl: 'https://images.unsplash.com/photo-1503951914875-452162b0f3f1?w=800&q=80',
        displayOrder: 2,
        services: [
          Service(
            id: 'mens_haircut',
            subCategoryId: 'mens_grooming',
            name: 'Haircut & Beard Combo',
            description: 'Precision haircut with beard styling or shave.',
            imageUrl: 'https://images.unsplash.com/photo-1621605815971-fbc98d665033?w=800&q=80',
            basePrice: 399,
            durationMinutes: 50,
            rating: 4.6,
            reviewCount: 2050,
            isPopular: true,
            includes: ['Consultation', 'Haircut', 'Beard styling/shave'],
          ),
          Service(
            id: 'mens_facial',
            subCategoryId: 'mens_grooming',
            name: "Men's Revitalising Facial",
            description: 'Detox facial designed for men with active charcoal mask.',
            imageUrl: 'https://images.unsplash.com/photo-1516975080664-ed2fc6a32937?w=800&q=80',
            basePrice: 649,
            durationMinutes: 60,
            rating: 4.5,
            reviewCount: 740,
            includes: ['Cleansing', 'Scrub', 'Massage & mask'],
          ),
        ],
      ),
      SubCategory(
        id: 'spa',
        parentCategoryId: 'personal_care',
        name: 'Spa & Massage',
        description: 'Relaxing spa therapies that come to you.',
        imageUrl: 'https://images.unsplash.com/photo-1544161515-4ab6ce6db874?w=800&q=80',
        displayOrder: 3,
        services: [
          Service(
            id: 'spa_full_body',
            subCategoryId: 'spa',
            name: 'Full Body Massage',
            description: '90 minute Swedish massage with essential oils.',
            imageUrl: 'https://images.unsplash.com/photo-1519823359440-234e0f7b779c?w=800&q=80',
            basePrice: 1199,
            durationMinutes: 90,
            rating: 4.8,
            reviewCount: 1320,
            isPopular: true,
            includes: ['Professional masseuse', 'Disinfected kit', 'Post-massage stretching'],
          ),
        ],
      ),
    ],
  ),
  MainCategory(
    id: 'car_wash',
    name: 'Car Wash & Detailing',
    description: 'Premium exterior, interior, and detailing services for your vehicle.',
    imageUrl: 'https://images.unsplash.com/photo-1520340356584-f9917d1eea6f?w=800&q=80',
    icon: Icons.directions_car,
    gradient: LinearGradient(
      colors: [Color(0xFF00c6ff), Color(0xFF0072ff)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    displayOrder: 3,
    subCategories: [
      SubCategory(
        id: 'exterior_wash',
        parentCategoryId: 'car_wash',
        name: 'Exterior Services',
        description: 'High-pressure wash, waxing, and tyre dressing.',
        imageUrl: 'https://images.unsplash.com/photo-1601362840469-51e4d8d58785?w=800&q=80',
        displayOrder: 1,
        services: [
          Service(
            id: 'car_basic_wash',
            subCategoryId: 'exterior_wash',
            name: 'Foam Wash',
            description: 'Snow foam wash, wheel degreasing, and tyre polish.',
            imageUrl: 'https://images.unsplash.com/photo-1520340356584-f9917d1eea6f?w=800&q=80',
            basePrice: 499,
            durationMinutes: 45,
            rating: 4.6,
            reviewCount: 860,
            isPopular: true,
            variants: [
              ServiceVariant(id: 'hatchback', name: 'Hatchback', price: 499, isDefault: true),
              ServiceVariant(id: 'sedan', name: 'Sedan', price: 599),
              ServiceVariant(id: 'suv', name: 'SUV', price: 699),
            ],
          ),
          Service(
            id: 'car_ceramic_coating',
            subCategoryId: 'exterior_wash',
            name: 'Ceramic Coating',
            description: '9H ceramic coat with paint correction and gloss finish.',
            imageUrl: 'https://images.unsplash.com/photo-1601362840469-51e4d8d58785?w=800&q=80',
            basePrice: 5999,
            durationMinutes: 360,
            rating: 4.8,
            reviewCount: 210,
            includes: ['Multi-stage polishing', 'Ceramic layering', '24-hour cure time'],
          ),
        ],
      ),
      SubCategory(
        id: 'interior_detailing',
        parentCategoryId: 'car_wash',
        name: 'Interior Detailing',
        description: 'Deep cleaning of upholstery, dashboards, and AC vents.',
        imageUrl: 'https://images.unsplash.com/photo-1607860108855-64acf2078ed9?w=800&q=80',
        displayOrder: 2,
        services: [
          Service(
            id: 'car_interior_basic',
            subCategoryId: 'interior_detailing',
            name: 'Interior Deep Clean',
            description: 'Vacuuming, shampoo, and sanitisation for cabin and boot.',
            imageUrl: 'https://images.unsplash.com/photo-1607860108855-64acf2078ed9?w=800&q=80',
            basePrice: 1299,
            durationMinutes: 90,
            rating: 4.7,
            reviewCount: 540,
            includes: ['Seats & carpet shampoo', 'Dashboard polish', 'Odour treatment'],
          ),
        ],
      ),
    ],
  ),
  MainCategory(
    id: 'delivery',
    name: 'Hyperlocal Delivery',
    description: 'When you need essential deliveries completed the same day.',
    imageUrl: 'https://images.unsplash.com/photo-1523475472560-d2df97ec485c?w=800&q=80',
    icon: Icons.delivery_dining,
    gradient: LinearGradient(
      colors: [Color(0xFF11998e), Color(0xFF38ef7d)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    displayOrder: 4,
    subCategories: [
      SubCategory(
        id: 'package_delivery',
        parentCategoryId: 'delivery',
        name: 'Package Delivery',
        description: 'Doorstep pickup and delivery within the city limits.',
        imageUrl: 'https://images.unsplash.com/photo-1523475472560-d2df97ec485c?w=800&q=80',
        displayOrder: 1,
        services: [
          Service(
            id: 'delivery_same_day',
            subCategoryId: 'package_delivery',
            name: 'Same Day Delivery',
            description: 'Secure delivery for parcels up to 20 kg with live tracking.',
            imageUrl: 'https://images.unsplash.com/photo-1523475472560-d2df97ec485c?w=800&q=80',
            basePrice: 249,
            durationMinutes: 120,
            rating: 4.4,
            reviewCount: 1890,
            includes: ['Pickup within 60 min', 'Live tracking', 'Delivery confirmation'],
          ),
        ],
      ),
      SubCategory(
        id: 'home_shifting',
        parentCategoryId: 'delivery',
        name: 'Mini Shifting',
        description: 'Small truck rentals for studio or 1 BHK moves.',
        imageUrl: 'https://images.unsplash.com/photo-1600518464441-9154a4dea21b?w=800&q=80',
        displayOrder: 2,
        services: [
          Service(
            id: 'delivery_mini_shift',
            subCategoryId: 'home_shifting',
            name: 'Mini Truck (3 hours)',
            description: 'Driver with helper for short distance moves within the city.',
            imageUrl: 'https://images.unsplash.com/photo-1600518464441-9154a4dea21b?w=800&q=80',
            basePrice: 1799,
            durationMinutes: 180,
            rating: 4.3,
            reviewCount: 420,
            includes: ['Driver & helper', 'Packing blankets', 'Basic rope & tools'],
          ),
        ],
      ),
    ],
  ),
  MainCategory(
    id: 'installation',
    name: 'Installation Services',
    description: 'Certified experts for appliances, electronics, and smart home devices.',
    imageUrl: 'https://images.unsplash.com/photo-1593784991095-a205069470b6?w=800&q=80',
    icon: Icons.settings_input_component,
    gradient: LinearGradient(
      colors: [Color(0xFF30cfd0), Color(0xFF330867)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    displayOrder: 5,
    subCategories: [
      SubCategory(
        id: 'appliance_installation',
        parentCategoryId: 'installation',
        name: 'Appliance Installation',
        description: 'Quick installation of washing machines, chimneys, and more.',
        imageUrl: 'https://images.unsplash.com/photo-1581092160562-40aa08e78837?w=800&q=80',
        displayOrder: 1,
        services: [
          Service(
            id: 'install_washing_machine',
            subCategoryId: 'appliance_installation',
            name: 'Washing Machine Install',
            description: 'Mounting, inlet/outlet connection, demo, and balancing.',
            imageUrl: 'https://images.unsplash.com/photo-1581092160562-40aa08e78837?w=800&q=80',
            basePrice: 699,
            durationMinutes: 60,
            rating: 4.6,
            reviewCount: 950,
            includes: ['Water inlet fix', 'Level check', 'Usage demo'],
          ),
        ],
      ),
      SubCategory(
        id: 'tv_mounting',
        parentCategoryId: 'installation',
        name: 'TV Mounting',
        description: 'Wall mounting with cable management for LED TVs.',
        imageUrl: 'https://images.unsplash.com/photo-1593784991095-a205069470b6?w=800&q=80',
        displayOrder: 2,
        services: [
          Service(
            id: 'install_tv',
            subCategoryId: 'tv_mounting',
            name: 'LED TV Wall Mount',
            description: 'Bracket installation, wire dressing, and demo.',
            imageUrl: 'https://images.unsplash.com/photo-1593784991095-a205069470b6?w=800&q=80',
            basePrice: 549,
            durationMinutes: 70,
            rating: 4.5,
            reviewCount: 1320,
            includes: ['Bracket fitting', 'Cable dressing', 'Usage demo'],
            variants: [
              ServiceVariant(id: 'upto_43', name: 'Up to 43 inch', price: 549, isDefault: true),
              ServiceVariant(id: '44_55', name: '43-55 inch', price: 699),
              ServiceVariant(id: 'above_55', name: 'Above 55 inch', price: 849),
            ],
          ),
        ],
      ),
    ],
  ),
];
