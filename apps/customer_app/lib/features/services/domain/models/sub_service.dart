/// Represents a sub-service that can be added to cart
class SubService {
  final String id;
  final String parentServiceId;
  final String name;
  final String description;
  final double price;
  final int durationMinutes;
  final String? imageUrl;
  final bool isPopular;

  const SubService({
    required this.id,
    required this.parentServiceId,
    required this.name,
    required this.description,
    required this.price,
    required this.durationMinutes,
    this.imageUrl,
    this.isPopular = false,
  });

  factory SubService.fromFirestore(
    Map<String, dynamic> data,
    String parentServiceId,
  ) {
    return SubService(
      id: data['id'] as String? ?? '',
      parentServiceId: parentServiceId,
      name: data['name'] as String? ?? '',
      description: data['description'] as String? ?? '',
      price: (data['price'] as num?)?.toDouble() ?? 0.0,
      durationMinutes: (data['durationMinutes'] as num?)?.toInt() ?? 60,
      imageUrl: data['imageUrl'] as String?,
      isPopular: data['isPopular'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'price': price,
      'durationMinutes': durationMinutes,
      'imageUrl': imageUrl,
      'isPopular': isPopular,
    };
  }
}

/// Sample sub-services used as local seed data
class SubServiceData {
  static List<SubService> getForService(String serviceId) {
    switch (serviceId) {
      case 'cleaning':
        return _cleaningServices;
      case 'ac':
        return _acServices;
      case 'plumbing':
        return _plumbingServices;
      case 'electrical':
        return _electricalServices;
      case 'painting':
        return _paintingServices;
      case 'car_wash':
        return _carCareServices;
      default:
        return [];
    }
  }

  static final List<SubService> _cleaningServices = [
    const SubService(
      id: 'basic-clean',
      parentServiceId: 'cleaning',
      name: 'Basic Cleaning',
      description:
          'Essential cleaning for all rooms including dusting and mopping',
      price: 899,
      durationMinutes: 90,
      isPopular: true,
    ),
    const SubService(
      id: 'deep-clean',
      parentServiceId: 'cleaning',
      name: 'Deep Cleaning',
      description: 'Intensive cleaning including hard-to-reach areas',
      price: 1499,
      durationMinutes: 180,
      isPopular: true,
    ),
    const SubService(
      id: 'kitchen-clean',
      parentServiceId: 'cleaning',
      name: 'Kitchen Deep Clean',
      description: 'Complete kitchen sanitization including appliances',
      price: 699,
      durationMinutes: 60,
    ),
    const SubService(
      id: 'bathroom-clean',
      parentServiceId: 'cleaning',
      name: 'Bathroom Deep Clean',
      description: 'Thorough bathroom cleaning and sanitization',
      price: 499,
      durationMinutes: 45,
    ),
  ];

  static final List<SubService> _acServices = [
    const SubService(
      id: 'ac-service',
      parentServiceId: 'ac',
      name: 'AC Service & Repair',
      description: 'Complete AC system inspection and maintenance',
      price: 499,
      durationMinutes: 60,
      isPopular: true,
    ),
    const SubService(
      id: 'ac-gas-refill',
      parentServiceId: 'ac',
      name: 'Gas Refilling',
      description: 'Refrigerant gas top-up for optimal cooling',
      price: 1999,
      durationMinutes: 45,
    ),
    const SubService(
      id: 'ac-deep-clean',
      parentServiceId: 'ac',
      name: 'AC Deep Cleaning',
      description: 'Internal coil cleaning and sanitization',
      price: 899,
      durationMinutes: 90,
      isPopular: true,
    ),
    const SubService(
      id: 'ac-installation',
      parentServiceId: 'ac',
      name: 'AC Installation',
      description: 'Professional AC mounting and setup',
      price: 1299,
      durationMinutes: 120,
    ),
  ];

