import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../auth/domain/app_user.dart';
import 'saved_address.dart';

/// Customer profile persisted inside Firestore at `/users/{uid}`.
class CustomerProfile {
  CustomerProfile({
    required this.uid,
    required this.email,
    this.displayName,
    this.phoneNumber,
    this.photoUrl,
    required this.createdAt,
    required this.updatedAt,
    List<SavedAddress>? addresses,
    // Extended profile fields
    this.dateOfBirth,
    this.gender,
    this.alternatePhone,
    this.emergencyContactName,
    this.emergencyContactPhone,
    // Billing & Payment
    this.preferredPaymentMethod,
    this.gstNumber,
    this.panNumber,
    // Preferences
    this.language,
    this.notificationsEnabled = true,
    this.emailNotifications = true,
    this.smsNotifications = true,
    this.preferredServiceTime,
    // Statistics
    this.totalBookings = 0,
    this.completedBookings = 0,
    this.cancelledBookings = 0,
    this.totalSpent = 0.0,
    this.averageRating = 0.0,
    this.loyaltyPoints = 0,
    this.membershipTier,
    this.lastBookingDate,
    // Additional info
    this.referralCode,
    this.referredBy,
    this.notes,
    this.referralCount = 0,
    this.referralEarnings = 0.0,
    this.isVerified = false,
    this.isActive = true,
  }) : addresses = List<SavedAddress>.unmodifiable(addresses ?? const <SavedAddress>[]);

  final String uid;
  final String email;
  final String? displayName;
  final String? phoneNumber;
  final String? photoUrl;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<SavedAddress> addresses;
  
  // Extended profile fields
  final DateTime? dateOfBirth;
  final String? gender;
  final String? alternatePhone;
  final String? emergencyContactName;
  final String? emergencyContactPhone;
  
  // Billing & Payment
  final String? preferredPaymentMethod;
  final String? gstNumber;
  final String? panNumber;
  
  // Preferences
  final String? language;
  final bool notificationsEnabled;
  final bool emailNotifications;
  final bool smsNotifications;
  final String? preferredServiceTime; // e.g., "morning", "afternoon", "evening"
  
  // Statistics
  final int totalBookings;
  final int completedBookings;
  final int cancelledBookings;
  final double totalSpent;
  final double averageRating;
  final int loyaltyPoints;
  final String? membershipTier; // e.g., "Bronze", "Silver", "Gold", "Platinum"
  final DateTime? lastBookingDate;
  
  // Additional info
  final String? referralCode;
  final String? referredBy;
  final String? notes;
  final int referralCount;
  final double referralEarnings;
  final bool isVerified;
  final bool isActive;

  bool get hasDefaultAddress => addresses.any((SavedAddress a) => a.isDefault);

  SavedAddress? get defaultAddress {
    for (final SavedAddress address in addresses) {
      if (address.isDefault) {
        return address;
      }
    }
    if (addresses.isNotEmpty) {
      return addresses.first;
    }
    return null;
  }

  CustomerProfile copyWith({
    String? uid,
    String? email,
    String? displayName,
    String? phoneNumber,
    String? photoUrl,
    DateTime? createdAt,
    DateTime? updatedAt,
    List<SavedAddress>? addresses,
    DateTime? dateOfBirth,
    String? gender,
    String? alternatePhone,
    String? emergencyContactName,
    String? emergencyContactPhone,
    String? preferredPaymentMethod,
    String? gstNumber,
    String? panNumber,
    String? language,
    bool? notificationsEnabled,
    bool? emailNotifications,
    bool? smsNotifications,
    String? preferredServiceTime,
    int? totalBookings,
    int? completedBookings,
    int? cancelledBookings,
    double? totalSpent,
    double? averageRating,
    int? loyaltyPoints,
    String? membershipTier,
    DateTime? lastBookingDate,
    String? referralCode,
    String? referredBy,
    String? notes,
    int? referralCount,
    double? referralEarnings,
    bool? isVerified,
    bool? isActive,
  }) {
    return CustomerProfile(
      uid: uid ?? this.uid,
      email: email ?? this.email,
      displayName: displayName ?? this.displayName,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      photoUrl: photoUrl ?? this.photoUrl,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      addresses: addresses ?? this.addresses,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      gender: gender ?? this.gender,
      alternatePhone: alternatePhone ?? this.alternatePhone,
      emergencyContactName: emergencyContactName ?? this.emergencyContactName,
      emergencyContactPhone: emergencyContactPhone ?? this.emergencyContactPhone,
      preferredPaymentMethod: preferredPaymentMethod ?? this.preferredPaymentMethod,
      gstNumber: gstNumber ?? this.gstNumber,
      panNumber: panNumber ?? this.panNumber,
      language: language ?? this.language,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      emailNotifications: emailNotifications ?? this.emailNotifications,
      smsNotifications: smsNotifications ?? this.smsNotifications,
      preferredServiceTime: preferredServiceTime ?? this.preferredServiceTime,
      totalBookings: totalBookings ?? this.totalBookings,
      completedBookings: completedBookings ?? this.completedBookings,
      cancelledBookings: cancelledBookings ?? this.cancelledBookings,
      totalSpent: totalSpent ?? this.totalSpent,
      averageRating: averageRating ?? this.averageRating,
      loyaltyPoints: loyaltyPoints ?? this.loyaltyPoints,
      membershipTier: membershipTier ?? this.membershipTier,
      lastBookingDate: lastBookingDate ?? this.lastBookingDate,
      referralCode: referralCode ?? this.referralCode,
      referredBy: referredBy ?? this.referredBy,
      notes: notes ?? this.notes,
      referralCount: referralCount ?? this.referralCount,
      referralEarnings: referralEarnings ?? this.referralEarnings,
      isVerified: isVerified ?? this.isVerified,
      isActive: isActive ?? this.isActive,
    );
  }

