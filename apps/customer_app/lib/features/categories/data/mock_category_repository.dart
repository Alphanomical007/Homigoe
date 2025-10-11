import '../domain/models/main_category.dart';
import '../domain/models/sub_category.dart';
import '../domain/models/service.dart';
import '../domain/models/service_variant.dart';

/// Mock repository with complete demo data for all services
/// This provides a comprehensive set of services across all categories
class MockCategoryRepository {
  // ======================
  // MAIN CATEGORIES
  // ======================
  
  List<MainCategory> getAllMainCategories() {
    return MainCategoryData.demoMainCategories;
  }

  MainCategory? getMainCategoryById(String id) {
    try {
      return MainCategoryData.demoMainCategories.firstWhere((cat) => cat.id == id);
    } catch (e) {
      return null;
    }
  }

  // ======================
  // SUB-CATEGORIES
  // ======================
  
  List<SubCategory> getAllSubCategories() {
    return SubCategoryData.demoSubCategories;
  }

  List<SubCategory> getSubCategoriesForMainCategory(String mainCategoryId) {
    return SubCategoryData.getForMainCategory(mainCategoryId);
  }

  SubCategory? getSubCategoryById(String id) {
    try {
      return SubCategoryData.demoSubCategories.firstWhere((subCat) => subCat.id == id);
    } catch (e) {
      return null;
    }
  }

  // ======================
  // SERVICES
  // ======================
  
  List<Service> getAllServices() {
    return _allDemoServices;
  }

  List<Service> getServicesForSubCategory(String subCategoryId) {
    return _allDemoServices
        .where((service) => service.subCategoryId == subCategoryId)
        .toList()
      ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
  }

  Service? getServiceById(String id) {
    try {
      return _allDemoServices.firstWhere((service) => service.id == id);
    } catch (e) {
      return null;
    }
  }

  List<Service> getPopularServices() {
    return _allDemoServices.where((service) => service.isPopular).toList();
  }

  // ======================
  // DEMO SERVICES DATA
  // ======================

