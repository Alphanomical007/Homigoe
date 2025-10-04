import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../shared/theme/app_text_styles.dart';
import '../../domain/models/provider_onboarding.dart';
import '../controllers/provider_onboarding_controller.dart';
import '../widgets/completion_step.dart';
import '../widgets/onboarding_stepper.dart';
import '../widgets/personal_info_step.dart';
import '../widgets/profile_setup_step.dart';
import '../widgets/services_selection_step.dart';
import '../widgets/verification_step.dart';
import '../widgets/loading/onboarding_error_view.dart';
import '../widgets/loading/onboarding_loading_view.dart';

class ProviderOnboardingPage extends ConsumerStatefulWidget {
  const ProviderOnboardingPage({super.key});

  @override
  ConsumerState<ProviderOnboardingPage> createState() => _ProviderOnboardingPageState();
}

class _ProviderOnboardingPageState extends ConsumerState<ProviderOnboardingPage> {
  final PageController _pageController = PageController();
  int _currentStep = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AsyncValue<ProviderOnboardingUiState> onboardingState =
        ref.watch(providerOnboardingControllerProvider);

    return onboardingState.when(
      loading: () => const Scaffold(body: OnboardingLoadingView()),
      error: (Object error, StackTrace stack) => Scaffold(
        body: OnboardingErrorView(
          message: 'We couldn\'t load your onboarding progress. Pull to retry.',
          onRetry: () => ref.invalidate(providerOnboardingControllerProvider),
        ),
      ),
      data: (ProviderOnboardingUiState state) {
        _syncStepWithStatus(state);
        final Map<String, dynamic> draftMap = _draftToMap(state);

        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: _buildAppBar(state),
          body: RefreshIndicator(
            color: AppColors.primary,
            onRefresh: () async {
              ref.invalidate(providerOnboardingControllerProvider);
              await ref.read(providerOnboardingControllerProvider.future);
            },
            child: Column(
              children: [
                OnboardingStepper(
                  currentStep: _currentStep,
                  totalSteps: 5,
                  steps: const [
                    'Personal Info',
                    'Services',
                    'Verification',
                    'Profile Setup',
                    'Complete',
                  ],
                ),
                if (state.errorMessage != null)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                    child: _buildBanner(
                      background: AppColors.error.withValues(alpha: 0.12),
                      border: AppColors.error.withValues(alpha: 0.28),
                      icon: Icons.error_outline,
                      iconColor: AppColors.error,
                      message: state.errorMessage!,
                    ),
                  ),
                if (state.isSaving)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                    child: _buildBanner(
                      background: AppColors.info.withValues(alpha: 0.08),
                      border: AppColors.info.withValues(alpha: 0.18),
                      icon: Icons.cloud_upload_outlined,
                      iconColor: AppColors.info,
                      message: 'Saving your progress…',
                    ),
                  ),
                Expanded(
                  child: PageView(
                    controller: _pageController,
                    physics: const NeverScrollableScrollPhysics(),
                    onPageChanged: (int index) => setState(() => _currentStep = index),
                    children: [
                      PersonalInfoStep(
                        onNext: (Map<String, dynamic> data) => _handleStepComplete(data),
                        initialData: draftMap,
                      ),
                      ServicesSelectionStep(
                        onNext: (Map<String, dynamic> data) => _handleStepComplete(data),
                        onBack: _handleStepBack,
                        initialData: draftMap,
                      ),
                      VerificationStep(
                        onNext: (Map<String, dynamic> data) => _handleStepComplete(data),
                        onBack: _handleStepBack,
                        initialData: draftMap,
                      ),
                      ProfileSetupStep(
                        onNext: (Map<String, dynamic> data) => _handleStepComplete(data),
                        onBack: _handleStepBack,
                        initialData: draftMap,
                      ),
                      CompletionStep(
                        status: state.status,
                        isSubmitting: state.isSubmitting,
                        onComplete: () {
                          unawaited(_handleOnboardingComplete(state));
                        },
                        onBack: () => _handleCompletionBack(state),
                        allData: draftMap,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  PreferredSizeWidget _buildAppBar(ProviderOnboardingUiState state) {
    final ProviderReviewState reviewState = state.status.state;
    final bool isSubmitted = reviewState == ProviderReviewState.submitted;
    final bool needsChanges = reviewState == ProviderReviewState.needsChanges;
    final bool showBack = _currentStep > 0 && (!isSubmitted || needsChanges);
    final bool showSubmitted = isSubmitted;
    final bool showApproved = state.status.isApproved;

    return AppBar(
      backgroundColor: AppColors.background,
      elevation: 0,
      leading: IconButton(
        icon: Icon(showBack ? Icons.arrow_back : Icons.close, color: AppColors.textPrimary),
        onPressed: showBack ? _handleStepBack : _confirmExit,
      ),
      title: Column(
        children: [
          Text(
            'Provider Registration',
            style: AppTextStyles.h4.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (showSubmitted)
            Text(
              'Submitted • Awaiting review',
              style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary),
            )
          else if (needsChanges)
            Text(
              'Changes requested • Update details to resubmit',
              style: AppTextStyles.bodySmall.copyWith(color: AppColors.warning),
            )
          else if (showApproved)
            Text(
              'Approved • You\'re ready to earn',
              style: AppTextStyles.bodySmall.copyWith(color: AppColors.success),
            ),
        ],
      ),
      centerTitle: true,
      actions: [
        if (showSubmitted)
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Icon(Icons.verified, color: AppColors.info),
          ),
      ],
    );
  }

  Widget _buildBanner({
    required Color background,
    required Color border,
    required IconData icon,
    required Color iconColor,
    required String message,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: border),
      ),
      child: Row(
        children: [
          Icon(icon, color: iconColor, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              message,
              style: AppTextStyles.bodySmall.copyWith(color: AppColors.textPrimary),
            ),
          ),
        ],
      ),
    );
  }

  void _handleStepComplete(Map<String, dynamic> data) {
    _mergeAdditionalFields(data);
    ref.read(providerOnboardingControllerProvider.notifier).saveDraft(data);
    if (_currentStep < 4) {
      _pageController.nextPage(duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
    }
  }

  void _handleCompletionBack(ProviderOnboardingUiState state) {
    if (state.status.state == ProviderReviewState.submitted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppColors.info,
          content: const Text('Your application is under review. Editing is locked until review completes.'),
        ),
      );
      return;
    }
    _handleStepBack();
  }

  void _handleStepBack() {
    if (_currentStep == 0) {
      _confirmExit();
      return;
    }
    _pageController.previousPage(duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
  }

  Future<void> _handleOnboardingComplete(ProviderOnboardingUiState state) async {
    if (!state.canSubmit) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppColors.warning,
          content: const Text('Please complete every required section before submitting.'),
        ),
      );
      return;
    }

    if (state.status.state == ProviderReviewState.submitted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppColors.info,
          content: const Text('Your application is already under review.'),
        ),
      );
      return;
    }

    if (state.status.state == ProviderReviewState.approved) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppColors.success,
          content: const Text('You are already approved—enjoy the dashboard!'),
        ),
      );
      return;
    }

    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    try {
      await ref.read(providerOnboardingControllerProvider.notifier).submit();
      if (!mounted) return;
      messenger.showSnackBar(
        SnackBar(
          backgroundColor: AppColors.success,
          content: const Text('Application submitted! We\'ll notify you once reviewed.'),
        ),
      );
      if (_currentStep != 4) {
        _pageController.animateToPage(
          4,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
        );
      }
      navigator.popUntil((Route<dynamic> route) => route.isFirst);
    } catch (_) {
      if (!mounted) return;
      messenger.showSnackBar(
        SnackBar(
          backgroundColor: AppColors.error,
          content: const Text('Something went wrong while submitting. Please try again.'),
        ),
      );
    }
  }

  void _confirmExit() {
    showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (BuildContext context) {
        return Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Exit registration?', style: AppTextStyles.h4.copyWith(fontWeight: FontWeight.w600)),
              const SizedBox(height: 12),
              Text(
                'Your progress is saved automatically. You can return anytime to finish onboarding.',
                style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Continue editing'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context);
                        Navigator.pop(context);
                      },
                      child: const Text('Exit'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  void _mergeAdditionalFields(Map<String, dynamic> data) {
    if (data.containsKey('firstName') || data.containsKey('lastName')) {
      final String first = data['firstName'] ?? '';
      final String last = data['lastName'] ?? '';
      data['name'] = [first, last].where((String value) => value.trim().isNotEmpty).join(' ');
    }
  }

  void _syncStepWithStatus(ProviderOnboardingUiState state) {
    final ProviderReviewState reviewState = state.status.state;
    final bool shouldShowCompletion = reviewState == ProviderReviewState.submitted ||
        reviewState == ProviderReviewState.approved;

    if (shouldShowCompletion && _currentStep != 4) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        setState(() {
          _currentStep = 4;
        });
        _pageController.jumpToPage(4);
      });
    }
  }

  Map<String, dynamic> _draftToMap(ProviderOnboardingUiState state) {
    final Map<String, dynamic> draft = {
      'firstName': state.draft.firstName,
      'lastName': state.draft.lastName,
      'email': state.draft.email,
      'phone': state.draft.phone,
      'address': state.draft.address,
      'selectedServices': state.draft.selectedServices,
      'verification': state.draft.verificationChecklist,
      'documents': state.draft.uploadedDocuments,
      'bio': state.draft.bio,
      'experienceDescription': state.draft.experienceDescription,
      'experienceYears': state.draft.experienceYears,
      'hourlyRate': state.draft.hourlyRate,
      'profileImage': state.draft.profileImageUrl,
      'workSamples': state.draft.workSamples,
      'name': state.draft.fullName,
    };

    if (state.status.reviewerNotes != null) {
      draft['reviewerNotes'] = state.status.reviewerNotes;
    }

    return draft;
  }
}