  static final List<SubService> _plumbingServices = [
    const SubService(
      id: 'leak-fix',
      parentServiceId: 'plumbing',
      name: 'Leak Repair',
      description: 'Fix dripping taps, pipes, and connections',
      price: 349,
      durationMinutes: 45,
      isPopular: true,
    ),
    const SubService(
      id: 'drain-clean',
      parentServiceId: 'plumbing',
      name: 'Drain Cleaning',
      description: 'Clear blocked drains and pipes',
      price: 599,
      durationMinutes: 60,
    ),
    const SubService(
      id: 'toilet-install',
      parentServiceId: 'plumbing',
      name: 'Toilet Installation',
      description: 'Complete toilet fitting and plumbing',
      price: 1299,
      durationMinutes: 120,
    ),
    const SubService(
      id: 'tap-replace',
      parentServiceId: 'plumbing',
      name: 'Tap Replacement',
      description: 'Remove old tap and install new one',
      price: 299,
      durationMinutes: 30,
    ),
  ];

  static final List<SubService> _electricalServices = [
    const SubService(
      id: 'safety-check',
      parentServiceId: 'electrical',
      name: 'Safety Inspection',
      description: 'Complete home electrical safety audit',
      price: 799,
      durationMinutes: 90,
      isPopular: true,
    ),
    const SubService(
      id: 'switch-install',
      parentServiceId: 'electrical',
      name: 'Switch/Socket Installation',
      description: 'Install or replace switches and sockets',
      price: 199,
      durationMinutes: 30,
    ),
    const SubService(
      id: 'fan-install',
      parentServiceId: 'electrical',
      name: 'Fan Installation',
      description: 'Ceiling or wall fan mounting and wiring',
      price: 399,
      durationMinutes: 45,
    ),
    const SubService(
      id: 'wiring-repair',
      parentServiceId: 'electrical',
      name: 'Wiring Repair',
      description: 'Fix faulty wiring and connections',
      price: 599,
      durationMinutes: 60,
    ),
  ];

  static final List<SubService> _paintingServices = [
    const SubService(
      id: 'wall-paint',
      parentServiceId: 'painting',
      name: 'Wall Painting',
      description: 'Professional wall painting per room',
      price: 2499,
      durationMinutes: 480,
      isPopular: true,
    ),
    const SubService(
      id: 'texture-paint',
      parentServiceId: 'painting',
      name: 'Texture Painting',
      description: 'Designer texture finish for walls',
      price: 3999,
      durationMinutes: 600,
    ),
    const SubService(
      id: 'wood-polish',
      parentServiceId: 'painting',
      name: 'Wood Polishing',
      description: 'Furniture and woodwork polishing',
      price: 1299,
      durationMinutes: 240,
    ),
    const SubService(
      id: 'waterproof',
      parentServiceId: 'painting',
      name: 'Waterproofing',
      description: 'Wall waterproofing treatment',
      price: 1999,
      durationMinutes: 180,
    ),
  ];

  static final List<SubService> _carCareServices = [
    const SubService(
      id: 'car-foam-wash',
      parentServiceId: 'car_wash',
      name: 'Foam Wash - Hatchback',
      description:
          'Snow foam wash with tyre and wheel detailing for hatchbacks.',
      price: 499,
      durationMinutes: 45,
      isPopular: true,
    ),
    const SubService(
      id: 'car-foam-wash-sedan',
      parentServiceId: 'car_wash',
      name: 'Foam Wash - Sedan',
      description:
          'Premium foam wash with alloy polishing tailored for sedans.',
      price: 599,
      durationMinutes: 55,
    ),
    const SubService(
      id: 'car-foam-wash-suv',
      parentServiceId: 'car_wash',
      name: 'Foam Wash - SUV',
      description: 'Comprehensive exterior wash with underbody rinse for SUVs.',
      price: 699,
      durationMinutes: 65,
    ),
    const SubService(
      id: 'car-ceramic-coat',
      parentServiceId: 'car_wash',
      name: 'Ceramic Coating Upgrade',
      description:
          '9H ceramic coating with paint correction and gloss sealant.',
      price: 5999,
      durationMinutes: 360,
    ),
    const SubService(
      id: 'car-interior-sanitize',
      parentServiceId: 'car_wash',
      name: 'Interior Detailing & Sanitization',
      description:
          'Steam cleaning, upholstery shampoo, and ozone sanitisation.',
      price: 1499,
      durationMinutes: 120,
    ),
  ];
}
