import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../shared/theme/app_colors.dart';
import '../../../../shared/theme/app_text_styles.dart';
import '../widgets/onboarding_stepper.dart';
import '../widgets/personal_info_step.dart';
import '../widgets/services_selection_step.dart';
import '../widgets/verification_step.dart';
import '../widgets/profile_setup_step.dart';
import '../widgets/completion_step.dart';

/// Multi-step provider onboarding flow
class ProviderOnboardingPage extends ConsumerStatefulWidget {
  const ProviderOnboardingPage({super.key});

  @override
  ConsumerState<ProviderOnboardingPage> createState() => _ProviderOnboardingPageState();
}

class _ProviderOnboardingPageState extends ConsumerState<ProviderOnboardingPage> {
  final PageController _pageController = PageController();
  int _currentStep = 0;
  
  // Onboarding data
  final Map<String, dynamic> _onboardingData = {};

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: _buildAppBar(),
      body: Column(
        children: [
          // Progress stepper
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
          
          const SizedBox(height: 20),
          
          // Page view content
          Expanded(
            child: PageView(
              controller: _pageController,
              physics: const NeverScrollableScrollPhysics(), // Controlled navigation
              onPageChanged: (index) {
                setState(() {
                  _currentStep = index;
                });
              },
              children: [
                PersonalInfoStep(
                  onNext: (data) => _handleStepComplete(data),
                  initialData: _onboardingData,
                ),
                ServicesSelectionStep(
                  onNext: (data) => _handleStepComplete(data),
                  onBack: _handleStepBack,
                  initialData: _onboardingData,
                ),
                VerificationStep(
                  onNext: (data) => _handleStepComplete(data),
                  onBack: _handleStepBack,
                  initialData: _onboardingData,
                ),
                ProfileSetupStep(
                  onNext: (data) => _handleStepComplete(data),
                  onBack: _handleStepBack,
                  initialData: _onboardingData,
                ),
                CompletionStep(
                  onComplete: _handleOnboardingComplete,
                  onBack: _handleStepBack,
                  allData: _onboardingData,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: AppColors.background,
      elevation: 0,
      leading: _currentStep > 0 
          ? IconButton(
              icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
              onPressed: _handleStepBack,
            )
          : IconButton(
              icon: const Icon(Icons.close, color: AppColors.textPrimary),
              onPressed: () => _showExitDialog(),
            ),
      title: Text(
        'Provider Registration',
        style: AppTextStyles.h4.copyWith(
          color: AppColors.textPrimary,
          fontWeight: FontWeight.w600,
        ),
      ),
      centerTitle: true,
    );
  }

  void _handleStepComplete(Map<String, dynamic> stepData) {
    // Merge step data with onboarding data
    _onboardingData.addAll(stepData);
    
    if (_currentStep < 4) {
      _nextStep();
    }
  }

  void _handleStepBack() {
    if (_currentStep > 0) {
      _previousStep();
    }
  }

  void _nextStep() {
    if (_currentStep < 4) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _previousStep() {
    if (_currentStep > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _handleOnboardingComplete() {
    // Save provider data and navigate to main app
    _saveProviderData();
    Navigator.of(context).pushReplacementNamed('/provider-home');
  }

  Future<void> _saveProviderData() async {
    // TODO: Implement saving to Firebase/backend
    debugPrint('Saving provider data: $_onboardingData');
    
    // Show success message
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Welcome to Homigo! Your provider account has been created.',
          style: AppTextStyles.bodyMedium.copyWith(color: Colors.white),
        ),
        backgroundColor: AppColors.success,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  void _showExitDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'Exit Registration?',
          style: AppTextStyles.h4.copyWith(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
        content: Text(
          'Your progress will be lost if you exit now. Are you sure?',
          style: AppTextStyles.bodyMedium.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Continue',
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context); // Close dialog
              Navigator.pop(context); // Exit onboarding
            },
            child: Text(
              'Exit',
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.error,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}