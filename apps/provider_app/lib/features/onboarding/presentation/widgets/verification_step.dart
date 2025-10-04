import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../shared/theme/app_text_styles.dart';

/// Verification step in provider onboarding
class VerificationStep extends StatefulWidget {
  final Function(Map<String, dynamic>) onNext;
  final VoidCallback onBack;
  final Map<String, dynamic> initialData;

  const VerificationStep({
    super.key,
    required this.onNext,
    required this.onBack,
    required this.initialData,
  });

  @override
  State<VerificationStep> createState() => _VerificationStepState();
}

class _VerificationStepState extends State<VerificationStep> {
  final Map<String, bool> _verificationItems = {
    'identity': false,
    'address': false,
    'background': false,
    'insurance': false,
  };

  final Map<String, String> _uploadedDocuments = {};

  @override
  void initState() {
    super.initState();
    // Load previous verification state
    final previousVerification = widget.initialData['verification'] as Map<String, bool>?;
    if (previousVerification != null) {
      _verificationItems.addAll(previousVerification);
    }
    
    final previousDocuments = widget.initialData['documents'] as Map<String, String>?;
    if (previousDocuments != null) {
      _uploadedDocuments.addAll(previousDocuments);
    }
  }

  @override
  Widget build(BuildContext context) {
    final allVerified = _verificationItems.values.every((verified) => verified);
    
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Verification Required',
            style: AppTextStyles.h3.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Help customers trust you by completing these verification steps.',
            style: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          
          const SizedBox(height: 32),
          
          // Verification progress
          _buildProgressIndicator(),
          
          const SizedBox(height: 32),
          
          // Verification items
          Expanded(
            child: ListView(
              children: [
                _buildVerificationItem(
                  key: 'identity',
                  title: 'Identity Verification',
                  description: 'Upload a government-issued photo ID',
                  icon: Icons.badge,
                  isRequired: true,
                ),
                
                const SizedBox(height: 16),
                
                _buildVerificationItem(
                  key: 'address',
                  title: 'Address Verification',
                  description: 'Upload a utility bill or bank statement',
                  icon: Icons.location_on,
                  isRequired: true,
                ),
                
                const SizedBox(height: 16),
                
                _buildVerificationItem(
                  key: 'background',
                  title: 'Background Check',
                  description: 'Complete background verification process',
                  icon: Icons.verified_user,
                  isRequired: true,
                ),
                
                const SizedBox(height: 16),
                
                _buildVerificationItem(
                  key: 'insurance',
                  title: 'Insurance Coverage',
                  description: 'Provide proof of liability insurance',
                  icon: Icons.security,
                  isRequired: false,
                ),
                
                const SizedBox(height: 24),
                
                // Information card
                _buildInfoCard(),
              ],
            ),
          ),
          
          const SizedBox(height: 24),
          
          // Navigation buttons
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: widget.onBack,
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: AppColors.border),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    'Back',
                    style: AppTextStyles.h5.copyWith(
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: ElevatedButton(
                  onPressed: _handleNext,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    allVerified ? 'Continue' : 'Skip for Now',
                    style: AppTextStyles.h5.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildProgressIndicator() {
    final completedCount = _verificationItems.values.where((verified) => verified).length;
    final totalCount = _verificationItems.length;
    final progress = completedCount / totalCount;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Verification Progress',
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              '$completedCount/$totalCount completed',
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        LinearProgressIndicator(
          value: progress,
          backgroundColor: AppColors.greyLight,
          valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
          borderRadius: BorderRadius.circular(4),
        ),
      ],
    );
  }

  Widget _buildVerificationItem({
    required String key,
    required String title,
    required String description,
    required IconData icon,
    required bool isRequired,
  }) {
    final isVerified = _verificationItems[key] ?? false;
    final hasDocument = _uploadedDocuments.containsKey(key);
    
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isVerified ? AppColors.success : AppColors.border,
          width: isVerified ? 2 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: isVerified 
                      ? AppColors.success.withValues(alpha: 0.1)
                      : AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  isVerified ? Icons.check_circle : icon,
                  color: isVerified ? AppColors.success : AppColors.primary,
                  size: 24,
                ),
              ),
              
              const SizedBox(width: 16),
              
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            title,
                            style: AppTextStyles.h5.copyWith(
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        if (isRequired)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppColors.error.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              'Required',
                              style: AppTextStyles.bodySmall.copyWith(
                                color: AppColors.error,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                      ],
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
          ),
          
          const SizedBox(height: 16),
          
          // Action button
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: () => _handleVerificationAction(key),
              style: OutlinedButton.styleFrom(
                side: BorderSide(
                  color: isVerified ? AppColors.success : AppColors.primary,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: Text(
                isVerified 
                    ? 'Verified ✓' 
                    : hasDocument 
                        ? 'Review Document' 
                        : 'Upload Document',
                style: AppTextStyles.bodyMedium.copyWith(
                  color: isVerified ? AppColors.success : AppColors.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.info.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.info.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.info_outline,
                color: AppColors.info,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                'Verification Benefits',
                style: AppTextStyles.bodyMedium.copyWith(
                  color: AppColors.info,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            '• Increase customer trust and booking rates\n'
            '• Access to higher-paying jobs\n'
            '• Priority in search results\n'
            '• Reduced insurance requirements',
            style: AppTextStyles.bodySmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  void _handleVerificationAction(String key) {
    // Simulate document upload/verification process
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Upload Document'),
        content: Text('In a real app, this would open a document picker or camera.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() {
                _verificationItems[key] = true;
                _uploadedDocuments[key] = 'document_${key}_${DateTime.now().millisecondsSinceEpoch}';
              });
            },
            child: Text('Upload'),
          ),
        ],
      ),
    );
  }

  void _handleNext() {
    final data = {
      'verification': Map<String, bool>.from(_verificationItems),
      'documents': Map<String, String>.from(_uploadedDocuments),
    };
    
    widget.onNext(data);
  }
}