  static final List<Service> _allDemoServices = [
    // ==================
    // CLEANING SERVICES
    // ==================
    Service(
      id: 'cleaning_deep_house',
      subCategoryId: 'cleaning',
      name: 'Full House Deep Cleaning',
      description: 'Complete deep cleaning of your entire house including kitchen, bathrooms, bedrooms, and living areas',
      basePrice: 150.0,
      durationMinutes: 240,
      rating: 4.8,
      reviewCount: 2450,
      imageUrl: 'https://images.unsplash.com/photo-1581578731548-c64695cc6952?w=400',
      isPopular: true,
      sortOrder: 1,
      variants: const [
        ServiceVariant(id: '1bhk', name: '1 BHK', price: 150.0, sortOrder: 1),
        ServiceVariant(id: '2bhk', name: '2 BHK', price: 220.0, sortOrder: 2),
        ServiceVariant(id: '3bhk', name: '3 BHK', price: 290.0, sortOrder: 3),
        ServiceVariant(id: '4bhk', name: '4 BHK', price: 350.0, sortOrder: 4),
      ],
    ),
    Service(
      id: 'cleaning_bathroom',
      subCategoryId: 'cleaning',
      name: 'Bathroom Deep Cleaning',
      description: 'Thorough cleaning of bathroom tiles, fixtures, mirrors, and drainage',
      basePrice: 45.0,
      durationMinutes: 90,
      rating: 4.7,
      reviewCount: 1820,
      imageUrl: 'https://images.unsplash.com/photo-1584622650111-993a426fbf0a?w=400',
      sortOrder: 2,
      variants: const [
        ServiceVariant(id: 'single', name: 'Single Bathroom', price: 45.0, sortOrder: 1),
        ServiceVariant(id: 'double', name: 'Two Bathrooms', price: 80.0, sortOrder: 2),
        ServiceVariant(id: 'triple', name: 'Three Bathrooms', price: 110.0, sortOrder: 3),
      ],
    ),
    Service(
      id: 'cleaning_kitchen',
      subCategoryId: 'cleaning',
      name: 'Kitchen Deep Cleaning',
      description: 'Complete kitchen cleaning including cabinets, chimney, stove, and countertops',
      basePrice: 60.0,
      durationMinutes: 120,
      rating: 4.6,
      reviewCount: 1650,
      imageUrl: 'https://images.unsplash.com/photo-1556911220-bff31c812dba?w=400',
      sortOrder: 3,
      variants: const [
        ServiceVariant(id: 'standard', name: 'Standard Kitchen', price: 60.0, sortOrder: 1),
        ServiceVariant(id: 'modular', name: 'Modular Kitchen', price: 85.0, sortOrder: 2),
      ],
    ),
    Service(
      id: 'cleaning_sofa',
      subCategoryId: 'cleaning',
      name: 'Sofa Cleaning',
      description: 'Professional sofa and upholstery cleaning with stain removal',
      basePrice: 50.0,
      durationMinutes: 60,
      rating: 4.5,
      reviewCount: 980,
      imageUrl: 'https://images.unsplash.com/photo-1555041469-a586c61ea9bc?w=400',
      sortOrder: 4,
      variants: const [
        ServiceVariant(id: '2seater', name: '2 Seater', price: 50.0, sortOrder: 1),
        ServiceVariant(id: '3seater', name: '3 Seater', price: 70.0, sortOrder: 2),
        ServiceVariant(id: '5seater', name: '5 Seater', price: 95.0, sortOrder: 3),
      ],
    ),

    // ==================
    // AC SERVICES
    // ==================
    Service(
      id: 'ac_service',
      subCategoryId: 'ac_services',
      name: 'AC Service & Repair',
      description: 'Complete AC servicing including gas check, filter cleaning, and general maintenance',
      basePrice: 40.0,
      durationMinutes: 60,
      rating: 4.7,
      reviewCount: 3200,
      imageUrl: 'https://images.unsplash.com/photo-1607400201889-565b1ee75f8e?w=400',
      isPopular: true,
      sortOrder: 1,
      variants: const [
        ServiceVariant(id: 'window', name: 'Window AC', price: 40.0, sortOrder: 1),
        ServiceVariant(id: 'split', name: 'Split AC', price: 55.0, sortOrder: 2),
      ],
    ),
    Service(
      id: 'ac_installation',
      subCategoryId: 'ac_services',
      name: 'AC Installation',
      description: 'Professional AC installation with warranty',
      basePrice: 80.0,
      durationMinutes: 120,
      rating: 4.6,
      reviewCount: 1540,
      imageUrl: 'https://images.unsplash.com/photo-1631545804768-1cf784e29a8a?w=400',
      sortOrder: 2,
      variants: const [
        ServiceVariant(id: 'window', name: 'Window AC', price: 80.0, sortOrder: 1),
        ServiceVariant(id: 'split', name: 'Split AC', price: 120.0, sortOrder: 2),
      ],
    ),
    Service(
      id: 'ac_gas_refill',
      subCategoryId: 'ac_services',
      name: 'AC Gas Refill',
      description: 'AC gas charging and leak detection',
      basePrice: 60.0,
      durationMinutes: 45,
      rating: 4.5,
      reviewCount: 890,
      imageUrl: 'https://images.unsplash.com/photo-1585909695284-32d2985ac9c0?w=400',
      sortOrder: 3,
      variants: const [
        ServiceVariant(id: 'r22', name: 'R22 Gas', price: 60.0, sortOrder: 1),
        ServiceVariant(id: 'r32', name: 'R32 Gas', price: 75.0, sortOrder: 2),
        ServiceVariant(id: 'r410a', name: 'R410A Gas', price: 85.0, sortOrder: 3),
      ],
    ),

    // ==================
    // PLUMBING SERVICES
    // ==================
    Service(
      id: 'plumbing_tap_repair',
      subCategoryId: 'plumbing',
      name: 'Tap & Faucet Repair',
      description: 'Fix leaking taps, replace washers, and install new faucets',
      basePrice: 25.0,
      durationMinutes: 30,
      rating: 4.6,
      reviewCount: 2100,
      imageUrl: 'https://images.unsplash.com/photo-1607472586893-edb57bdc0e39?w=400',
      sortOrder: 1,
      variants: const [
        ServiceVariant(id: 'repair', name: 'Tap Repair', price: 25.0, sortOrder: 1),
        ServiceVariant(id: 'installation', name: 'New Installation', price: 35.0, sortOrder: 2),
      ],
    ),
    Service(
      id: 'plumbing_toilet',
      subCategoryId: 'plumbing',
      name: 'Toilet & Commode Repair',
      description: 'Fix toilet flush, seat, and drainage issues',
      basePrice: 40.0,
      durationMinutes: 60,
      rating: 4.5,
      reviewCount: 1450,
      imageUrl: 'https://images.unsplash.com/photo-1620626011761-996317b8d101?w=400',
      sortOrder: 2,
      variants: const [
        ServiceVariant(id: 'flush', name: 'Flush Repair', price: 40.0, sortOrder: 1),
        ServiceVariant(id: 'seat', name: 'Seat Replacement', price: 50.0, sortOrder: 2),
        ServiceVariant(id: 'full', name: 'Full Repair', price: 75.0, sortOrder: 3),
      ],
    ),
    Service(
      id: 'plumbing_pipe',
      subCategoryId: 'plumbing',
      name: 'Pipe Repair & Replacement',
      description: 'Fix leaking pipes, replace damaged sections',
      basePrice: 50.0,
      durationMinutes: 90,
      rating: 4.4,
      reviewCount: 780,
      imageUrl: 'https://images.unsplash.com/photo-1607400493520-3de8b5b2616f?w=400',
      sortOrder: 3,
      variants: const [
        ServiceVariant(id: 'minor', name: 'Minor Repair', price: 50.0, sortOrder: 1),
        ServiceVariant(id: 'major', name: 'Major Repair', price: 100.0, sortOrder: 2),
        ServiceVariant(id: 'replacement', name: 'Pipe Replacement', price: 150.0, sortOrder: 3),
      ],
    ),

    // ==================
    // ELECTRICAL SERVICES
    // ==================
    Service(
      id: 'electrical_switchboard',
      subCategoryId: 'electrical',
      name: 'Switch & Switchboard Repair',
      description: 'Fix faulty switches, replace switchboards',
      basePrice: 30.0,
      durationMinutes: 45,
      rating: 4.6,
      reviewCount: 1890,
      imageUrl: 'https://images.unsplash.com/photo-1621905251918-48416bd8575a?w=400',
      sortOrder: 1,
      variants: const [
        ServiceVariant(id: 'single', name: 'Single Switch', price: 30.0, sortOrder: 1),
        ServiceVariant(id: 'board', name: 'Full Board', price: 80.0, sortOrder: 2),
      ],
    ),
    Service(
      id: 'electrical_wiring',
      subCategoryId: 'electrical',
      name: 'Wiring & Rewiring',
      description: 'Electrical wiring for new installations or repairs',
      basePrice: 100.0,
      durationMinutes: 180,
      rating: 4.5,
      reviewCount: 920,
      imageUrl: 'https://images.unsplash.com/photo-1613665813446-82a78c468a1d?w=400',
      sortOrder: 2,
      variants: const [
        ServiceVariant(id: 'partial', name: 'Partial Wiring', price: 100.0, sortOrder: 1),
        ServiceVariant(id: 'room', name: 'Full Room', price: 200.0, sortOrder: 2),
        ServiceVariant(id: 'house', name: 'Full House', price: 500.0, sortOrder: 3),
      ],
    ),
    Service(
      id: 'electrical_fan',
      subCategoryId: 'electrical',
      name: 'Fan Installation & Repair',
      description: 'Install new fans or repair existing ones',
      basePrice: 35.0,
      durationMinutes: 40,
      rating: 4.7,
      reviewCount: 1560,
      imageUrl: 'https://images.unsplash.com/photo-1626806819282-2c1dc01a5e0c?w=400',
      sortOrder: 3,
      variants: const [
        ServiceVariant(id: 'repair', name: 'Fan Repair', price: 35.0, sortOrder: 1),
        ServiceVariant(id: 'installation', name: 'New Installation', price: 50.0, sortOrder: 2),
      ],
    ),

    // ==================
    // PAINTING SERVICES
    // ==================
    Service(
      id: 'painting_interior',
      subCategoryId: 'painting',
      name: 'Interior Painting',
      description: 'Professional interior wall painting with premium finish',
      basePrice: 300.0,
      durationMinutes: 480,
      rating: 4.7,
      reviewCount: 1230,
      imageUrl: 'https://images.unsplash.com/photo-1589939705384-5185137a7f0f?w=400',
      isPopular: true,
      sortOrder: 1,
      variants: const [
        ServiceVariant(id: '1bhk', name: '1 BHK', price: 300.0, sortOrder: 1),
        ServiceVariant(id: '2bhk', name: '2 BHK', price: 500.0, sortOrder: 2),
        ServiceVariant(id: '3bhk', name: '3 BHK', price: 700.0, sortOrder: 3),
      ],
    ),
    Service(
      id: 'painting_exterior',
      subCategoryId: 'painting',
      name: 'Exterior Painting',
      description: 'Weather-resistant exterior painting',
      basePrice: 400.0,
      durationMinutes: 600,
      rating: 4.6,
      reviewCount: 680,
      imageUrl: 'https://images.unsplash.com/photo-1562259949-e8e7689d7828?w=400',
      sortOrder: 2,
      variants: const [
        ServiceVariant(id: 'small', name: 'Small House', price: 400.0, sortOrder: 1),
        ServiceVariant(id: 'medium', name: 'Medium House', price: 650.0, sortOrder: 2),
        ServiceVariant(id: 'large', name: 'Large House', price: 900.0, sortOrder: 3),
      ],
    ),

    // ==================
    // CARPENTRY SERVICES
    // ==================
    Service(
      id: 'carpentry_furniture',
      subCategoryId: 'carpentry',
      name: 'Furniture Repair',
      description: 'Repair and restore damaged furniture',
      basePrice: 50.0,
      durationMinutes: 90,
      rating: 4.5,
      reviewCount: 890,
      imageUrl: 'https://images.unsplash.com/photo-1617458227469-fa19d7d86e86?w=400',
      sortOrder: 1,
      variants: const [
        ServiceVariant(id: 'minor', name: 'Minor Repair', price: 50.0, sortOrder: 1),
        ServiceVariant(id: 'major', name: 'Major Repair', price: 100.0, sortOrder: 2),
      ],
    ),
    Service(
      id: 'carpentry_door',
      subCategoryId: 'carpentry',
      name: 'Door Installation & Repair',
      description: 'Install new doors or fix existing ones',
      basePrice: 80.0,
      durationMinutes: 120,
      rating: 4.6,
      reviewCount: 740,
      imageUrl: 'https://images.unsplash.com/photo-1519074069444-1ba4fff66d16?w=400',
      sortOrder: 2,
      variants: const [
        ServiceVariant(id: 'repair', name: 'Door Repair', price: 80.0, sortOrder: 1),
        ServiceVariant(id: 'installation', name: 'New Door', price: 150.0, sortOrder: 2),
      ],
    ),

    // ==================
    // WOMEN'S SALON
    // ==================
    Service(
      id: 'womens_haircut',
      subCategoryId: 'womens_salon',
      name: 'Hair Cut & Styling',
      description: 'Professional haircut and styling by expert stylists',
      basePrice: 40.0,
      durationMinutes: 60,
      rating: 4.8,
      reviewCount: 3450,
      imageUrl: 'https://images.unsplash.com/photo-1560066984-138dadb4c035?w=400',
      isPopular: true,
      sortOrder: 1,
      variants: const [
        ServiceVariant(id: 'basic', name: 'Basic Haircut', price: 40.0, sortOrder: 1),
        ServiceVariant(id: 'styling', name: 'Cut + Styling', price: 60.0, sortOrder: 2),
        ServiceVariant(id: 'premium', name: 'Premium Styling', price: 90.0, sortOrder: 3),
      ],
    ),
    Service(
      id: 'womens_facial',
      subCategoryId: 'womens_salon',
      name: 'Facial & Cleanup',
      description: 'Rejuvenating facial treatments for glowing skin',
      basePrice: 50.0,
      durationMinutes: 75,
      rating: 4.7,
      reviewCount: 2780,
      imageUrl: 'https://images.unsplash.com/photo-1519415387722-a1c3bbef716c?w=400',
      sortOrder: 2,
      variants: const [
        ServiceVariant(id: 'basic', name: 'Basic Facial', price: 50.0, sortOrder: 1),
        ServiceVariant(id: 'gold', name: 'Gold Facial', price: 80.0, sortOrder: 2),
        ServiceVariant(id: 'diamond', name: 'Diamond Facial', price: 120.0, sortOrder: 3),
      ],
    ),
    Service(
      id: 'womens_manicure',
      subCategoryId: 'womens_salon',
      name: 'Manicure & Pedicure',
      description: 'Complete nail care and grooming',
      basePrice: 45.0,
      durationMinutes: 90,
      rating: 4.6,
      reviewCount: 1920,
      imageUrl: 'https://images.unsplash.com/photo-1604902396830-aca29e19b067?w=400',
      sortOrder: 3,
      variants: const [
        ServiceVariant(id: 'manicure', name: 'Manicure Only', price: 25.0, sortOrder: 1),
        ServiceVariant(id: 'pedicure', name: 'Pedicure Only', price: 30.0, sortOrder: 2),
        ServiceVariant(id: 'both', name: 'Mani + Pedi', price: 45.0, sortOrder: 3),
      ],
    ),

    // ==================
    // MEN'S SALON
    // ==================
    Service(
      id: 'mens_haircut',
      subCategoryId: 'mens_salon',
      name: 'Hair Cut & Styling',
      description: 'Professional haircut and grooming',
      basePrice: 25.0,
      durationMinutes: 45,
      rating: 4.7,
      reviewCount: 4560,
      imageUrl: 'https://images.unsplash.com/photo-1621605815971-fbc98d665033?w=400',
      isPopular: true,
      sortOrder: 1,
      variants: const [
        ServiceVariant(id: 'basic', name: 'Basic Haircut', price: 25.0, sortOrder: 1),
        ServiceVariant(id: 'styling', name: 'Cut + Styling', price: 40.0, sortOrder: 2),
      ],
    ),
    Service(
      id: 'mens_shaving',
      subCategoryId: 'mens_salon',
      name: 'Shaving & Beard Trim',
      description: 'Clean shave or beard styling',
      basePrice: 20.0,
      durationMinutes: 30,
      rating: 4.6,
      reviewCount: 3210,
      imageUrl: 'https://images.unsplash.com/photo-1503951914875-452162b0f3f1?w=400',
      sortOrder: 2,
      variants: const [
        ServiceVariant(id: 'shave', name: 'Clean Shave', price: 20.0, sortOrder: 1),
        ServiceVariant(id: 'beard', name: 'Beard Trim', price: 15.0, sortOrder: 2),
        ServiceVariant(id: 'both', name: 'Shave + Beard', price: 30.0, sortOrder: 3),
      ],
    ),
    Service(
      id: 'mens_facial',
      subCategoryId: 'mens_salon',
      name: 'Men\'s Facial',
      description: 'Deep cleansing facial for men',
      basePrice: 40.0,
      durationMinutes: 60,
      rating: 4.5,
      reviewCount: 1450,
      imageUrl: 'https://images.unsplash.com/photo-1516975080664-ed2fc6a32937?w=400',
      sortOrder: 3,
      variants: const [
        ServiceVariant(id: 'basic', name: 'Basic Facial', price: 40.0, sortOrder: 1),
        ServiceVariant(id: 'premium', name: 'Premium Facial', price: 65.0, sortOrder: 2),
      ],
    ),

    // ==================
    // SPA & MASSAGE
    // ==================
    Service(
      id: 'spa_massage',
      subCategoryId: 'spa',
      name: 'Full Body Massage',
      description: 'Relaxing full body massage therapy',
      basePrice: 80.0,
      durationMinutes: 90,
      rating: 4.8,
      reviewCount: 2890,
      imageUrl: 'https://images.unsplash.com/photo-1544161515-4ab6ce6db874?w=400',
      isPopular: true,
      sortOrder: 1,
      variants: const [
        ServiceVariant(id: 'swedish', name: 'Swedish Massage', price: 80.0, sortOrder: 1),
        ServiceVariant(id: 'deep', name: 'Deep Tissue', price: 100.0, sortOrder: 2),
        ServiceVariant(id: 'aromatherapy', name: 'Aromatherapy', price: 120.0, sortOrder: 3),
      ],
    ),
    Service(
      id: 'spa_back',
      subCategoryId: 'spa',
      name: 'Back & Shoulder Massage',
      description: 'Targeted massage for back and shoulder relief',
      basePrice: 50.0,
      durationMinutes: 60,
      rating: 4.7,
      reviewCount: 1670,
      imageUrl: 'https://images.unsplash.com/photo-1519823551278-64ac92734fb1?w=400',
      sortOrder: 2,
      variants: const [
        ServiceVariant(id: 'standard', name: 'Standard', price: 50.0, sortOrder: 1),
        ServiceVariant(id: 'deep', name: 'Deep Tissue', price: 70.0, sortOrder: 2),
      ],
    ),

    // ==================
    // CAR WASH - EXTERIOR
    // ==================
    Service(
      id: 'car_basic_wash',
      subCategoryId: 'exterior_wash',
      name: 'Basic Exterior Wash',
      description: 'Complete exterior wash with foam and water pressure cleaning',
      basePrice: 25.0,
      durationMinutes: 30,
      rating: 4.6,
      reviewCount: 3450,
      imageUrl: 'https://images.unsplash.com/photo-1601362840469-51e4d8d58785?w=400',
      isPopular: true,
      sortOrder: 1,
      variants: const [
        ServiceVariant(id: 'hatchback', name: 'Hatchback', price: 25.0, sortOrder: 1),
        ServiceVariant(id: 'sedan', name: 'Sedan', price: 30.0, sortOrder: 2),
        ServiceVariant(id: 'suv', name: 'SUV', price: 40.0, sortOrder: 3),
      ],
    ),
    Service(
      id: 'car_premium_wash',
      subCategoryId: 'exterior_wash',
      name: 'Premium Exterior Wash',
      description: 'Premium wash with wax coating and tire shine',
      basePrice: 45.0,
      durationMinutes: 45,
      rating: 4.7,
      reviewCount: 2340,
      imageUrl: 'https://images.unsplash.com/photo-1619642751034-765dfdf7c58e?w=400',
      sortOrder: 2,
      variants: const [
        ServiceVariant(id: 'hatchback', name: 'Hatchback', price: 45.0, sortOrder: 1),
        ServiceVariant(id: 'sedan', name: 'Sedan', price: 55.0, sortOrder: 2),
        ServiceVariant(id: 'suv', name: 'SUV', price: 70.0, sortOrder: 3),
      ],
    ),
    Service(
      id: 'car_polish',
      subCategoryId: 'exterior_wash',
      name: 'Car Polish & Wax',
      description: 'Professional polishing and wax coating for shine protection',
      basePrice: 80.0,
      durationMinutes: 90,
      rating: 4.8,
      reviewCount: 1230,
      imageUrl: 'https://images.unsplash.com/photo-1607860108855-64acf2078ed9?w=400',
      sortOrder: 3,
      variants: const [
        ServiceVariant(id: 'hatchback', name: 'Hatchback', price: 80.0, sortOrder: 1),
        ServiceVariant(id: 'sedan', name: 'Sedan', price: 100.0, sortOrder: 2),
        ServiceVariant(id: 'suv', name: 'SUV', price: 130.0, sortOrder: 3),
      ],
    ),

    // ==================
    // CAR WASH - INTERIOR
    // ==================
    Service(
      id: 'car_interior_basic',
      subCategoryId: 'interior_detailing',
      name: 'Basic Interior Cleaning',
      description: 'Vacuuming, dashboard cleaning, and basic interior wipe',
      basePrice: 30.0,
      durationMinutes: 40,
      rating: 4.5,
      reviewCount: 2890,
      imageUrl: 'https://images.unsplash.com/photo-1607860108855-64acf2078ed9?w=400',
      sortOrder: 1,
      variants: const [
        ServiceVariant(id: 'hatchback', name: 'Hatchback', price: 30.0, sortOrder: 1),
        ServiceVariant(id: 'sedan', name: 'Sedan', price: 35.0, sortOrder: 2),
        ServiceVariant(id: 'suv', name: 'SUV', price: 45.0, sortOrder: 3),
      ],
    ),
    Service(
      id: 'car_interior_deep',
      subCategoryId: 'interior_detailing',
      name: 'Deep Interior Detailing',
      description: 'Complete interior deep cleaning with seat shampooing',
      basePrice: 80.0,
      durationMinutes: 120,
      rating: 4.7,
      reviewCount: 1560,
      imageUrl: 'https://images.unsplash.com/photo-1607860108847-e8f0e94bb8ee?w=400',
      isPopular: true,
      sortOrder: 2,
      variants: const [
        ServiceVariant(id: 'hatchback', name: 'Hatchback', price: 80.0, sortOrder: 1),
        ServiceVariant(id: 'sedan', name: 'Sedan', price: 100.0, sortOrder: 2),
        ServiceVariant(id: 'suv', name: 'SUV', price: 130.0, sortOrder: 3),
      ],
    ),
    Service(
      id: 'car_ac_treatment',
      subCategoryId: 'interior_detailing',
      name: 'AC Vent Cleaning & Sanitization',
      description: 'AC vent deep cleaning and odor removal',
      basePrice: 50.0,
      durationMinutes: 45,
      rating: 4.6,
      reviewCount: 890,
      imageUrl: 'https://images.unsplash.com/photo-1619642751034-765dfdf7c58e?w=400',
      sortOrder: 3,
      variants: const [
        ServiceVariant(id: 'basic', name: 'Basic Cleaning', price: 50.0, sortOrder: 1),
        ServiceVariant(id: 'sanitization', name: 'With Sanitization', price: 70.0, sortOrder: 2),
      ],
    ),

    // ==================
    // CAR WASH - FULL SERVICE
    // ==================
    Service(
      id: 'car_full_service',
      subCategoryId: 'full_service',
      name: 'Complete Car Wash & Detailing',
      description: 'Full exterior and interior cleaning with wax and polish',
      basePrice: 120.0,
      durationMinutes: 180,
      rating: 4.9,
      reviewCount: 4560,
      imageUrl: 'https://images.unsplash.com/photo-1520340356584-f9917d1eea6f?w=400',
      isPopular: true,
      sortOrder: 1,
      variants: const [
        ServiceVariant(id: 'hatchback', name: 'Hatchback', price: 120.0, sortOrder: 1),
        ServiceVariant(id: 'sedan', name: 'Sedan', price: 150.0, sortOrder: 2),
        ServiceVariant(id: 'suv', name: 'SUV', price: 200.0, sortOrder: 3),
      ],
    ),
    Service(
      id: 'car_ceramic_coating',
      subCategoryId: 'full_service',
      name: 'Ceramic Coating',
      description: 'Premium ceramic coating for long-lasting protection and shine',
      basePrice: 250.0,
      durationMinutes: 240,
      rating: 4.8,
      reviewCount: 780,
      imageUrl: 'https://images.unsplash.com/photo-1601362840469-51e4d8d58785?w=400',
      sortOrder: 2,
      variants: const [
        ServiceVariant(id: 'hatchback', name: 'Hatchback', price: 250.0, sortOrder: 1),
        ServiceVariant(id: 'sedan', name: 'Sedan', price: 300.0, sortOrder: 2),
        ServiceVariant(id: 'suv', name: 'SUV', price: 400.0, sortOrder: 3),
      ],
    ),

    // ==================
    // DELIVERY SERVICES
    // ==================
    Service(
      id: 'delivery_package',
      subCategoryId: 'package_delivery',
      name: 'Same-Day Package Delivery',
      description: 'Fast and secure package delivery within city',
      basePrice: 15.0,
      durationMinutes: 60,
      rating: 4.5,
      reviewCount: 5670,
      imageUrl: 'https://images.unsplash.com/photo-1566576721346-d4a3b4eaeb55?w=400',
      sortOrder: 1,
      variants: const [
        ServiceVariant(id: 'small', name: 'Small Package', price: 15.0, sortOrder: 1),
        ServiceVariant(id: 'medium', name: 'Medium Package', price: 25.0, sortOrder: 2),
        ServiceVariant(id: 'large', name: 'Large Package', price: 40.0, sortOrder: 3),
      ],
    ),
    Service(
      id: 'delivery_shifting',
      subCategoryId: 'home_shifting',
      name: 'Home Shifting Services',
      description: 'Professional packing and moving services',
      basePrice: 200.0,
      durationMinutes: 480,
      rating: 4.6,
      reviewCount: 1230,
      imageUrl: 'https://images.unsplash.com/photo-1600518464441-9154a4dea21b?w=400',
      sortOrder: 1,
      variants: const [
        ServiceVariant(id: '1bhk', name: '1 BHK', price: 200.0, sortOrder: 1),
        ServiceVariant(id: '2bhk', name: '2 BHK', price: 350.0, sortOrder: 2),
        ServiceVariant(id: '3bhk', name: '3 BHK', price: 500.0, sortOrder: 3),
      ],
    ),

    // ==================
    // INSTALLATION SERVICES
    // ==================
    Service(
      id: 'install_washing_machine',
      subCategoryId: 'appliance_installation',
      name: 'Washing Machine Installation',
      description: 'Professional installation with water connection',
      basePrice: 40.0,
      durationMinutes: 60,
      rating: 4.7,
      reviewCount: 2340,
      imageUrl: 'https://images.unsplash.com/photo-1581092160562-40aa08e78837?w=400',
      sortOrder: 1,
      variants: const [
        ServiceVariant(id: 'top_load', name: 'Top Load', price: 40.0, sortOrder: 1),
        ServiceVariant(id: 'front_load', name: 'Front Load', price: 50.0, sortOrder: 2),
      ],
    ),
    Service(
      id: 'install_tv',
      subCategoryId: 'tv_mounting',
      name: 'TV Wall Mounting',
      description: 'Secure TV mounting on wall with cable management',
      basePrice: 50.0,
      durationMinutes: 90,
      rating: 4.6,
      reviewCount: 1890,
      imageUrl: 'https://images.unsplash.com/photo-1593784991095-a205069470b6?w=400',
      sortOrder: 1,
      variants: const [
        ServiceVariant(id: 'upto_43', name: 'Up to 43 inch', price: 50.0, sortOrder: 1),
        ServiceVariant(id: '43_55', name: '43-55 inch', price: 70.0, sortOrder: 2),
        ServiceVariant(id: 'above_55', name: 'Above 55 inch', price: 100.0, sortOrder: 3),
      ],
    ),
  ];
}
