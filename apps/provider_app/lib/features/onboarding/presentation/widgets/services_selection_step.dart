import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../shared/theme/app_text_styles.dart';

/// Services selection step in provider onboarding
class ServicesSelectionStep extends StatefulWidget {
  final Function(Map<String, dynamic>) onNext;
  final VoidCallback onBack;
  final Map<String, dynamic> initialData;

  const ServicesSelectionStep({
    super.key,
    required this.onNext,
    required this.onBack,
    required this.initialData,
  });

  @override
  State<ServicesSelectionStep> createState() => _ServicesSelectionStepState();
}

class _ServicesSelectionStepState extends State<ServicesSelectionStep> {
  final Set<String> _selectedServices = {};
  
  // Available services for providers
  static const List<Map<String, dynamic>> _availableServices = [
    {
      'id': 'house_cleaning',
      'name': 'House Cleaning',
      'description': 'Complete house cleaning services',
      'icon': Icons.cleaning_services,
      'category': 'Cleaning',
    },
    {
      'id': 'deep_cleaning',
      'name': 'Deep Cleaning',
      'description': 'Intensive deep cleaning services',
      'icon': Icons.cleaning_services,
      'category': 'Cleaning',
    },
    {
      'id': 'plumbing_repair',
      'name': 'Plumbing Repair',
      'description': 'Plumbing installation and repair',
      'icon': Icons.plumbing,
      'category': 'Repair',
    },
    {
      'id': 'electrical_work',
      'name': 'Electrical Work',
      'description': 'Electrical installation and repair',
      'icon': Icons.electrical_services,
      'category': 'Repair',
    },
    {
      'id': 'ac_service',
      'name': 'AC Service & Repair',
      'description': 'Air conditioning maintenance and repair',
      'icon': Icons.ac_unit,
      'category': 'Appliance',
    },
    {
      'id': 'painting',
      'name': 'Painting Services',
      'description': 'Interior and exterior painting',
      'icon': Icons.format_paint,
      'category': 'Maintenance',
    },
    {
      'id': 'appliance_repair',
      'name': 'Appliance Repair',
      'description': 'Home appliance repair services',
      'icon': Icons.home_repair_service,
      'category': 'Appliance',
    },
    {
      'id': 'furniture_assembly',
      'name': 'Furniture Assembly',
      'description': 'Furniture assembly and installation',
      'icon': Icons.chair,
      'category': 'Assembly',
    },
    {
      'id': 'gardening',
      'name': 'Gardening Services',
      'description': 'Landscaping and garden maintenance',
      'icon': Icons.grass,
      'category': 'Outdoor',
    },
    {
      'id': 'carpentry',
      'name': 'Carpentry Work',
      'description': 'Custom carpentry and woodwork',
      'icon': Icons.carpenter,
      'category': 'Maintenance',
    },
    {
      'id': 'pest_control',
      'name': 'Pest Control',
      'description': 'Pest control and treatment',
      'icon': Icons.pest_control,
      'category': 'Maintenance',
    },
    {
      'id': 'moving_packing',
      'name': 'Moving & Packing',
      'description': 'Relocation and packing services',
      'icon': Icons.moving,
      'category': 'Moving',
    },
  ];

  @override
  void initState() {
    super.initState();
    // Load previously selected services
    final previousServices = widget.initialData['selectedServices'] as List<String>?;
    if (previousServices != null) {
      _selectedServices.addAll(previousServices);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'What services do you offer?',
            style: AppTextStyles.h3.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Select all services you can provide. You can add more later.',
            style: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          
          const SizedBox(height: 24),
          
          // Selected count indicator
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
            ),
            child: Text(
              '${_selectedServices.length} services selected',
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          
          const SizedBox(height: 24),
          
          // Services grid
          Expanded(
            child: GridView.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 1.2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
              ),
              itemCount: _availableServices.length,
              itemBuilder: (context, index) {
                final service = _availableServices[index];
                return _buildServiceCard(service);
              },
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
                  onPressed: _selectedServices.isNotEmpty ? _handleNext : null,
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
    );
  }

  Widget _buildServiceCard(Map<String, dynamic> service) {
    final isSelected = _selectedServices.contains(service['id']);
    
    return GestureDetector(
      onTap: () {
        setState(() {
          if (isSelected) {
            _selectedServices.remove(service['id']);
          } else {
            _selectedServices.add(service['id']);
          }
        });
      },
      child: Container(
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary.withValues(alpha: 0.1) : AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.border,
            width: isSelected ? 2 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Selection indicator
              if (isSelected)
                Align(
                  alignment: Alignment.topRight,
                  child: Icon(
                    Icons.check_circle,
                    color: AppColors.primary,
                    size: 20,
                  ),
                ),
              
              // Service icon
              Icon(
                service['icon'] as IconData,
                size: 40,
                color: isSelected ? AppColors.primary : AppColors.textSecondary,
              ),
              
              const SizedBox(height: 12),
              
              // Service name
              Text(
                service['name'],
                style: AppTextStyles.bodyMedium.copyWith(
                  color: isSelected ? AppColors.primary : AppColors.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              
              const SizedBox(height: 4),
              
              // Category
              Text(
                service['category'],
                style: AppTextStyles.bodySmall.copyWith(
                  color: AppColors.textSecondary,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _handleNext() {
    if (_selectedServices.isNotEmpty) {
      final data = {
        'selectedServices': _selectedServices.toList(),
      };
      
      widget.onNext(data);
    }
  }
}