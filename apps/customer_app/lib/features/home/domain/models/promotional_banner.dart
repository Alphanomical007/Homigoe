import 'package:cloud_firestore/cloud_firestore.dart';

/// Promotional banner model
class PromotionalBanner {
  final String id;
  final String title;
  final String subtitle;
  final String imageUrl;
  final String? videoUrl; // New: Video promotional ad support
  final bool isVideo; // New: Indicates if this is a video banner
  final String? backgroundColor; // New: Hex color for background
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
    this.backgroundColor,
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
    String? backgroundColor,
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
      backgroundColor: backgroundColor ?? this.backgroundColor,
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
    final String? rawActionUrl = data['actionUrl'] as String?;
    final String? rawActionType = data['actionType'] as String?;
    final String? legacyTargetScreen = data['targetScreen'] as String?;

    String? resolvedActionType = rawActionType;
    String? resolvedActionUrl = rawActionUrl;

    if ((resolvedActionType == null || resolvedActionType.isEmpty) &&
        legacyTargetScreen != null &&
        legacyTargetScreen.isNotEmpty) {
      if (legacyTargetScreen.contains(':')) {
        final parts = legacyTargetScreen.split(':');
        if (parts.length >= 2) {
          resolvedActionType = parts.first;
          resolvedActionUrl = parts.sublist(1).join(':');
        }
      } else {
        resolvedActionType = 'screen';
        resolvedActionUrl = legacyTargetScreen;
      }
    }
    
    return PromotionalBanner(
      id: snapshot.id,
      title: data['title'] as String? ?? '',
      subtitle: data['subtitle'] as String? ?? '',
      imageUrl: data['imageUrl'] as String? ?? '',
      videoUrl: data['videoUrl'] as String?,
      isVideo: data['isVideo'] as bool? ?? false,
      backgroundColor: data['backgroundColor'] as String?,
      actionUrl: resolvedActionUrl,
      actionType: resolvedActionType,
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
      'backgroundColor': backgroundColor,
      'actionUrl': actionUrl,
      'actionType': actionType,
      'displayOrder': displayOrder,
      'isActive': isActive,
      'startDate': startDate != null ? Timestamp.fromDate(startDate!) : null,
      'endDate': endDate != null ? Timestamp.fromDate(endDate!) : null,
    };
  }
}

class PromotionalBannerData {
  static const List<PromotionalBanner> fallbackBanners = [
    PromotionalBanner(
      id: '1',
      title: 'Get 20% Off AC Service',
      subtitle: 'Summer Special Offer',
      imageUrl: 'https://images.unsplash.com/photo-1621905251189-08b45d6a269e?q=80&w=2069&auto=format&fit=crop',
      backgroundColor: '#E3F2FD',
      actionType: 'service',
      actionUrl: 'ac_service',
      displayOrder: 1,
    ),
    PromotionalBanner(
      id: '2',
      title: 'Home Cleaning Packages',
      subtitle: 'Starts at ₹499',
      imageUrl: 'https://images.unsplash.com/photo-1581578731117-104f2a41272c?q=80&w=2070&auto=format&fit=crop',
      backgroundColor: '#F3E5F5',
      actionType: 'category',
      actionUrl: 'cleaning',
      displayOrder: 2,
    ),
  ];
}


