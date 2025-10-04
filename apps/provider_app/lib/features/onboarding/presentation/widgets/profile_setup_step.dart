import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../shared/theme/app_text_styles.dart';

/// Profile setup step in provider onboarding
class ProfileSetupStep extends StatefulWidget {
  final Function(Map<String, dynamic>) onNext;
  final VoidCallback onBack;
  final Map<String, dynamic> initialData;

  const ProfileSetupStep({
    super.key,
    required this.onNext,
    required this.onBack,
    required this.initialData,
  });

  @override
  State<ProfileSetupStep> createState() => _ProfileSetupStepState();
}

class _ProfileSetupStepState extends State<ProfileSetupStep> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _bioController;
  late final TextEditingController _experienceController;
  late final TextEditingController _hourlyRateController;

  String _profileImageUrl = '';
  int _experienceYears = 0;
  final List<String> _workSamples = [];

  @override
  void initState() {
    super.initState();
    _bioController = TextEditingController(text: widget.initialData['bio'] ?? '');
    _experienceController = TextEditingController(text: widget.initialData['experienceDescription'] ?? '');
    _hourlyRateController = TextEditingController(text: widget.initialData['hourlyRate']?.toString() ?? '');
    _experienceYears = widget.initialData['experienceYears'] ?? 0;
    _profileImageUrl = widget.initialData['profileImage'] ?? '';
    
    final samples = widget.initialData['workSamples'] as List<String>?;
    if (samples != null) {
      _workSamples.addAll(samples);
    }
  }

  @override
  void dispose() {
    _bioController.dispose();
    _experienceController.dispose();
    _hourlyRateController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Create Your Profile',
              style: AppTextStyles.h3.copyWith(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Help customers choose you with a compelling profile.',
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            
            const SizedBox(height: 32),
            
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Profile image section
                    _buildProfileImageSection(),
                    
                    const SizedBox(height: 32),
                    
                    // Bio section
                    _buildTextField(
                      controller: _bioController,
                      label: 'Professional Bio',
                      hint: 'Tell customers about yourself, your experience, and what makes you special...',
                      maxLines: 4,
                      validator: (value) {
                        if (value?.isEmpty ?? true) {
                          return 'Please write a brief bio';
                        }
                        if (value!.length < 50) {
                          return 'Please write at least 50 characters';
                        }
                        return null;
                      },
                    ),
                    
                    const SizedBox(height: 24),
                    
                    // Experience section
                    _buildExperienceSection(),
                    
                    const SizedBox(height: 24),
                    
                    // Hourly rate
                    _buildTextField(
                      controller: _hourlyRateController,
                      label: 'Starting Hourly Rate (USD)',
                      hint: '25.00',
                      keyboardType: TextInputType.numberWithOptions(decimal: true),
                      prefix: '\$',
                      validator: (value) {
                        if (value?.isEmpty ?? true) {
                          return 'Please set your hourly rate';
                        }
                        final rate = double.tryParse(value!);
                        if (rate == null || rate <= 0) {
                          return 'Please enter a valid rate';
                        }
                        if (rate < 10) {
                          return 'Minimum rate is \$10/hour';
                        }
                        return null;
                      },
                    ),
                    
                    const SizedBox(height: 24),
                    
                    // Work samples section
                    _buildWorkSamplesSection(),
                    
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
            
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
                      'Continue',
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
      ),
    );
  }

  Widget _buildProfileImageSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Profile Photo',
          style: AppTextStyles.bodyMedium.copyWith(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 16),
        
        Row(
          children: [
            // Profile image preview
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: AppColors.greyLight,
                borderRadius: BorderRadius.circular(40),
                border: Border.all(color: AppColors.border, width: 2),
              ),
              child: _profileImageUrl.isNotEmpty
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(38),
                      child: Icon(
                        Icons.person,
                        size: 40,
                        color: AppColors.textSecondary,
                      ),
                    )
                  : Icon(
                      Icons.add_a_photo,
                      size: 32,
                      color: AppColors.textSecondary,
                    ),
            ),
            
            const SizedBox(width: 20),
            
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  OutlinedButton.icon(
                    onPressed: _handleImageUpload,
                    icon: Icon(Icons.camera_alt, size: 16),
                    label: Text('Upload Photo'),
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: AppColors.primary),
                      foregroundColor: AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'A professional photo increases trust',
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildExperienceSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Experience',
          style: AppTextStyles.bodyMedium.copyWith(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 16),
        
        // Experience years slider
        Row(
          children: [
            Text(
              'Years of experience: ',
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            Text(
              '$_experienceYears',
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        
        Slider(
          value: _experienceYears.toDouble(),
          min: 0,
          max: 20,
          divisions: 20,
          activeColor: AppColors.primary,
          onChanged: (value) {
            setState(() {
              _experienceYears = value.toInt();
            });
          },
        ),
        
        const SizedBox(height: 16),
        
        // Experience description
        _buildTextField(
          controller: _experienceController,
          label: 'Experience Description',
          hint: 'Describe your relevant experience, certifications, and notable projects...',
          maxLines: 3,
        ),
      ],
    );
  }

  Widget _buildWorkSamplesSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Work Samples',
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
            TextButton.icon(
              onPressed: _addWorkSample,
              icon: Icon(Icons.add, size: 16),
              label: Text('Add Sample'),
              style: TextButton.styleFrom(
                foregroundColor: AppColors.primary,
              ),
            ),
          ],
        ),
        
        const SizedBox(height: 8),
        
        Text(
          'Showcase your best work to attract more customers',
          style: AppTextStyles.bodySmall.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
        
        const SizedBox(height: 16),
        
        // Work samples grid
        if (_workSamples.isNotEmpty)
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
            ),
            itemCount: _workSamples.length,
            itemBuilder: (context, index) {
              return Container(
                decoration: BoxDecoration(
                  color: AppColors.greyLight,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.border),
                ),
                child: Stack(
                  children: [
                    Center(
                      child: Icon(
                        Icons.image,
                        color: AppColors.textSecondary,
                        size: 32,
                      ),
                    ),
                    Positioned(
                      top: 4,
                      right: 4,
                      child: GestureDetector(
                        onTap: () => _removeWorkSample(index),
                        child: Container(
                          width: 20,
                          height: 20,
                          decoration: BoxDecoration(
                            color: AppColors.error,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.close,
                            color: Colors.white,
                            size: 12,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          )
        else
          Container(
            height: 120,
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.border, style: BorderStyle.solid),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.add_photo_alternate_outlined,
                    size: 32,
                    color: AppColors.textSecondary,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Add work samples',
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    String? Function(String?)? validator,
    TextInputType? keyboardType,
    int maxLines = 1,
    String? prefix,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTextStyles.bodyMedium.copyWith(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          maxLines: maxLines,
          validator: validator,
          decoration: InputDecoration(
            hintText: hint,
            prefixText: prefix,
            hintStyle: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.textSecondary.withValues(alpha: 0.6),
            ),
            filled: true,
            fillColor: AppColors.surface,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: AppColors.border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: AppColors.border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: AppColors.primary, width: 2),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: AppColors.error),
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          ),
        ),
      ],
    );
  }

  void _handleImageUpload() {
    // Simulate image upload
    setState(() {
      _profileImageUrl = 'profile_image_${DateTime.now().millisecondsSinceEpoch}';
    });
    
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Profile photo uploaded successfully')),
    );
  }

  void _addWorkSample() {
    if (_workSamples.length < 6) {
      setState(() {
        _workSamples.add('work_sample_${DateTime.now().millisecondsSinceEpoch}');
      });
    }
  }

  void _removeWorkSample(int index) {
    setState(() {
      _workSamples.removeAt(index);
    });
  }

  void _handleNext() {
    if (_formKey.currentState?.validate() ?? false) {
      final data = {
        'bio': _bioController.text.trim(),
        'experienceDescription': _experienceController.text.trim(),
        'experienceYears': _experienceYears,
        'hourlyRate': double.tryParse(_hourlyRateController.text) ?? 0.0,
        'profileImage': _profileImageUrl,
        'workSamples': List<String>.from(_workSamples),
      };
      
      widget.onNext(data);
    }
  }
}