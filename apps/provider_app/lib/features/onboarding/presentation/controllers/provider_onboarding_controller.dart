import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/repositories/provider_onboarding_repository.dart';
import '../../domain/models/provider_onboarding.dart';
import '../../../authentication/domain/providers/auth_providers.dart';

final providerOnboardingRepositoryProvider = Provider<ProviderOnboardingRepository>((ref) {
  return ProviderOnboardingRepository();
});

final providerOnboardingControllerProvider =
    AsyncNotifierProvider<ProviderOnboardingController, ProviderOnboardingUiState>(
  ProviderOnboardingController.new,
);

class ProviderOnboardingUiState {
  const ProviderOnboardingUiState({
    required this.providerId,
    required this.draft,
    required this.status,
    required this.isLoading,
    required this.isSaving,
    required this.isSubmitting,
    required this.errorMessage,
  });

  final String providerId;
  final ProviderOnboardingDraft draft;
  final ProviderOnboardingStatus status;
  final bool isLoading;
  final bool isSaving;
  final bool isSubmitting;
  final String? errorMessage;

  bool get canSubmit => draft.isReadyForSubmission && !isSubmitting;

  ProviderOnboardingUiState copyWith({
    ProviderOnboardingDraft? draft,
    ProviderOnboardingStatus? status,
    bool? isLoading,
    bool? isSaving,
    bool? isSubmitting,
    String? errorMessage,
  }) {
    return ProviderOnboardingUiState(
      providerId: providerId,
      draft: draft ?? this.draft,
      status: status ?? this.status,
      isLoading: isLoading ?? this.isLoading,
      isSaving: isSaving ?? this.isSaving,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      errorMessage: errorMessage,
    );
  }
}

class ProviderOnboardingController extends AsyncNotifier<ProviderOnboardingUiState> {
  ProviderOnboardingRepository get _repository => ref.read(providerOnboardingRepositoryProvider);

  StreamSubscription<ProviderOnboardingStatus>? _statusSubscription;

  @override
  Future<ProviderOnboardingUiState> build() async {
    final String providerId = ref.watch(currentProviderIdProvider);

    final ProviderOnboardingDraft initialDraft = await _repository.loadDraft(providerId);
    final Stream<ProviderOnboardingStatus> statusStream = _repository.watchStatus(providerId);
    final ProviderOnboardingStatus initialStatus = await statusStream.first;

    _statusSubscription = statusStream.skip(1).listen((ProviderOnboardingStatus status) {
      final AsyncValue<ProviderOnboardingUiState> current = state;
      if (!current.hasValue) return;
      state = AsyncValue.data(current.requireValue.copyWith(status: status, errorMessage: null));
    });

    ref.onDispose(() {
      _statusSubscription?.cancel();
    });

    return ProviderOnboardingUiState(
      providerId: providerId,
      draft: initialDraft,
      status: initialStatus,
      isLoading: false,
      isSaving: false,
      isSubmitting: false,
      errorMessage: null,
    );
  }

  Future<void> saveDraft(Map<String, dynamic> updates) async {
    final ProviderOnboardingUiState current = state.requireValue;
    final ProviderOnboardingDraft merged = _mergeDraft(current.draft, updates);
    state = AsyncValue.data(
      current.copyWith(draft: merged, isSaving: true, errorMessage: null),
    );

    try {
      final ProviderOnboardingDraft persisted = await _repository.saveDraft(merged);
      state = AsyncValue.data(
        state.requireValue.copyWith(draft: persisted, isSaving: false),
      );
    } catch (error) {
      state = AsyncValue.data(
        state.requireValue.copyWith(isSaving: false, errorMessage: 'Failed to save draft. Please retry.'),
      );
      rethrow;
    }
  }

  Future<void> submit() async {
    final ProviderOnboardingUiState current = state.requireValue;
    if (!current.canSubmit) {
      state = AsyncValue.data(
        current.copyWith(errorMessage: 'Please complete all required steps before submitting.'),
      );
      return;
    }

    state = AsyncValue.data(current.copyWith(isSubmitting: true, errorMessage: null));
    try {
      await _repository.submitDraft(current.draft);
      state = AsyncValue.data(
        state.requireValue.copyWith(isSubmitting: false),
      );
    } catch (error) {
      state = AsyncValue.data(
        state.requireValue.copyWith(
          isSubmitting: false,
          errorMessage: 'Submission failed. Check your connection and try again.',
        ),
      );
      rethrow;
    }
  }

  ProviderOnboardingDraft _mergeDraft(
    ProviderOnboardingDraft draft,
    Map<String, dynamic> updates,
  ) {
    return draft.copyWith(
      firstName: updates['firstName'] ?? draft.firstName,
      lastName: updates['lastName'] ?? draft.lastName,
      email: updates['email'] ?? draft.email,
      phone: updates['phone'] ?? draft.phone,
      address: updates['address'] ?? draft.address,
      selectedServices: (updates['selectedServices'] as List<String>?) ?? draft.selectedServices,
      verificationChecklist:
          (updates['verification'] as Map<String, bool>?) ?? draft.verificationChecklist,
      uploadedDocuments:
          (updates['documents'] as Map<String, String>?) ?? draft.uploadedDocuments,
      bio: updates['bio'] ?? draft.bio,
      experienceDescription:
          updates['experienceDescription'] ?? draft.experienceDescription,
      experienceYears: updates['experienceYears'] ?? draft.experienceYears,
      hourlyRate: (updates['hourlyRate'] as num?)?.toDouble() ?? draft.hourlyRate,
      profileImageUrl: updates['profileImage'] ?? draft.profileImageUrl,
      workSamples: (updates['workSamples'] as List<String>?) ?? draft.workSamples,
      updatedAt: DateTime.now(),
    );
  }
}
