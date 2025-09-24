import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/models/service_model.dart';

/// Repository for managing service data
class ServicesRepository {
  final FirebaseFirestore _firestore;

  ServicesRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  /// Get all active services
  Stream<List<ServiceModel>> getActiveServices() {
    return _firestore
        .collection('services')
        .where('isActive', isEqualTo: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => ServiceModel.fromFirestore(doc, null))
            .toList());
  }

  /// Get services by category
  Stream<List<ServiceModel>> getServicesByCategory(String category) {
    return _firestore
        .collection('services')
        .where('category', isEqualTo: category)
        .where('isActive', isEqualTo: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => ServiceModel.fromFirestore(doc, null))
            .toList());
  }

  /// Get service by ID
  Future<ServiceModel?> getServiceById(String serviceId) async {
    final doc = await _firestore.collection('services').doc(serviceId).get();
    if (doc.exists) {
      return ServiceModel.fromFirestore(doc, null);
    }
    return null;
  }

  /// Initialize services with expanded list
  /// This method will populate Firestore with our expanded service data
  Future<void> initializeServices() async {
    final batch = _firestore.batch();
    final servicesCollection = _firestore.collection('services');
    
    // Check if services already exist
    final existingServices = await servicesCollection.limit(1).get();
    if (existingServices.docs.isNotEmpty) {
      debugPrint('Services already initialized');
      return;
    }

    final services = _getExpandedServiceData();
    
    for (final serviceData in services) {
      final docRef = servicesCollection.doc();
      batch.set(docRef, serviceData);
    }

    await batch.commit();
    debugPrint('✅ Initialized ${services.length} services');
  }

  /// Generate expanded service data
  List<Map<String, dynamic>> _getExpandedServiceData() {
    final random = Random();
    final now = DateTime.now();

    final services = [
      {
        'serviceName': 'AC Service & Repair',
        'description': 'Professional AC installation, maintenance, and repair services for all types of air conditioning units',
        'basePrice': 250000, // ₹2,500
        'priceModel': 'fixed',
        'priceDetails': 'Starting from ₹2500',
        'icon': 'ac_unit',
        'category': 'Appliance Repair',
        'estimatedDurationMinutes': 120,
        'requiredSkills': ['AC Repair', 'Electrical Work', 'Refrigeration']
      },
      {
        'serviceName': 'Express Home Cleaning',
        'description': 'Quick and thorough cleaning services for your home including deep cleaning and surface cleaning',
        'basePrice': 150000, // ₹1,500
        'priceModel': 'fixed',
        'priceDetails': 'Starting from ₹1500',
        'icon': 'cleaning_services',
        'category': 'Cleaning',
        'estimatedDurationMinutes': 180,
        'requiredSkills': ['Deep Cleaning', 'Surface Cleaning', 'Sanitization']
      },
      {
        'serviceName': 'Electrician for Minor Repairs',
        'description': 'Professional electrician services for minor electrical repairs, wiring, and installations',
        'basePrice': 80000, // ₹800
        'priceModel': 'hourly',
        'priceDetails': '₹800/hour + materials',
        'icon': 'electrical_services',
        'category': 'Electrical',
        'estimatedDurationMinutes': 90,
        'requiredSkills': ['Electrical Wiring', 'Circuit Repair', 'Safety Protocols']
      },
      {
        'serviceName': 'Plumber for Leaks & Blocks',
        'description': 'Expert plumbing services for leak repairs, pipe unblocking, and water system maintenance',
        'basePrice': 100000, // ₹1,000
        'priceModel': 'fixed',
        'priceDetails': 'Starting from ₹1000',
        'icon': 'plumbing',
        'category': 'Plumbing',
        'estimatedDurationMinutes': 120,
        'requiredSkills': ['Pipe Repair', 'Drain Cleaning', 'Water Systems']
      },
      {
        'serviceName': 'Instant Errand Runner',
        'description': 'Quick errand services including grocery shopping, document collection, and delivery tasks',
        'basePrice': 30000, // ₹300
        'priceModel': 'per_item',
        'priceDetails': '₹300 per task + travel',
        'icon': 'delivery_dining',
        'category': 'Delivery',
        'estimatedDurationMinutes': 60,
        'requiredSkills': ['Time Management', 'Local Knowledge', 'Communication']
      },
      {
        'serviceName': 'House Cleaning',
        'description': 'Complete house cleaning service including all rooms, bathrooms, and kitchen',
        'basePrice': 200000, // ₹2,000
        'priceModel': 'fixed',
        'priceDetails': 'Starting from ₹2000',
        'icon': 'home_filled',
        'category': 'Cleaning',
        'estimatedDurationMinutes': 240,
        'requiredSkills': ['Deep Cleaning', 'Surface Cleaning', 'Organizing']
      },
      {
        'serviceName': 'Plumbing Repair',
        'description': 'Professional plumbing services for pipes, fixtures, and water systems',
        'basePrice': 120000, // ₹1,200
        'priceModel': 'hourly',
        'priceDetails': '₹1200/hour + parts',
        'icon': 'plumbing',
        'category': 'Plumbing',
        'estimatedDurationMinutes': 90,
        'requiredSkills': ['Pipe Installation', 'Fixture Repair', 'Water Systems']
      },
      {
        'serviceName': 'Electrical Work',
        'description': 'Complete electrical services including wiring, installations, and repairs',
        'basePrice': 150000, // ₹1,500
        'priceModel': 'quote_based',
        'priceDetails': 'Quote based on scope',
        'icon': 'electrical_services',
        'category': 'Electrical',
        'estimatedDurationMinutes': 180,
        'requiredSkills': ['Electrical Installation', 'Wiring', 'Safety Protocols']
      },
      {
        'serviceName': 'Painting Services',
        'description': 'Interior and exterior painting services with quality materials and professional finish',
        'basePrice': 50000, // ₹500
        'priceModel': 'per_item',
        'priceDetails': '₹500 per sq ft',
        'icon': 'format_paint',
        'category': 'Maintenance',
        'estimatedDurationMinutes': 360,
        'requiredSkills': ['Interior Painting', 'Exterior Painting', 'Surface Preparation']
      },
      {
        'serviceName': 'Appliance Repair',
        'description': 'Repair services for home appliances including washing machines, refrigerators, and more',
        'basePrice': 180000, // ₹1,800
        'priceModel': 'fixed',
        'priceDetails': 'Starting from ₹1800',
        'icon': 'home_repair_service',
        'category': 'Appliance Repair',
        'estimatedDurationMinutes': 120,
        'requiredSkills': ['Appliance Diagnostics', 'Electrical Repair', 'Mechanical Repair']
      },
      {
        'serviceName': 'Furniture Assembly',
        'description': 'Professional furniture assembly and installation services for all types of furniture',
        'basePrice': 80000, // ₹800
        'priceModel': 'per_item',
        'priceDetails': '₹800 per item',
        'icon': 'chair',
        'category': 'Assembly',
        'estimatedDurationMinutes': 90,
        'requiredSkills': ['Furniture Assembly', 'Tool Usage', 'Installation']
      },
      {
        'serviceName': 'Gardening Services',
        'description': 'Complete gardening and landscaping services including planting, pruning, and maintenance',
        'basePrice': 120000, // ₹1,200
        'priceModel': 'hourly',
        'priceDetails': '₹1200/hour',
        'icon': 'grass',
        'category': 'Outdoor',
        'estimatedDurationMinutes': 180,
        'requiredSkills': ['Landscaping', 'Plant Care', 'Garden Design']
      },
      {
        'serviceName': 'Pest Control',
        'description': 'Professional pest control and termite treatment services for homes and offices',
        'basePrice': 300000, // ₹3,000
        'priceModel': 'fixed',
        'priceDetails': 'Starting from ₹3000',
        'icon': 'pest_control',
        'category': 'Maintenance',
        'estimatedDurationMinutes': 150,
        'requiredSkills': ['Pest Control', 'Chemical Handling', 'Safety Protocols']
      },
      {
        'serviceName': 'Carpentry Work',
        'description': 'Custom carpentry services including repairs, installations, and woodwork',
        'basePrice': 100000, // ₹1,000
        'priceModel': 'hourly',
        'priceDetails': '₹1000/hour + materials',
        'icon': 'carpenter',
        'category': 'Maintenance',
        'estimatedDurationMinutes': 180,
        'requiredSkills': ['Woodworking', 'Tool Usage', 'Measurement']
      },
      {
        'serviceName': 'Deep Cleaning',
        'description': 'Intensive deep cleaning service for homes including hard-to-reach areas',
        'basePrice': 350000, // ₹3,500
        'priceModel': 'fixed',
        'priceDetails': 'Starting from ₹3500',
        'icon': 'cleaning_services',
        'category': 'Cleaning',
        'estimatedDurationMinutes': 300,
        'requiredSkills': ['Deep Cleaning', 'Sanitization', 'Equipment Usage']
      },
      {
        'serviceName': 'Tutoring Services',
        'description': 'Professional tutoring for students in various subjects and academic levels',
        'basePrice': 80000, // ₹800
        'priceModel': 'hourly',
        'priceDetails': '₹800/hour',
        'icon': 'school',
        'category': 'Education',
        'estimatedDurationMinutes': 60,
        'requiredSkills': ['Subject Expertise', 'Teaching', 'Communication']
      },
      {
        'serviceName': 'Laundry Services',
        'description': 'Professional laundry and dry cleaning services with pickup and delivery',
        'basePrice': 5000, // ₹50
        'priceModel': 'per_item',
        'priceDetails': '₹50 per kg',
        'icon': 'local_laundry_service',
        'category': 'Cleaning',
        'estimatedDurationMinutes': 1440, // 24 hours
        'requiredSkills': ['Fabric Care', 'Stain Removal', 'Quality Control']
      },
      {
        'serviceName': 'Moving & Packing',
        'description': 'Complete moving and packing services for home and office relocations',
        'basePrice': 500000, // ₹5,000
        'priceModel': 'quote_based',
        'priceDetails': 'Quote based on distance & volume',
        'icon': 'moving',
        'category': 'Moving',
        'estimatedDurationMinutes': 480,
        'requiredSkills': ['Packing', 'Heavy Lifting', 'Organization']
      },
      {
        'serviceName': 'Beauty Services',
        'description': 'At-home beauty services including haircuts, styling, and grooming',
        'basePrice': 150000, // ₹1,500
        'priceModel': 'per_item',
        'priceDetails': 'Starting from ₹1500',
        'icon': 'content_cut',
        'category': 'Beauty',
        'estimatedDurationMinutes': 90,
        'requiredSkills': ['Hair Styling', 'Beauty Techniques', 'Customer Service']
      },
      {
        'serviceName': 'Computer Repair',
        'description': 'Computer and laptop repair services including hardware and software issues',
        'basePrice': 100000, // ₹1,000
        'priceModel': 'fixed',
        'priceDetails': 'Starting from ₹1000',
        'icon': 'computer',
        'category': 'Technology',
        'estimatedDurationMinutes': 120,
        'requiredSkills': ['Hardware Repair', 'Software Troubleshooting', 'Diagnostics']
      },
    ];

    return services.map((service) {
      final rating = 4.2 + (random.nextDouble() * 0.7); // 4.2 to 4.9
      final totalBookings = 50 + random.nextInt(400); // 50 to 449

      return {
        ...service,
        'isActive': true,
        'averageRating': double.parse(rating.toStringAsFixed(1)),
        'totalBookings': totalBookings,
        'createdAt': Timestamp.fromDate(now),
        'updatedAt': Timestamp.fromDate(now),
      };
    }).toList();
  }
}

/// Provider for services repository
final servicesRepositoryProvider = Provider<ServicesRepository>((ref) {
  return ServicesRepository();
});

/// Provider for active services stream
final activeServicesProvider = StreamProvider<List<ServiceModel>>((ref) {
  final repository = ref.read(servicesRepositoryProvider);
  return repository.getActiveServices();
});

/// Provider for services by category
final servicesByCategoryProvider = StreamProvider.family<List<ServiceModel>, String>((ref, category) {
  final repository = ref.read(servicesRepositoryProvider);
  return repository.getServicesByCategory(category);
});