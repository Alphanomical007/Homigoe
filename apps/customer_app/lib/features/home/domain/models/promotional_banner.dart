import 'package:cloud_firestore/cloud_firestore.dart';

/// Promotional banner model
class PromotionalBanner {
  final String id;
  final String title;
  final String subtitle;
  final String imageUrl;
  final String? videoUrl; // New: Video promotional ad support
  final bool isVideo; // New: Indicates if this is a video banner
  final String? actionUrl;
  final String? actionType; // 'service', 'external', 'screen'
  final int displayOrder;
  final bool isActive;
  final DateTime? startDate;
  final DateTime? endDate;

  const PromotionalBanner({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.imageUrl,
    this.videoUrl,
    this.isVideo = false,
    this.actionUrl,
    this.actionType,
    this.displayOrder = 0,
    this.isActive = true,
    this.startDate,
    this.endDate,
  });

  bool get isCurrentlyActive {
    if (!isActive) return false;
    
    final now = DateTime.now();
    if (startDate != null && now.isBefore(startDate!)) return false;
    if (endDate != null && now.isAfter(endDate!)) return false;
    
    return true;
  }

  PromotionalBanner copyWith({
    String? id,
    String? title,
    String? subtitle,
    String? imageUrl,
    String? videoUrl,
    bool? isVideo,
    String? actionUrl,
    String? actionType,
    int? displayOrder,
    bool? isActive,
    DateTime? startDate,
    DateTime? endDate,
  }) {
    return PromotionalBanner(
      id: id ?? this.id,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      imageUrl: imageUrl ?? this.imageUrl,
      videoUrl: videoUrl ?? this.videoUrl,
      isVideo: isVideo ?? this.isVideo,
      actionUrl: actionUrl ?? this.actionUrl,
      actionType: actionType ?? this.actionType,
      displayOrder: displayOrder ?? this.displayOrder,
      isActive: isActive ?? this.isActive,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
    );
  }

  factory PromotionalBanner.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> snapshot,
  ) {
    final data = snapshot.data() ?? <String, dynamic>{};
    
    return PromotionalBanner(
      id: snapshot.id,
      title: data['title'] as String? ?? '',
      subtitle: data['subtitle'] as String? ?? '',
      imageUrl: data['imageUrl'] as String? ?? '',
      videoUrl: data['videoUrl'] as String?,
      isVideo: data['isVideo'] as bool? ?? false,
      actionUrl: data['actionUrl'] as String?,
      actionType: data['actionType'] as String?,
      displayOrder: (data['displayOrder'] as num?)?.toInt() ?? 0,
      isActive: data['isActive'] as bool? ?? true,
      startDate: (data['startDate'] as Timestamp?)?.toDate(),
      endDate: (data['endDate'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'title': title,
      'subtitle': subtitle,
      'imageUrl': imageUrl,
      'videoUrl': videoUrl,
      'isVideo': isVideo,
      'actionUrl': actionUrl,
      'actionType': actionType,
      'displayOrder': displayOrder,
      'isActive': isActive,
      'startDate': startDate != null ? Timestamp.fromDate(startDate!) : null,
      'endDate': endDate != null ? Timestamp.fromDate(endDate!) : null,
    };
  }
}

/// Local fallback banners used when no remote campaigns are available
class PromotionalBannerData {
  static final List<PromotionalBanner> fallbackBanners = [
    PromotionalBanner(
      id: 'welcome-offer',
      title: '50% OFF First Service',
      subtitle: 'New users get half price on cleaning',
      imageUrl: 'https://images.unsplash.com/photo-1581578731548-c64695cc6952?w=1200&q=80',
      actionUrl: 'cleaning',
      actionType: 'service',
      displayOrder: 1,
      isActive: true,
      startDate: DateTime.now().subtract(const Duration(days: 7)),
      endDate: DateTime.now().add(const Duration(days: 30)),
    ),
    PromotionalBanner(
      id: 'deep-cleaning-special',
      title: 'Deep Cleaning Special',
      subtitle: 'Advanced cleaning for your entire home',
      imageUrl: 'https://images.unsplash.com/photo-1628177142898-93e36e4e3a50?w=1200&q=80',
      actionUrl: 'cleaning',
      actionType: 'service',
      displayOrder: 2,
      isActive: true,
      startDate: DateTime.now().subtract(const Duration(days: 5)),
      endDate: DateTime.now().add(const Duration(days: 45)),
    ),
    PromotionalBanner(
      id: 'summer-special',
      title: 'Summer Cool Deal',
      subtitle: 'AC Servicing starting at ₹499',
      imageUrl: 'https://images.unsplash.com/photo-1508394522741-82ac9c15ba69?w=1200&q=80',
      actionUrl: 'ac_services',
      actionType: 'service',
      displayOrder: 3,
      isActive: true,
      startDate: DateTime.now().subtract(const Duration(days: 1)),
      endDate: DateTime.now().add(const Duration(days: 60)),
    ),
    PromotionalBanner(
      id: 'referral-bonus',
      title: 'Refer Friends & Earn',
      subtitle: 'Get ₹200 cashback for each referral',
      imageUrl: 'https://images.unsplash.com/photo-1522071820081-009f0129c71c?w=1200&q=80',
      actionUrl: 'referral',
      actionType: 'screen',
      displayOrder: 4,
      isActive: true,
      startDate: DateTime.now().subtract(const Duration(days: 30)),
      endDate: null, // Ongoing
    ),
  ];
}