  Map<String, dynamic> toFirestore() {
    return <String, dynamic>{
      'email': email,
      'displayName': displayName,
      'phoneNumber': phoneNumber,
      'photoUrl': photoUrl,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
      'savedAddresses': SavedAddress.listToRaw(addresses),
      // Extended fields
      'dateOfBirth': dateOfBirth != null ? Timestamp.fromDate(dateOfBirth!) : null,
      'gender': gender,
      'alternatePhone': alternatePhone,
      'emergencyContactName': emergencyContactName,
      'emergencyContactPhone': emergencyContactPhone,
      // Billing
      'preferredPaymentMethod': preferredPaymentMethod,
      'gstNumber': gstNumber,
      'panNumber': panNumber,
      // Preferences
      'language': language,
      'notificationsEnabled': notificationsEnabled,
      'emailNotifications': emailNotifications,
      'smsNotifications': smsNotifications,
      'preferredServiceTime': preferredServiceTime,
      // Statistics
      'totalBookings': totalBookings,
      'completedBookings': completedBookings,
      'cancelledBookings': cancelledBookings,
      'totalSpent': totalSpent,
      'averageRating': averageRating,
      'loyaltyPoints': loyaltyPoints,
      'membershipTier': membershipTier,
      'lastBookingDate': lastBookingDate != null ? Timestamp.fromDate(lastBookingDate!) : null,
      // Additional
      'referralCode': referralCode,
      'referredBy': referredBy,
      'notes': notes,
      'referralCount': referralCount,
      'referralEarnings': referralEarnings,
      'isVerified': isVerified,
      'isActive': isActive,
    };
  }

  factory CustomerProfile.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? <String, dynamic>{};
    return CustomerProfile(
      uid: doc.id,
      email: data['email'] as String? ?? '',
      displayName: data['displayName'] as String?,
      phoneNumber: data['phoneNumber'] as String?,
      photoUrl: data['photoUrl'] as String?,
      createdAt: _parseTimestamp(data['createdAt']) ?? DateTime.now(),
      updatedAt: _parseTimestamp(data['updatedAt']) ?? DateTime.now(),
      addresses: SavedAddress.listFromRaw(data['savedAddresses']),
      // Extended fields
      dateOfBirth: _parseTimestamp(data['dateOfBirth']),
      gender: data['gender'] as String?,
      alternatePhone: data['alternatePhone'] as String?,
      emergencyContactName: data['emergencyContactName'] as String?,
      emergencyContactPhone: data['emergencyContactPhone'] as String?,
      // Billing
      preferredPaymentMethod: data['preferredPaymentMethod'] as String?,
      gstNumber: data['gstNumber'] as String?,
      panNumber: data['panNumber'] as String?,
      // Preferences
      language: data['language'] as String?,
      notificationsEnabled: data['notificationsEnabled'] as bool? ?? true,
      emailNotifications: data['emailNotifications'] as bool? ?? true,
      smsNotifications: data['smsNotifications'] as bool? ?? true,
      preferredServiceTime: data['preferredServiceTime'] as String?,
      // Statistics
      totalBookings: data['totalBookings'] as int? ?? 0,
      completedBookings: data['completedBookings'] as int? ?? 0,
      cancelledBookings: data['cancelledBookings'] as int? ?? 0,
      totalSpent: (data['totalSpent'] as num?)?.toDouble() ?? 0.0,
      averageRating: (data['averageRating'] as num?)?.toDouble() ?? 0.0,
      loyaltyPoints: data['loyaltyPoints'] as int? ?? 0,
      membershipTier: data['membershipTier'] as String?,
      lastBookingDate: _parseTimestamp(data['lastBookingDate']),
      // Additional
      referralCode: data['referralCode'] as String?,
      referredBy: data['referredBy'] as String?,
      notes: data['notes'] as String?,
      referralCount: data['referralCount'] as int? ?? 0,
      referralEarnings: (data['referralEarnings'] as num?)?.toDouble() ?? 0.0,
      isVerified: data['isVerified'] as bool? ?? false,
      isActive: data['isActive'] as bool? ?? true,
    );
  }

  static DateTime? _parseTimestamp(dynamic value) {
    if (value is Timestamp) {
      return value.toDate();
    }
    if (value is DateTime) {
      return value;
    }
    if (value is num) {
      return DateTime.fromMillisecondsSinceEpoch(value.toInt());
    }
    if (value is String) {
      return DateTime.tryParse(value);
    }
    return null;
  }

  /// Creates a new profile instance from an authenticated user.
  factory CustomerProfile.fromAuthUser(AppUser user) {
    final now = DateTime.now();
    return CustomerProfile(
      uid: user.uid,
      email: user.email,
      displayName: user.displayName,
      phoneNumber: user.phoneNumber,
      photoUrl: user.photoUrl,
      createdAt: now,
      updatedAt: now,
      addresses: const <SavedAddress>[],
    );
  }
}
