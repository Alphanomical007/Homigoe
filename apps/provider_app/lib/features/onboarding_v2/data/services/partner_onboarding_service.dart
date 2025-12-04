import 'package:cloud_firestore/cloud_firestore.dart';

/// Service for managing partner onboarding data in Firestore
class PartnerOnboardingService {
  PartnerOnboardingService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  /// Update partner's onboarding status to 'Pending Approval'
  Future<void> submitForApproval({
    required String partnerId,
    required Map<String, dynamic> onboardingData,
  }) async {
    // Map onboarding data to User/Provider schema
    final businessName = onboardingData['businessName'] as String?;
    final email = onboardingData['email'] as String?;
    final phone = onboardingData['phone'] as String?;
    final bio = onboardingData['bio'] as String?;
    final address = onboardingData['address'] as String?;
    final serviceCategory = onboardingData['serviceCategory'] as String?;
    final experienceYears = onboardingData['experienceYears'] as String?;
    
    await _firestore.collection('users').doc(partnerId).set(
      {
        'role': 'provider',
        'displayName': businessName,
        'email': email,
        'phoneNumber': phone,
        'updatedAt': FieldValue.serverTimestamp(),
        'providerDetails': {
          'businessName': businessName,
          'description': bio,
          'contactInfo': {
            'phone': phone,
            'address': address,
          },
          'serviceCategories': serviceCategory != null ? [serviceCategory] : [],
          'experienceYears': experienceYears,
          'isVerified': false, // Marks as Pending Approval in Admin Panel
          'onboardingStatus': 'pending_approval',
          'onboardingData': onboardingData, // Keep original raw data
          'submittedAt': DateTime.now().toIso8601String(),
        },
      },
      SetOptions(merge: true),
    );
  }

  /// Get partner's onboarding status
  Future<String?> getOnboardingStatus(String partnerId) async {
    final doc = await _firestore.collection('users').doc(partnerId).get();
    final data = doc.data();
    if (data == null) return null;
    final providerDetails = data['providerDetails'] as Map<String, dynamic>?;
    return providerDetails?['onboardingStatus'] as String?;
  }

  /// Save onboarding progress
  Future<void> saveProgress({
    required String partnerId,
    required Map<String, dynamic> progressData,
  }) async {
    await _firestore.collection('users').doc(partnerId).set(
      {
        'providerDetails': {
          'onboardingProgress': progressData,
          'updatedAt': DateTime.now().toIso8601String(),
        },
      },
      SetOptions(merge: true),
    );
  }
}
