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
      for (final service in category.subCategories.expand(
        (sub) => sub.services,
      )) {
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

final List<MainCategory> _mainCategories = <MainCategory>[
  MainCategory(
    id: 'home_services',
    name: 'Home Services',
    description:
        'Deep cleaning, appliance care, repairs, and handyman services.',
    imageUrl:
        'https://images.unsplash.com/photo-1585421514738-01798e348b17?auto=format&fit=crop&w=900&q=80',
    icon: Icons.home_repair_service,
    gradient: LinearGradient(
      colors: [Color(0xFF667eea), Color(0xFF764ba2)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    displayOrder: 1,
    highlights: [
      'Top-rated pros',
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
        imageUrl:
            'https://images.unsplash.com/photo-1584622650111-993a426fbf0a?w=800&q=80',
        displayOrder: 1,
        highlights: ['Flexible packages', 'Pet friendly'],
        services: [
          Service(
            id: 'cleaning_basic',
            subCategoryId: 'cleaning',
            name: 'Basic Cleaning',
            description:
                'Dusting, sweeping, mopping, and surface disinfection for common areas.',
            imageUrl:
                'https://images.unsplash.com/photo-1585421514738-01798e348b17?w=800&q=80',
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
              ServiceVariant(
                id: '1bhk',
                name: '1 BHK',
                price: 899,
                isDefault: true,
              ),
              ServiceVariant(id: '2bhk', name: '2 BHK', price: 1299),
              ServiceVariant(id: '3bhk', name: '3 BHK', price: 1699),
            ],
          ),
          Service(
            id: 'cleaning_deep',
            subCategoryId: 'cleaning',
            name: 'Deep Cleaning',
            description:
                'Intensive deep clean including heavy appliances and hard-to-reach areas.',
            imageUrl:
                'https://images.unsplash.com/photo-1581578731548-c64695cc6952?w=800&q=80',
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
          Service(
            id: 'cleaning_moveout',
            subCategoryId: 'cleaning',
            name: 'Move-out Deep Clean',
            description:
                'End-of-lease cleaning with appliance detailing and wall spot treatment.',
            imageUrl:
                'https://images.unsplash.com/photo-1527515637462-cff94eecc1ac?w=800&q=80',
            basePrice: 2799,
            durationMinutes: 360,
            rating: 4.6,
            reviewCount: 540,
            includes: [
              'Stain removal for walls & switches',
              'All appliance exterior polish',
              'Professional-grade disinfectants',
            ],
            badges: ['Recommended for landlords'],
          ),
        ],
      ),
      SubCategory(
        id: 'ac_services',
        parentCategoryId: 'home_services',
        name: 'AC Service & Repair',
        description: 'Keep your cooling running efficiently round the year.',
        imageUrl:
            'https://images.unsplash.com/photo-1628744876497-eb30460be9f6?w=800&q=80',
        displayOrder: 2,
        services: [
          Service(
            id: 'ac_service_standard',
            subCategoryId: 'ac_services',
            name: 'Standard AC Service',
            description:
                'Filter cleaning, coil wash, gas level check, and cooling test.',
            imageUrl:
                'https://images.unsplash.com/photo-1607400201889-565b1ee75f8e?w=800&q=80',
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
              ServiceVariant(
                id: 'window',
                name: 'Window AC',
                price: 699,
                isDefault: true,
              ),
              ServiceVariant(id: 'split', name: 'Split AC', price: 849),
            ],
          ),
          Service(
            id: 'ac_installation',
            subCategoryId: 'ac_services',
            name: 'AC Installation',
            description:
                'Professional installation with copper piping check and vacuuming.',
            imageUrl:
                'https://images.unsplash.com/photo-1570129477492-45c003edd2be?auto=format&fit=crop&w=900&q=80',
            basePrice: 1499,
            durationMinutes: 150,
            rating: 4.5,
            reviewCount: 750,
            includes: [
              'Mounting indoor unit',
              'Vacuum & leak test',
              'Usage guidance and safety checks',
            ],
          ),
        ],
      ),
      SubCategory(
        id: 'plumbing',
        parentCategoryId: 'home_services',
        name: 'Plumber on Demand',
        description:
            'From leaks to installations handled by certified plumbers.',
        imageUrl:
            'https://images.unsplash.com/photo-1607472586893-edb57bdc0e39?w=800&q=80',
        displayOrder: 3,
        services: [
          Service(
            id: 'plumbing_leak_fix',
            subCategoryId: 'plumbing',
            name: 'Leak Fix & Repair',
            description:
                'Fix dripping taps, replace washers, and seal minor leaks.',
            imageUrl:
                'https://images.unsplash.com/photo-1503387762-592deb58ef4e?auto=format&fit=crop&w=900&q=80',
            basePrice: 349,
            durationMinutes: 45,
            rating: 4.4,
            reviewCount: 680,
            includes: [
              'Diagnosis',
              'Minor parts replacement',
              'Post-repair testing',
            ],
            isPopular: true,
          ),
          Service(
            id: 'plumbing_install',
            subCategoryId: 'plumbing',
            name: 'Fixture Installation',
            description:
                'Install new faucets, shower heads, or bathroom accessories.',
            imageUrl:
                'https://images.unsplash.com/photo-1620626011761-996317b8d101?w=800&q=80',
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
    imageUrl:
        'https://images.unsplash.com/photo-1560066984-138dadb4c035?auto=format&fit=crop&w=900&q=80',
    icon: Icons.spa,
    gradient: LinearGradient(
      colors: [Color(0xFFfe8c00), Color(0xFFf83600)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    displayOrder: 2,
    highlights: [
      'Salon-quality at home',
      'Experienced beauticians with premium products',
      'Disposable kits & strict hygiene',
    ],
    subCategories: [
      SubCategory(
        id: 'womens_salon',
        parentCategoryId: 'personal_care',
        name: "Salon at Home - Women's",
        description: 'Hair, skin, and nail care curated for women.',
        imageUrl:
            'https://images.unsplash.com/photo-1600334129128-685c5582fd35?w=800&q=80',
        displayOrder: 1,
        services: [
          Service(
            id: 'womens_haircut',
            subCategoryId: 'womens_salon',
            name: 'Haircut & Styling',
            description: 'Customised haircut with blow dry and styling.',
            imageUrl:
                'https://images.unsplash.com/photo-1522335789203-aabd1fc54bc9?w=800&q=80',
            basePrice: 499,
            durationMinutes: 60,
            rating: 4.8,
            reviewCount: 1450,
            isPopular: true,
            includes: ['Consultation', 'Hair wash', 'Styling'],
            variants: [
              ServiceVariant(
                id: 'basic',
                name: 'Classic Cut',
                price: 499,
                isDefault: true,
              ),
              ServiceVariant(
                id: 'premium',
                name: 'Advanced Styling',
                price: 799,
              ),
            ],
          ),
          Service(
            id: 'womens_facial',
            subCategoryId: 'womens_salon',
            name: 'Glow Facial Therapy',
            description: 'Brightening facial kit tailored to your skin type.',
            imageUrl:
                'https://images.unsplash.com/photo-1522335789203-aabd1fc54bc9?w=800&q=80',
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
        imageUrl:
            'https://images.unsplash.com/photo-1503951914875-452162b0f3f1?w=800&q=80',
        displayOrder: 2,
        services: [
          Service(
            id: 'mens_haircut',
            subCategoryId: 'mens_grooming',
            name: 'Haircut & Beard Combo',
            description: 'Precision haircut with beard styling or shave.',
            imageUrl:
                'https://images.unsplash.com/photo-1621605815971-fbc98d665033?w=800&q=80',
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
            description:
                'Detox facial designed for men with active charcoal mask.',
            imageUrl:
                'https://images.unsplash.com/photo-1516975080664-ed2fc6a32937?w=800&q=80',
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
        imageUrl:
            'https://images.unsplash.com/photo-1544161515-4ab6ce6db874?w=800&q=80',
        displayOrder: 3,
        services: [
          Service(
            id: 'spa_full_body',
            subCategoryId: 'spa',
            name: 'Full Body Massage',
            description: '90 minute Swedish massage with essential oils.',
            imageUrl:
                'https://images.unsplash.com/photo-1505751172876-fa1923c5c528?auto=format&fit=crop&w=900&q=80',
            basePrice: 1199,
            durationMinutes: 90,
            rating: 4.8,
            reviewCount: 1320,
            isPopular: true,
            includes: [
              'Professional masseuse',
              'Disinfected kit',
              'Post-massage stretching',
            ],
          ),
          Service(
            id: 'spa_aromatherapy',
            subCategoryId: 'spa',
            name: 'Aromatherapy Ritual',
            description:
                'Therapeutic essential oil massage with guided relaxation.',
            imageUrl:
                'https://images.unsplash.com/photo-1556228720-195a672e8a03?w=800&q=80',
            basePrice: 1699,
            durationMinutes: 75,
            rating: 4.9,
            reviewCount: 610,
            includes: [
              'Custom oil blend',
              'Breathwork guidance',
              'Relaxation music setup',
            ],
          ),
        ],
      ),
    ],
  ),
  MainCategory(
    id: 'car_wash',
    name: 'Car Wash & Detailing',
    description:
        'Premium exterior, interior, and detailing services for your vehicle.',
    imageUrl:
        'https://images.unsplash.com/photo-1520340356584-f9917d1eea6f?auto=format&fit=crop&w=900&q=80',
    icon: Icons.directions_car,
    gradient: LinearGradient(
      colors: [Color(0xFF00c6ff), Color(0xFF0072ff)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    displayOrder: 3,
    highlights: [
      'Showroom finish',
      'Water-saving foam wash',
      'Premium detailing add-ons',
    ],
    subCategories: [
      SubCategory(
        id: 'exterior_wash',
        parentCategoryId: 'car_wash',
        name: 'Exterior Services',
        description: 'High-pressure wash, waxing, and tyre dressing.',
        imageUrl:
            'https://images.unsplash.com/photo-1601362840469-51e4d8d58785?w=800&q=80',
        displayOrder: 1,
        services: [
          Service(
            id: 'car_basic_wash',
            subCategoryId: 'exterior_wash',
            name: 'Foam Wash',
            description: 'Snow foam wash, wheel degreasing, and tyre polish.',
            imageUrl:
                'https://images.unsplash.com/photo-1520340356584-f9917d1eea6f?w=800&q=80',
            basePrice: 499,
            durationMinutes: 45,
            rating: 4.6,
            reviewCount: 860,
            isPopular: true,
            variants: [
              ServiceVariant(
                id: 'hatchback',
                name: 'Hatchback',
                price: 499,
                isDefault: true,
              ),
              ServiceVariant(id: 'sedan', name: 'Sedan', price: 599),
              ServiceVariant(id: 'suv', name: 'SUV', price: 699),
            ],
          ),
          Service(
            id: 'car_ceramic_coating',
            subCategoryId: 'exterior_wash',
            name: 'Ceramic Coating',
            description:
                '9H ceramic coat with paint correction and gloss finish.',
            imageUrl:
                'https://images.unsplash.com/photo-1601362840469-51e4d8d58785?w=800&q=80',
            basePrice: 5999,
            durationMinutes: 360,
            rating: 4.8,
            reviewCount: 210,
            includes: [
              'Multi-stage polishing',
              'Ceramic layering',
              '24-hour cure time',
            ],
          ),
        ],
      ),
      SubCategory(
        id: 'interior_detailing',
        parentCategoryId: 'car_wash',
        name: 'Interior Detailing',
        description: 'Deep cleaning of upholstery, dashboards, and AC vents.',
        imageUrl:
            'https://images.unsplash.com/photo-1607860108855-64acf2078ed9?w=800&q=80',
        displayOrder: 2,
        services: [
          Service(
            id: 'car_interior_basic',
            subCategoryId: 'interior_detailing',
            name: 'Interior Deep Clean',
            description:
                'Vacuuming, shampoo, and sanitisation for cabin and boot.',
            imageUrl:
                'https://images.unsplash.com/photo-1607860108855-64acf2078ed9?w=800&q=80',
            basePrice: 1299,
            durationMinutes: 90,
            rating: 4.7,
            reviewCount: 540,
            includes: [
              'Seats & carpet shampoo',
              'Dashboard polish',
              'Odour treatment',
            ],
          ),
          Service(
            id: 'car_cabin_sanitise',
            subCategoryId: 'interior_detailing',
            name: 'Cabin Ozone Sanitisation',
            description:
                'Medical-grade odour removal and AC vent disinfection.',
            imageUrl:
                'https://images.unsplash.com/photo-1568605114967-8130f3a36994?auto=format&fit=crop&w=900&q=80',
            basePrice: 1599,
            durationMinutes: 75,
            rating: 4.6,
            reviewCount: 315,
            includes: [
              'Ozone treatment',
              'AC vent fogging',
              'Anti-bacterial wipe down',
            ],
            badges: ['Pet friendly'],
          ),
        ],
      ),
    ],
  ),
  MainCategory(
    id: 'delivery',
    name: 'Hyperlocal Delivery',
    description: 'When you need essential deliveries completed the same day.',
    imageUrl:
        'https://images.unsplash.com/photo-1523475472560-d2df97ec485c?auto=format&fit=crop&w=900&q=80',
    icon: Icons.delivery_dining,
    gradient: LinearGradient(
      colors: [Color(0xFF11998e), Color(0xFF38ef7d)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    displayOrder: 4,
    highlights: [
      'On-time every time',
      'Rider verification & live tracking',
      'Same-day delivery specialists',
    ],
    subCategories: [
      SubCategory(
        id: 'package_delivery',
        parentCategoryId: 'delivery',
        name: 'Package Delivery',
        description: 'Doorstep pickup and delivery within the city limits.',
        imageUrl:
            'https://images.unsplash.com/photo-1523475472560-d2df97ec485c?w=800&q=80',
        displayOrder: 1,
        services: [
          Service(
            id: 'delivery_same_day',
            subCategoryId: 'package_delivery',
            name: 'Same Day Delivery',
            description:
                'Secure delivery for parcels up to 20 kg with live tracking.',
            imageUrl:
                'https://images.unsplash.com/photo-1523475472560-d2df97ec485c?w=800&q=80',
            basePrice: 249,
            durationMinutes: 120,
            rating: 4.4,
            reviewCount: 1890,
            includes: [
              'Pickup within 60 min',
              'Live tracking',
              'Delivery confirmation',
            ],
          ),
          Service(
            id: 'delivery_express_bike',
            subCategoryId: 'package_delivery',
            name: 'Express Courier Bike',
            description:
                'Two-hour document delivery with rider verification and OTP handoff.',
            imageUrl:
                'https://images.unsplash.com/photo-1529400971008-f566de0e6dfc?auto=format&fit=crop&w=900&q=80',
            basePrice: 349,
            durationMinutes: 90,
            rating: 4.7,
            reviewCount: 720,
            includes: [
              'Tamper-proof bag',
              'Live pickup photo',
              'Recipient OTP confirmation',
            ],
            badges: ['Corporate friendly'],
          ),
        ],
      ),
      SubCategory(
        id: 'home_shifting',
        parentCategoryId: 'delivery',
        name: 'Mini Shifting',
        description: 'Small truck rentals for studio or 1 BHK moves.',
        imageUrl:
            'https://images.unsplash.com/photo-1600518464441-9154a4dea21b?w=800&q=80',
        displayOrder: 2,
        services: [
          Service(
            id: 'delivery_mini_shift',
            subCategoryId: 'home_shifting',
            name: 'Mini Truck (3 hours)',
            description:
                'Driver with helper for short distance moves within the city.',
            imageUrl:
                'https://images.unsplash.com/photo-1600518464441-9154a4dea21b?w=800&q=80',
            basePrice: 1799,
            durationMinutes: 180,
            rating: 4.3,
            reviewCount: 420,
            includes: [
              'Driver & helper',
              'Packing blankets',
              'Basic rope & tools',
            ],
          ),
        ],
      ),
    ],
  ),
  MainCategory(
    id: 'installation',
    name: 'Installation Services',
    description:
        'Certified experts for appliances, electronics, and smart home devices.',
    imageUrl:
        'https://images.unsplash.com/photo-1593784991095-a205069470b6?auto=format&fit=crop&w=900&q=80',
    icon: Icons.settings_input_component,
    gradient: LinearGradient(
      colors: [Color(0xFF30cfd0), Color(0xFF330867)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    displayOrder: 5,
    highlights: [
      'Trusted technicians',
      'Certified for all major brands',
      'Smart setup guidance',
    ],
    subCategories: [
      SubCategory(
        id: 'appliance_installation',
        parentCategoryId: 'installation',
        name: 'Appliance Installation',
        description:
            'Quick installation of washing machines, chimneys, and more.',
        imageUrl:
            'https://images.unsplash.com/photo-1581092160562-40aa08e78837?w=800&q=80',
        displayOrder: 1,
        services: [
          Service(
            id: 'install_washing_machine',
            subCategoryId: 'appliance_installation',
            name: 'Washing Machine Install',
            description:
              'Mounting, inlet/outlet connection, usage walkthrough, and balancing.',
            imageUrl:
                'https://images.unsplash.com/photo-1581092160562-40aa08e78837?w=800&q=80',
            basePrice: 699,
            durationMinutes: 60,
            rating: 4.6,
            reviewCount: 950,
            includes: ['Water inlet fix', 'Level check', 'Usage demo'],
          ),
          Service(
            id: 'install_chimney',
            subCategoryId: 'appliance_installation',
            name: 'Kitchen Chimney Mount',
            description:
                'Duct routing, mounting, and suction optimisation for wall chimneys.',
            imageUrl:
                'https://images.unsplash.com/photo-1543353071-10c8ba85a904?w=800&q=80',
            basePrice: 1199,
            durationMinutes: 120,
            rating: 4.7,
            reviewCount: 610,
            includes: [
              'Bracket mounting',
              'Duct pipe sealing',
              'Maintenance tips and operation overview',
            ],
          ),
        ],
      ),
      SubCategory(
        id: 'tv_mounting',
        parentCategoryId: 'installation',
        name: 'TV Mounting',
        description: 'Wall mounting with cable management for LED TVs.',
        imageUrl:
            'https://images.unsplash.com/photo-1593784991095-a205069470b6?w=800&q=80',
        displayOrder: 2,
        services: [
          Service(
            id: 'install_tv',
            subCategoryId: 'tv_mounting',
            name: 'LED TV Wall Mount',
            description: 'Bracket installation, wire dressing, and demo.',
            imageUrl:
                'https://images.unsplash.com/photo-1593784991095-a205069470b6?w=800&q=80',
            basePrice: 549,
            durationMinutes: 70,
            rating: 4.5,
            reviewCount: 1320,
            includes: ['Bracket fitting', 'Cable dressing', 'Usage walkthrough'],
            variants: [
              ServiceVariant(
                id: 'upto_43',
                name: 'Up to 43 inch',
                price: 549,
                isDefault: true,
              ),
              ServiceVariant(id: '44_55', name: '43-55 inch', price: 699),
              ServiceVariant(id: 'above_55', name: 'Above 55 inch', price: 849),
            ],
          ),
        ],
      ),
    ],
  ),
  MainCategory(
    id: 'smart_home',
    name: 'Smart Home & Automation',
    description:
        'Connected living experiences with security, ambience, and convenience.',
    imageUrl:
        'https://images.unsplash.com/photo-1507668077129-56e32842fceb?auto=format&fit=crop&w=900&q=80',
    icon: Icons.device_hub,
    gradient: LinearGradient(
      colors: [Color(0xFF8e2de2), Color(0xFF4a00e0)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    displayOrder: 6,
    highlights: [
      'Certified smart experts',
      'Seamless integration with Alexa, Google, and HomeKit',
    ],
    subCategories: [
      SubCategory(
        id: 'smart_security',
        parentCategoryId: 'smart_home',
        name: 'Smart Security',
        description:
            'Protect your home with intelligent locks and surveillance.',
        imageUrl:
            'https://images.unsplash.com/photo-1515378791036-0648a3ef77b2?auto=format&fit=crop&w=900&q=80',
        displayOrder: 1,
        services: [
          Service(
            id: 'smart_lock_install',
            subCategoryId: 'smart_security',
            name: 'Smart Door Lock Installation',
            description:
                'Biometric, PIN, and app-controlled lock fitted with door alignment.',
            imageUrl:
                'https://images.unsplash.com/photo-1516383607781-913a19294fd1?w=800&q=80',
            basePrice: 2999,
            durationMinutes: 120,
            rating: 4.8,
            reviewCount: 540,
            includes: [
              'Door measurement',
              'Companion app pairing',
              'Security audit checklist',
            ],
            badges: ['Best seller'],
          ),
          Service(
            id: 'cctv_pro_guard',
            subCategoryId: 'smart_security',
            name: 'Pro CCTV Setup (4 Cameras)',
            description:
                'Outdoor-ready IP cameras with mobile alerts and 24/7 recording.',
            imageUrl:
                'https://images.unsplash.com/photo-1554284126-aa88f22d8b74?auto=format&fit=crop&w=900&q=80',
            basePrice: 6499,
            durationMinutes: 240,
            rating: 4.7,
            reviewCount: 310,
            includes: [
              'Wiring & conduit',
              'NVR configuration',
              'Mobile app training',
            ],
          ),
        ],
      ),
      SubCategory(
        id: 'ambient_lighting',
        parentCategoryId: 'smart_home',
        name: 'Ambient Lighting',
        description: 'Dynamic lighting plans for every room and mood.',
        imageUrl:
            'https://images.unsplash.com/photo-1505693416388-ac5ce068fe85?w=800&q=80',
        displayOrder: 2,
        services: [
          Service(
            id: 'lighting_starter',
            subCategoryId: 'ambient_lighting',
            name: 'Smart Lighting Starter Kit',
            description:
                'Bracket installation, wire dressing, and usage walkthrough.',
            imageUrl:
                'https://images.unsplash.com/photo-1497493292307-31c376b6e479?w=800&q=80',
            basePrice: 4999,
            durationMinutes: 180,
            rating: 4.9,
            reviewCount: 420,
            includes: [
              'Bracket fitting',
              'Cable dressing',
              'Usage walkthrough',
              'Voice pairing',
              'Power backup checklist',
            ],
          ),
          Service(
            id: 'lighting_mood_plan',
            subCategoryId: 'ambient_lighting',
            name: 'Mood Lighting Design Plan',
            description:
                'Consultation-led design with layered lighting and automation map.',
            imageUrl:
                'https://images.unsplash.com/photo-1461988091159-192b6df7054f?w=800&q=80',
            basePrice: 3499,
            durationMinutes: 150,
            rating: 4.6,
            reviewCount: 190,
            includes: [
              '3D mood board',
              'Fixture recommendations',
              'Energy efficiency guide',
            ],
            badges: ['Design focused'],
          ),
        ],
      ),
      SubCategory(
        id: 'voice_integration',
        parentCategoryId: 'smart_home',
        name: 'Voice Integration',
        description:
            'Train your home to respond to voice commands across devices.',
        imageUrl:
            'https://images.unsplash.com/photo-1518770660439-4636190af475?w=800&q=80',
        displayOrder: 3,
        services: [
          Service(
            id: 'voice_assistant_setup',
            subCategoryId: 'voice_integration',
            name: 'Voice Assistant Setup',
            description:
                'Personalised routines and device linking for Alexa or Google Home.',
            imageUrl:
                'https://images.unsplash.com/photo-1506126613408-eca07ce68773?auto=format&fit=crop&w=900&q=80',
            basePrice: 1299,
            durationMinutes: 75,
            rating: 4.8,
            reviewCount: 860,
            includes: [
              'Routine scripting',
              'User training',
              'Profile personalisation',
            ],
          ),
          Service(
            id: 'home_theatre_voice',
            subCategoryId: 'voice_integration',
            name: 'Home Theatre Voice Control',
            description:
                'Hands-free control for AV receivers, streaming, and lighting scenes.',
            imageUrl:
                'https://images.unsplash.com/photo-1485846234645-a62644f84728?w=800&q=80',
            basePrice: 2199,
            durationMinutes: 120,
            rating: 4.7,
            reviewCount: 320,
            includes: [
              'Universal remote configuration',
              'Scene linking',
              'Testing & support',
            ],
            badges: ['Cinema ready'],
          ),
        ],
      ),
    ],
  ),
  MainCategory(
    id: 'health_wellness',
    name: 'Health & Wellness',
    description:
        'Holistic wellness sessions with certified experts at your doorstep.',
    imageUrl:
        'https://images.unsplash.com/photo-1517832207067-4db24a2ae47c?auto=format&fit=crop&w=900&q=80',
    icon: Icons.self_improvement,
    gradient: LinearGradient(
      colors: [Color(0xFF56ab2f), Color(0xFFA8E063)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    displayOrder: 7,
    highlights: [
      'Certified wellness experts',
      'Tailored programs for every fitness level',
      'Background-verified wellness coaches',
    ],
    subCategories: [
      SubCategory(
        id: 'personal_training',
        parentCategoryId: 'health_wellness',
        name: 'Personal Training',
        description: 'Goal-based workouts guided by certified trainers.',
        imageUrl:
            'https://images.unsplash.com/photo-1517836357463-d25dfeac3438?w=800&q=80',
        displayOrder: 1,
        services: [
          Service(
            id: 'training_fatloss',
            subCategoryId: 'personal_training',
            name: 'Fat Loss Bootcamp',
            description:
                'HIIT and strength combo sessions with progress tracking.',
            imageUrl:
                'https://images.unsplash.com/photo-1571019614242-c5c5dee9f50b?w=800&q=80',
            basePrice: 1899,
            durationMinutes: 75,
            rating: 4.9,
            reviewCount: 540,
            includes: [
              'Body composition test',
              'Weekly progress reports',
              'Nutrition guide',
            ],
            badges: ['Top rated'],
          ),
          Service(
            id: 'training_strength',
            subCategoryId: 'personal_training',
            name: 'Strength & Conditioning',
            description:
                'Periodised strength plan with equipment guidance and mobility work.',
            imageUrl:
                'https://images.unsplash.com/photo-1534367610401-9f5ed68180aa?w=800&q=80',
            basePrice: 2099,
            durationMinutes: 90,
            rating: 4.8,
            reviewCount: 310,
            includes: [
              'Custom workout calendar',
              'Mobility drills',
              'Trainer follow-ups',
            ],
          ),
        ],
      ),
      SubCategory(
        id: 'yoga_mindfulness',
        parentCategoryId: 'health_wellness',
        name: 'Yoga & Mindfulness',
        description: 'Mind-body balance with guided flows and meditation.',
        imageUrl:
            'https://images.unsplash.com/photo-1526401485004-46910ecc8e51?w=800&q=80',
        displayOrder: 2,
        services: [
          Service(
            id: 'yoga_power',
            subCategoryId: 'yoga_mindfulness',
            name: 'Power Yoga Session',
            description: 'Dynamic flow to build endurance and core stability.',
            imageUrl:
                'https://images.unsplash.com/photo-1545205597-3d9d02c29597?w=800&q=80',
            basePrice: 1099,
            durationMinutes: 70,
            rating: 4.7,
            reviewCount: 420,
            includes: [
              'Breathwork primer',
              'Posture correction',
              'Cooldown stretches',
            ],
          ),
          Service(
            id: 'yoga_sound_healing',
            subCategoryId: 'yoga_mindfulness',
            name: 'Sound Healing Meditation',
            description:
                'Crystal bowl therapy with guided meditation and journaling prompts.',
            imageUrl:
                'https://images.unsplash.com/photo-1528712306091-ed0763094c98?w=800&q=80',
            basePrice: 1599,
            durationMinutes: 80,
            rating: 4.9,
            reviewCount: 270,
            includes: [
              'Sound bath setup',
              'Guided meditation',
              'Reflection workbook',
            ],
            badges: ['Anxiety relief'],
          ),
        ],
      ),
      SubCategory(
        id: 'nutrition_coaching',
        parentCategoryId: 'health_wellness',
        name: 'Nutrition Coaching',
        description: 'Personalised meal planning with licensed nutritionists.',
        imageUrl:
            'https://images.unsplash.com/photo-1512621776951-a57141f2eefd?w=800&q=80',
        displayOrder: 3,
        services: [
          Service(
            id: 'nutrition_reset',
            subCategoryId: 'nutrition_coaching',
            name: '30-Day Reset Plan',
            description:
                'Holistic nutrition reboot with weekly consults and recipes.',
            imageUrl:
                'https://images.unsplash.com/photo-1466637574441-749b8f19452f?w=800&q=80',
            basePrice: 2499,
            durationMinutes: 60,
            rating: 4.8,
            reviewCount: 390,
            includes: ['Macro planning', 'Grocery list', 'Habit tracker'],
          ),
          Service(
            id: 'nutrition_sport',
            subCategoryId: 'nutrition_coaching',
            name: 'Sports Nutrition Consultation',
            description:
                'Performance-focused diet plan aligned with your training cycle.',
            imageUrl:
                'https://images.unsplash.com/photo-1504674900247-0877df9cc836?w=800&q=80',
            basePrice: 2199,
            durationMinutes: 75,
            rating: 4.7,
            reviewCount: 210,
            includes: [
              'Supplement audit',
              'Competition prep plan',
              'Follow-up check-in',
            ],
          ),
        ],
      ),
    ],
  ),
  MainCategory(
    id: 'events_experiences',
    name: 'Events & Experiences',
    description:
        'Memorable celebrations with curated decor, catering, and photography.',
    imageUrl:
        'https://images.unsplash.com/photo-1522708323590-d24dbb6b0267?auto=format&fit=crop&w=900&q=80',
    icon: Icons.celebration,
    gradient: LinearGradient(
      colors: [Color(0xFFFF512F), Color(0xFFF09819)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    displayOrder: 8,
    highlights: [
      'Curated celebrations',
      'Event specialists with 500+ successful experiences',
      'Moodboards and menu tastings before every event',
    ],
    subCategories: [
      SubCategory(
        id: 'event_photography',
        parentCategoryId: 'events_experiences',
        name: 'Event Photography',
        description: 'Story-led photography and films for intimate gatherings.',
        imageUrl:
            'https://images.unsplash.com/photo-1511795409834-ef04bbd61622?w=800&q=80',
        displayOrder: 1,
        services: [
          Service(
            id: 'photo_candid',
            subCategoryId: 'event_photography',
            name: 'Candid Event Coverage',
            description:
                'Two photographers covering pre-event rituals to after party.',
            imageUrl:
                'https://images.unsplash.com/photo-1542291026-7eec264c27ff?auto=format&fit=crop&w=900&q=80',
            basePrice: 24999,
            durationMinutes: 480,
            rating: 4.9,
            reviewCount: 190,
            includes: [
              'Unlimited edited photos',
              'Same-day teaser reel',
              'Online gallery',
            ],
          ),
          Service(
            id: 'photo_lux_booth',
            subCategoryId: 'event_photography',
            name: 'Luxury Photo Booth',
            description:
                'Interactive booth with instant prints and live social sharing.',
            imageUrl:
                'https://images.unsplash.com/photo-1545239351-1141bd82e8a6?w=800&q=80',
            basePrice: 11999,
            durationMinutes: 240,
            rating: 4.7,
            reviewCount: 140,
            includes: [
              'Premium backdrops',
              'Custom props',
              'Attendant & unlimited prints',
            ],
            badges: ['Highly requested'],
          ),
        ],
      ),
      SubCategory(
        id: 'private_catering',
        parentCategoryId: 'events_experiences',
        name: 'Private Catering',
        description: 'Boutique menus crafted by award-winning chefs.',
        imageUrl:
            'https://images.unsplash.com/photo-1504674900247-0877df9cc836?w=800&q=80',
        displayOrder: 2,
        services: [
          Service(
            id: 'catering_gourmet',
            subCategoryId: 'private_catering',
            name: 'Gourmet Sit-down Dinner',
            description:
                'Five-course plated dinner with live chef interaction.',
            imageUrl:
                'https://images.unsplash.com/photo-1540189549336-e6e99c3679fe?w=800&q=80',
            basePrice: 3499,
            durationMinutes: 180,
            rating: 4.9,
            reviewCount: 260,
            includes: [
              'Menu curation',
              'On-site chef team',
              'Premium table styling',
            ],
            variants: [
              ServiceVariant(
                id: '10_guests',
                name: 'Up to 10 guests',
                price: 3499,
                isDefault: true,
              ),
              ServiceVariant(
                id: '20_guests',
                name: '11-20 guests',
                price: 6299,
              ),
              ServiceVariant(
                id: '30_guests',
                name: '21-30 guests',
                price: 8999,
              ),
            ],
          ),
          Service(
            id: 'catering_global_tapas',
            subCategoryId: 'private_catering',
            name: 'Global Tapas Grazing Table',
            description:
                'Interactive grazing table with international hors d’oeuvres.',
            imageUrl:
                'https://images.unsplash.com/photo-1542744095-fcf48d80b0fd?auto=format&fit=crop&w=900&q=80',
            basePrice: 2499,
            durationMinutes: 150,
            rating: 4.8,
            reviewCount: 200,
            includes: [
              'Handcrafted platters',
              'Live station chef',
              'Eco-friendly serveware',
            ],
          ),
        ],
      ),
      SubCategory(
        id: 'decor_styling',
        parentCategoryId: 'events_experiences',
        name: 'Décor & Styling',
        description: 'Immersive decor themes with premium props and lighting.',
        imageUrl:
            'https://images.unsplash.com/photo-1500530855697-b586d89ba3ee?auto=format&fit=crop&w=900&q=80',
        displayOrder: 3,
        services: [
          Service(
            id: 'decor_mico_wedding',
            subCategoryId: 'decor_styling',
            name: 'Micro Wedding Styling',
            description:
                'Boutique wedding look with floral installations and custom signage.',
            imageUrl:
                'https://images.unsplash.com/photo-1521737604893-d14cc237f11d?auto=format&fit=crop&w=900&q=80',
            basePrice: 44999,
            durationMinutes: 720,
            rating: 4.8,
            reviewCount: 150,
            includes: [
              'Design moodboard',
              'Premium florals',
              'Event-day coordination',
            ],
          ),
          Service(
            id: 'decor_corporate',
            subCategoryId: 'decor_styling',
            name: 'Corporate Experience Zone',
            description:
                'Brand-forward set design with experiential zones and AV production.',
            imageUrl:
                'https://images.unsplash.com/photo-1531058020387-3be344556be6?w=800&q=80',
            basePrice: 59999,
            durationMinutes: 840,
            rating: 4.7,
            reviewCount: 95,
            includes: [
              '3D previews',
              'AV partner coordination',
              'On-ground styling crew',
            ],
          ),
        ],
      ),
    ],
  ),
];
