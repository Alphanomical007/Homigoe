import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../shared/theme/app_text_styles.dart';
import '../../../../shared/widgets/buttons/primary_button.dart';
import '../../models/booking_data.dart';

/// Step 1: Schedule selection with calendar and time slots
class ScheduleStep extends StatefulWidget {
  final BookingData bookingData;
  final VoidCallback onNext;
  final Function(BookingData) onUpdate;

  const ScheduleStep({
    super.key,
    required this.bookingData,
    required this.onNext,
    required this.onUpdate,
  });

  @override
  State<ScheduleStep> createState() => _ScheduleStepState();
}

class _ScheduleStepState extends State<ScheduleStep> {
  DateTime? _selectedDay;
  String? _selectedTimeSlot;

  // Generate next 7 days for selection
  late List<DateTime> _availableDays;
  
  // Available time slots
  final List<String> _availableTimeSlots = [
    '9:00 AM - 10:00 AM',
    '10:00 AM - 11:00 AM',
    '11:00 AM - 12:00 PM',
    '2:00 PM - 3:00 PM',
    '3:00 PM - 4:00 PM',
    '4:00 PM - 5:00 PM',
    '5:00 PM - 6:00 PM',
    '6:00 PM - 7:00 PM',
  ];

  @override
  void initState() {
    super.initState();
    _selectedDay = widget.bookingData.selectedDate;
    _selectedTimeSlot = widget.bookingData.selectedTimeSlot;
    
    // Generate next 7 days starting from today
    _availableDays = List.generate(7, (index) {
      return DateTime.now().add(Duration(days: index));
    });
  }

  void _onDaySelected(DateTime selectedDay) {
    setState(() {
      _selectedDay = selectedDay;
      _selectedTimeSlot = null; // Reset time slot when date changes
    });
    _updateBookingData();
  }

  void _onTimeSlotSelected(String timeSlot) {
    setState(() {
      _selectedTimeSlot = timeSlot;
    });
    _updateBookingData();
  }

  void _updateBookingData() {
    final updatedData = widget.bookingData.copyWith(
      selectedDate: _selectedDay,
      selectedTimeSlot: _selectedTimeSlot,
    );
    widget.onUpdate(updatedData);
  }

  bool get _canProceed {
    return _selectedDay != null && _selectedTimeSlot != null;
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Service info
          _buildServiceInfo(),
          
          const SizedBox(height: 32),
          
          // Date selection section
          Text(
            'Select Date',
            style: AppTextStyles.h4.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          
          const SizedBox(height: 16),
          
          // Date selection cards
          SizedBox(
            height: 100,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: _availableDays.length,
              itemBuilder: (context, index) {
                final day = _availableDays[index];
                final isSelected = _selectedDay != null && 
                    day.day == _selectedDay!.day &&
                    day.month == _selectedDay!.month &&
                    day.year == _selectedDay!.year;
                
                return _buildDateCard(day, isSelected);
              },
            ),
          ),
          
          const SizedBox(height: 32),
          
          // Time slots section
          if (_selectedDay != null) ...[
            Text(
              'Available Time Slots',
              style: AppTextStyles.h4.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            
            const SizedBox(height: 16),
            
            // Grid for time slots with proper sizing
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 2.5,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
              ),
              itemCount: _availableTimeSlots.length,
              itemBuilder: (context, index) {
                final timeSlot = _availableTimeSlots[index];
                final isSelected = timeSlot == _selectedTimeSlot;
                
                return GestureDetector(
                  onTap: () => _onTimeSlotSelected(timeSlot),
                  child: Container(
                    decoration: BoxDecoration(
                      color: isSelected ? AppColors.primary : AppColors.surface,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: isSelected ? AppColors.primary : AppColors.border,
                        width: isSelected ? 2 : 1,
                      ),
                    ),
                    child: Center(
                      child: Text(
                        timeSlot,
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: isSelected 
                              ? AppColors.textOnPrimary 
                              : AppColors.textPrimary,
                          fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
          
          const SizedBox(height: 24),
          
          // Continue button
          PrimaryButton(
            text: 'Continue',
            onPressed: _canProceed ? widget.onNext : null,
          ),
          
          const SizedBox(height: 24), // Extra padding for bottom
        ],
      ),
    );
  }

  /// Build individual date selection card
  Widget _buildDateCard(DateTime day, bool isSelected) {
    final dayNames = ['SUN', 'MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT'];
    final monthNames = ['JAN', 'FEB', 'MAR', 'APR', 'MAY', 'JUN',
                        'JUL', 'AUG', 'SEP', 'OCT', 'NOV', 'DEC'];
    
    final isToday = day.day == DateTime.now().day &&
                   day.month == DateTime.now().month &&
                   day.year == DateTime.now().year;
    
    return GestureDetector(
      onTap: () => _onDaySelected(day),
      child: Container(
        width: 80,
        margin: const EdgeInsets.only(right: 12),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.border,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              dayNames[day.weekday % 7],
              style: AppTextStyles.labelSmall.copyWith(
                color: isSelected 
                    ? AppColors.textOnPrimary 
                    : AppColors.textSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${day.day}',
              style: AppTextStyles.h5.copyWith(
                color: isSelected 
                    ? AppColors.textOnPrimary 
                    : AppColors.textPrimary,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              monthNames[day.month - 1],
              style: AppTextStyles.labelSmall.copyWith(
                color: isSelected 
                    ? AppColors.textOnPrimary 
                    : AppColors.textSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
            if (isToday)
              Container(
                margin: const EdgeInsets.only(top: 2),
                width: 4,
                height: 4,
                decoration: BoxDecoration(
                  color: isSelected 
                      ? AppColors.textOnPrimary 
                      : AppColors.primary,
                  shape: BoxShape.circle,
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// Build service information section
  Widget _buildServiceInfo() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF4FC3F7), Color(0xFF29B6F6)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.home_repair_service,
              color: Colors.white,
              size: 28,
            ),
          ),
          
          const SizedBox(width: 16),
          
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.bookingData.serviceName,
                  style: AppTextStyles.h5.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  widget.bookingData.serviceDescription,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          
          Text(
            '₹${widget.bookingData.servicePrice.toStringAsFixed(0)}',
            style: AppTextStyles.h5.copyWith(
              fontWeight: FontWeight.bold,
              color: AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }
}