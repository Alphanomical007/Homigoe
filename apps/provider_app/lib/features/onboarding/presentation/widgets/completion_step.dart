import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../shared/theme/app_text_styles.dart';
import '../../domain/models/provider_onboarding.dart';

/// Completion step in provider onboarding
class CompletionStep extends StatelessWidget {
  const CompletionStep({
    super.key,
    required this.status,
    required this.isSubmitting,
    required this.onComplete,
    required this.onBack,
    required this.allData,
  });

  final ProviderOnboardingStatus status;
  final bool isSubmitting;
  final VoidCallback onComplete;
  final VoidCallback onBack;
  final Map<String, dynamic> allData;

  @override
  Widget build(BuildContext context) {
    final ProviderReviewState reviewState = status.state;
    final bool awaitingReview = reviewState == ProviderReviewState.submitted;
    final bool needsChanges = reviewState == ProviderReviewState.needsChanges;
    final bool isApproved = status.isApproved;

    String primaryLabel;
    if (isApproved) {
      primaryLabel = 'Enter Dashboard';
    } else if (awaitingReview) {
      primaryLabel = 'Return Later';
    } else if (needsChanges) {
      primaryLabel = isSubmitting ? 'Resubmitting…' : 'Resubmit Application';
    } else {
      primaryLabel = isSubmitting ? 'Submitting…' : 'Submit Application';
    }

    final bool isPrimaryEnabled = !isSubmitting;

    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      color: AppColors.success.withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.check_circle,
                      size: 80,
                      color: AppColors.success,
                    ),
                  ),
                  const SizedBox(height: 32),
                  Text(
                    isApproved
                        ? 'You\'re approved!'
                        : 'Welcome to Homigo!',
                    style: AppTextStyles.h2.copyWith(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    awaitingReview
                        ? 'Thanks for submitting your details. Our team is reviewing your application and will notify you once it\'s approved.'
                        : needsChanges
                            ? 'We spotted a few items that need updates before we can proceed. Review the admin notes and resubmit when ready.'
                            : isApproved
                                ? 'Great news! Your provider profile is live. Jump into the dashboard to start accepting jobs.'
                                : 'Complete this final review and send your application. We\'ll review your information and notify you once approved.',
                    style: AppTextStyles.bodyLarge.copyWith(
                      color: AppColors.textSecondary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 40),
                  _buildWhatNextSection(awaitingReview: awaitingReview, isApproved: isApproved),
                  const SizedBox(height: 32),
                  _buildTipsSection(needsChanges: needsChanges),
                  const SizedBox(height: 32),
                  _buildApplicationSummary(),
                ],
              ),
            ),
          ),
          Column(
            children: [
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: isPrimaryEnabled ? onComplete : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    primaryLabel,
                    style: AppTextStyles.h5.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: awaitingReview ? null : onBack,
                child: Text(
                  awaitingReview ? 'Awaiting review' : 'Back to Edit',
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: awaitingReview ? AppColors.textSecondary.withValues(alpha: 0.6) : AppColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildWhatNextSection({required bool awaitingReview, required bool isApproved}) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.schedule,
                color: AppColors.primary,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                'What\'s Next?',
                style: AppTextStyles.h5.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildNextStep(
            Icons.fact_check,
            'Application Review',
            awaitingReview
                ? 'We\'re reviewing your documents right now. Most reviews finish within 2–3 business days.'
                : 'Submit your full profile and our team will review everything within 2–3 business days.',
            isActive: awaitingReview,
          ),
          const SizedBox(height: 16),
          _buildNextStep(
            Icons.notifications_active,
            'Approval Notification',
            'You\'ll receive an email and app notification as soon as your profile status changes.',
            isActive: isApproved,
          ),
          const SizedBox(height: 16),
          _buildNextStep(
            Icons.star,
            'Start Earning',
            isApproved
                ? 'Open the dashboard to accept your first booking and start earning today.'
                : 'Once approved you can start accepting bookings immediately from your dashboard.',
          ),
        ],
      ),
    );
  }

  Widget _buildNextStep(IconData icon, String title, String description, {bool isActive = false}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            color: isActive ? AppColors.primary : AppColors.greyLight,
            shape: BoxShape.circle,
          ),
          child: Icon(
            icon,
            size: 14,
            color: isActive ? Colors.white : AppColors.textSecondary,
          ),
        ),
        
        const SizedBox(width: 12),
        
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppTextStyles.bodyMedium.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                description,
                style: AppTextStyles.bodySmall.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTipsSection({required bool needsChanges}) {
    final List<String> tips = <String>[
      'Complete your profile with high-quality photos.',
      'Respond quickly to customer inquiries.',
      'Maintain a professional and friendly attitude.',
      'Deliver quality work on time, every time.',
    ];

    if (needsChanges) {
      tips.insert(0, 'Review the admin feedback and update any requested fields before resubmitting.');
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.warning.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.warning.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.lightbulb_outline,
                color: AppColors.warning,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                'Tips for Success',
                style: AppTextStyles.h5.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          for (final String tip in tips) _buildTip(tip),
        ],
      ),
    );
  }

  Widget _buildTip(String tip) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 4,
            height: 4,
            margin: const EdgeInsets.only(top: 8, right: 12),
            decoration: BoxDecoration(
              color: AppColors.warning,
              shape: BoxShape.circle,
            ),
          ),
          Expanded(
            child: Text(
              tip,
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildApplicationSummary() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Application Summary',
            style: AppTextStyles.h5.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
          
          const SizedBox(height: 16),
          
          _buildSummaryItem('Name', allData['name'] ?? ''),
          _buildSummaryItem('Email', allData['email'] ?? ''),
          _buildSummaryItem('Phone', allData['phone'] ?? ''),
          _buildSummaryItem('Services', _getSelectedServices()),
          _buildSummaryItem('Experience', '${allData['experienceYears'] ?? 0} years'),
          _buildSummaryItem('Starting Rate', '\$${allData['hourlyRate']?.toStringAsFixed(2) ?? '0.00'}/hour'),
          
          const SizedBox(height: 16),
          
          Row(
            children: [
              Icon(
                Icons.info_outline,
                color: AppColors.primary,
                size: 16,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'You can update this information in your profile after approval.',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryItem(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              '$label:',
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _getSelectedServices() {
    final services = allData['selectedServices'] as List<String>? ?? [];
    if (services.isEmpty) return 'None selected';
    if (services.length == 1) return services.first;
    if (services.length <= 3) return services.join(', ');
    return '${services.take(2).join(', ')}, +${services.length - 2} more';
  }
}