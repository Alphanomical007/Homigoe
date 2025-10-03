import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/models/provider_onboarding.dart';

/// Repository responsible for persisting provider onboarding drafts and
/// coordinating submissions with Firestore.
class ProviderOnboardingRepository {
  ProviderOnboardingRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  static const String _draftPrefsPrefix = 'provider_onboarding_draft_';
  static const String _statusPrefsPrefix = 'provider_onboarding_status_';

  /// Loads the draft for a provider. Falls back to SharedPreferences cache
  /// when Firestore is unavailable (e.g. demo mode).
  Future<ProviderOnboardingDraft> loadDraft(String providerId) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String cacheKey = '$_draftPrefsPrefix$providerId';

    if (await _canUseFirestore()) {
      try {
        final DocumentSnapshot<Map<String, dynamic>> doc =
            await _firestore.collection('provider_onboarding').doc(providerId).get();
        if (doc.exists && doc.data() != null) {
          final ProviderOnboardingDraft draft =
              ProviderOnboardingDraft.fromJson(doc.data()!..['providerId'] = providerId);
          await prefs.setString(cacheKey, jsonEncode(draft.toJson()));
          return draft;
        }
      } catch (error, stack) {
        debugPrint('ProviderOnboardingRepository.loadDraft Firestore error: $error');
        debugPrintStack(stackTrace: stack);
      }
    }

    final String? cached = prefs.getString(cacheKey);
    if (cached != null) {
      try {
        return ProviderOnboardingDraft.fromJson(
          jsonDecode(cached) as Map<String, dynamic>,
        );
      } catch (error) {
        debugPrint('ProviderOnboardingRepository.loadDraft cache parse error: $error');
      }
    }

    return ProviderOnboardingDraft.empty(providerId);
  }

  /// Persists the draft locally and, if possible, remotely.
  Future<ProviderOnboardingDraft> saveDraft(ProviderOnboardingDraft draft) async {
    final ProviderOnboardingDraft withTimestamp =
        draft.copyWith(updatedAt: DateTime.now(), isSubmitted: false);

    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      '$_draftPrefsPrefix${withTimestamp.providerId}',
      jsonEncode(withTimestamp.toJson()),
    );

    if (await _canUseFirestore()) {
      try {
        await _firestore
            .collection('provider_onboarding')
            .doc(withTimestamp.providerId)
            .set({
          ...withTimestamp.toJson(),
          'updatedAt': FieldValue.serverTimestamp(),
          'state': reviewStateToString(ProviderReviewState.draft),
        }, SetOptions(merge: true));
      } catch (error, stack) {
        debugPrint('ProviderOnboardingRepository.saveDraft Firestore error: $error');
        debugPrintStack(stackTrace: stack);
      }
    }

    return withTimestamp;
  }

  /// Submits the final onboarding draft for review. Also provisions an initial
  /// provider profile record.
  Future<void> submitDraft(ProviderOnboardingDraft draft) async {
    final DateTime now = DateTime.now();
    final ProviderOnboardingDraft submittedSnapshot =
        draft.copyWith(updatedAt: now, isSubmitted: true);

    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      '$_draftPrefsPrefix${submittedSnapshot.providerId}',
      jsonEncode(submittedSnapshot.toJson()),
    );

    final ProviderOnboardingStatus status = ProviderOnboardingStatus(
      providerId: submittedSnapshot.providerId,
      state: ProviderReviewState.submitted,
      isSubmitted: true,
      isApproved: false,
      reviewerNotes: null,
      updatedAt: now,
    );

    await prefs.setString(
      '$_statusPrefsPrefix${submittedSnapshot.providerId}',
      jsonEncode(status.toJson()),
    );

    if (!await _canUseFirestore()) {
      debugPrint('Firestore unavailable; onboarding submission cached locally.');
      return;
    }

    try {
      final DocumentReference<Map<String, dynamic>> onboardingDoc =
          _firestore.collection('provider_onboarding').doc(submittedSnapshot.providerId);

      final DocumentReference<Map<String, dynamic>> providerDoc =
          _firestore.collection('providers').doc(submittedSnapshot.providerId);

      await _firestore.runTransaction((transaction) async {
        transaction.set(onboardingDoc, {
          ...submittedSnapshot.toJson(),
          'state': reviewStateToString(ProviderReviewState.submitted),
          'updatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));

        transaction.set(providerDoc, {
          'id': submittedSnapshot.providerId,
          'name': submittedSnapshot.fullName,
          'email': submittedSnapshot.email,
          'phone': submittedSnapshot.phone,
          'services': submittedSnapshot.selectedServices,
          'address': submittedSnapshot.address,
          'bio': submittedSnapshot.bio,
          'experienceYears': submittedSnapshot.experienceYears,
          'experienceDescription': submittedSnapshot.experienceDescription,
          'hourlyRate': submittedSnapshot.hourlyRate,
          'workSamples': submittedSnapshot.workSamples,
          'profileImageUrl': submittedSnapshot.profileImageUrl,
          'rating': 0,
          'totalJobs': 0,
          'isOnline': false,
          'createdAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
          'verification': {
            'state': 'submitted',
            'checklist': submittedSnapshot.verificationChecklist,
            'documents': submittedSnapshot.uploadedDocuments,
          },
        }, SetOptions(merge: true));

        transaction.set(
          onboardingDoc.collection('meta').doc('status'),
          {
            ...status.toJson(),
            'updatedAt': FieldValue.serverTimestamp(),
          },
          SetOptions(merge: true),
        );
      });
    } catch (error, stack) {
      debugPrint('ProviderOnboardingRepository.submitDraft Firestore error: $error');
      debugPrintStack(stackTrace: stack);
      rethrow;
    }
  }

  /// Watches the onboarding status for the provider.
  Stream<ProviderOnboardingStatus> watchStatus(String providerId) async* {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String cacheKey = '$_statusPrefsPrefix$providerId';

    final String? cached = prefs.getString(cacheKey);
    if (cached != null) {
      try {
        yield ProviderOnboardingStatus.fromJson(
          jsonDecode(cached) as Map<String, dynamic>,
        );
      } catch (error) {
        debugPrint('ProviderOnboardingRepository.watchStatus cache parse error: $error');
      }
    } else {
      yield ProviderOnboardingStatus.draft(providerId);
    }

    if (!await _canUseFirestore()) {
      return;
    }

    yield* _firestore
        .collection('provider_onboarding')
        .doc(providerId)
        .collection('meta')
        .doc('status')
        .snapshots()
        .map((snapshot) {
      if (!snapshot.exists || snapshot.data() == null) {
        return ProviderOnboardingStatus.draft(providerId);
      }
      final ProviderOnboardingStatus parsed =
          ProviderOnboardingStatus.fromJson(snapshot.data()!..['providerId'] = providerId);
      prefs.setString(cacheKey, jsonEncode(parsed.toJson()));
      return parsed;
    }).handleError((error, stack) {
      debugPrint('ProviderOnboardingRepository.watchStatus stream error: $error');
      debugPrintStack(stackTrace: stack);
    });
  }

  Future<bool> _canUseFirestore() async {
    try {
      if (Firebase.apps.isEmpty) {
        return false;
      }
      // Simple no-op call to ensure app initialised; avoid throwing for web without settings.
      _firestore.settings = const Settings(persistenceEnabled: true);
      return true;
    } catch (error) {
      debugPrint('Firestore unavailable: $error');
      return false;
    }
  }
}
