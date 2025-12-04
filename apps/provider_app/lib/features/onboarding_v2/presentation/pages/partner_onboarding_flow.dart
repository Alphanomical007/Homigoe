import 'package:flutter/material.dart';

import '../../data/services/partner_onboarding_service.dart';
import '../widgets/onboarding_progress_indicator.dart';
import 'document_upload_step.dart';
import 'pending_review_screen.dart';
import 'profile_creation_step.dart';
import 'skill_verification_step.dart';
import 'training_step.dart';
import '../../../../shared/theme/design_tokens.dart';

/// Main onboarding flow with PageView
class PartnerOnboardingFlow extends StatefulWidget {
  const PartnerOnboardingFlow({
    super.key,
    required this.partnerId,
    this.onSubmitted,
  });

  final String partnerId;
  final VoidCallback? onSubmitted;

  @override
  State<PartnerOnboardingFlow> createState() => _PartnerOnboardingFlowState();
}

class _PartnerOnboardingFlowState extends State<PartnerOnboardingFlow> {
  final PageController _pageController = PageController();
  final PartnerOnboardingService _onboardingService = PartnerOnboardingService();
  
  int _currentStep = 0;
  final Map<String, dynamic> _onboardingData = {};

  final List<String> _stepTitles = [
    'Profile',
    'Skills',
    'Documents',
    'Training',
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {


    return Scaffold(
      appBar: AppBar(
        title: Text('Partner Onboarding'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(80),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                child: OnboardingProgressIndicator(
                  currentStep: _currentStep,
                  totalSteps: 4,
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Text(
                  'Step ${_currentStep + 1} of 4: ${_stepTitles[_currentStep]}',
                  style: DesignTokens.caption.copyWith(
                    color: DesignTokens.textHigh,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      body: PageView(
        controller: _pageController,
        physics: const NeverScrollableScrollPhysics(),
        onPageChanged: (index) {
          setState(() {
            _currentStep = index;
          });
        },
        children: [
          ProfileCreationStep(
            onNext: _handleStepComplete,
            initialData: _onboardingData,
          ),
          SkillVerificationStep(
            onNext: _handleStepComplete,
            onBack: _handleStepBack,
            initialData: _onboardingData,
          ),
          DocumentUploadStep(
            onNext: _handleStepComplete,
            onBack: _handleStepBack,
            initialData: _onboardingData,
          ),
          TrainingStep(
            onFinish: _handleFinishOnboarding,
            onBack: _handleStepBack,
            initialData: _onboardingData,
          ),
        ],
      ),
    );
  }

  void _handleStepComplete(Map<String, dynamic> stepData) {
    setState(() {
      _onboardingData.addAll(stepData);
    });

    // Save progress to Firestore
    _saveProgress();

    // Move to next step
    if (_currentStep < 3) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _handleStepBack() {
    if (_currentStep > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  Future<void> _handleFinishOnboarding(Map<String, dynamic> finalStepData) async {
    setState(() {
      _onboardingData.addAll(finalStepData);
    });

    try {
      // Show loading dialog
      if (mounted) {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => const Center(
            child: Card(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 16),
                    Text('Submitting application...'),
                  ],
                ),
              ),
            ),
          ),
        );
      }

      // Submit for approval
      await _onboardingService.submitForApproval(
        partnerId: widget.partnerId,
        onboardingData: _onboardingData,
      );

      widget.onSubmitted?.call();

      if (mounted) {
        // Close loading dialog
        Navigator.pop(context);

        // Navigate to Pending Review screen
        await Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => const PendingReviewScreen(),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        // Close loading dialog
        Navigator.pop(context);
        _showError('Failed to submit application: $e');
      }
    }
  }

  Future<void> _saveProgress() async {
    try {
      await _onboardingService.saveProgress(
        partnerId: widget.partnerId,
        progressData: {
          ..._onboardingData,
          'currentStep': _currentStep,
          'lastUpdated': DateTime.now().toIso8601String(),
        },
      );
    } catch (e) {
      // Silent fail for progress save
      debugPrint('Failed to save progress: $e');
    }
  }

  void _showError(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Theme.of(context).colorScheme.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }
}
