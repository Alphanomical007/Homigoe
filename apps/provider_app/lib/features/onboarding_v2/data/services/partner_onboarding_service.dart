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
    await _firestore.collection('partners').doc(partnerId).set(
      {
        'onboardingStatus': 'pending_approval',
        'onboardingData': onboardingData,
        'submittedAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
  }

  /// Get partner's onboarding status
  Future<String?> getOnboardingStatus(String partnerId) async {
    final doc = await _firestore.collection('partners').doc(partnerId).get();
    return doc.data()?['onboardingStatus'] as String?;
  }

  /// Save onboarding progress
  Future<void> saveProgress({
    required String partnerId,
    required Map<String, dynamic> progressData,
  }) async {
    await _firestore.collection('partners').doc(partnerId).set(
      {
        'onboardingProgress': progressData,
        'updatedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
  }
}
