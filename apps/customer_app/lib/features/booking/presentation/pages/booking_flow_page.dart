import 'package:flutter/material.dart';
import '../../../../shared/theme/app_colors.dart';
import '../../../../shared/theme/app_text_styles.dart';
import '../widgets/schedule_step.dart';
import '../widgets/address_step.dart';
import '../widgets/confirmation_step.dart';
import '../../models/booking_data.dart';

/// Multi-step booking flow page with Urban Company-inspired design
class BookingFlowPage extends StatefulWidget {
  final String serviceName;
  final String serviceDescription;
  final double servicePrice;

  const BookingFlowPage({
    super.key,
    required this.serviceName,
    required this.serviceDescription,
    required this.servicePrice,
  });

  @override
  State<BookingFlowPage> createState() => _BookingFlowPageState();
}

class _BookingFlowPageState extends State<BookingFlowPage> {
  final PageController _pageController = PageController();
  int _currentStep = 0;
  final int _totalSteps = 3;

  late BookingData _bookingData;

  @override
  void initState() {
    super.initState();
    _bookingData = BookingData(
      serviceName: widget.serviceName,
      serviceDescription: widget.serviceDescription,
      servicePrice: widget.servicePrice,
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  /// Move to the next step
  void _nextStep() {
    if (_currentStep < _totalSteps - 1) {
      setState(() {
        _currentStep++;
      });
      _pageController.animateToPage(
        _currentStep,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  /// Move to the previous step
  void _previousStep() {
    if (_currentStep > 0) {
      setState(() {
        _currentStep--;
      });
      _pageController.animateToPage(
        _currentStep,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  /// Complete the booking process
  void _completeBooking() {
    // TODO: Implement booking submission logic
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Booking Confirmed!'),
        content: Text(
          'Your ${_bookingData.serviceName} booking has been confirmed for ${_bookingData.selectedDate?.toString().split(' ')[0]} at ${_bookingData.selectedTimeSlot}.',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop(); // Close dialog
              Navigator.of(context).pop(); // Go back to home
            },
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: _buildAppBar(),
      body: Column(
        children: [
          // Progress indicator
          _buildProgressIndicator(),
          
          // Main content
          Expanded(
            child: PageView(
              controller: _pageController,
              physics: const NeverScrollableScrollPhysics(), // Disable swiping
              children: [
                ScheduleStep(
                  bookingData: _bookingData,
                  onNext: _nextStep,
                  onUpdate: (data) => setState(() => _bookingData = data),
                ),
                AddressStep(
                  bookingData: _bookingData,
                  onNext: _nextStep,
                  onPrevious: _previousStep,
                  onUpdate: (data) => setState(() => _bookingData = data),
                ),
                ConfirmationStep(
                  bookingData: _bookingData,
                  onPrevious: _previousStep,
                  onConfirm: _completeBooking,
                  onUpdate: (data) => setState(() => _bookingData = data),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Build the app bar
  PreferredSizeWidget _buildAppBar() {
    final stepTitles = ['Schedule', 'Address', 'Confirmation'];
    
    return AppBar(
      backgroundColor: AppColors.surface,
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
        onPressed: () => Navigator.of(context).pop(),
      ),
      title: Text(
        stepTitles[_currentStep],
        style: AppTextStyles.h4.copyWith(
          color: AppColors.textPrimary,
          fontWeight: FontWeight.w600,
        ),
      ),
      centerTitle: true,
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1),
        child: Container(
          height: 1,
          color: AppColors.border,
        ),
      ),
    );
  }

  /// Build the progress indicator
  Widget _buildProgressIndicator() {
    return Container(
      padding: const EdgeInsets.all(24.0),
      color: AppColors.surface,
      child: Column(
        children: [
          // Step labels
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildStepLabel('Schedule', 0),
              _buildStepLabel('Address', 1),
              _buildStepLabel('Confirmation', 2),
            ],
          ),
          
          const SizedBox(height: 16),
          
          // Progress bar
          Row(
            children: [
              for (int i = 0; i < _totalSteps; i++) ...[
                Expanded(
                  child: Container(
                    height: 4,
                    decoration: BoxDecoration(
                      color: i <= _currentStep 
                          ? AppColors.primary 
                          : AppColors.border,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                if (i < _totalSteps - 1) const SizedBox(width: 8),
              ],
            ],
          ),
        ],
      ),
    );
  }

  /// Build individual step label
  Widget _buildStepLabel(String label, int stepIndex) {
    final isActive = stepIndex <= _currentStep;
    final isCurrent = stepIndex == _currentStep;
    
    return Column(
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: isActive ? AppColors.primary : AppColors.background,
            border: Border.all(
              color: isActive ? AppColors.primary : AppColors.border,
              width: 2,
            ),
            shape: BoxShape.circle,
          ),
          child: Center(
            child: isActive && stepIndex < _currentStep
                ? const Icon(
                    Icons.check,
                    color: AppColors.textOnPrimary,
                    size: 16,
                  )
                : Text(
                    '${stepIndex + 1}',
                    style: AppTextStyles.labelMedium.copyWith(
                      color: isActive 
                          ? AppColors.textOnPrimary 
                          : AppColors.textSecondary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: AppTextStyles.bodySmall.copyWith(
            color: isCurrent 
                ? AppColors.textPrimary 
                : AppColors.textSecondary,
            fontWeight: isCurrent ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
      ],
    );
  }
}