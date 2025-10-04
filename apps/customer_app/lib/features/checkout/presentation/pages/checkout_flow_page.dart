import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../widgets/address_selection_step.dart';
import '../widgets/schedule_selection_step.dart';
import '../widgets/final_confirmation_step.dart';
import '../../../profile/domain/models/saved_address.dart';

/// Multi-step checkout flow page
class CheckoutFlowPage extends ConsumerStatefulWidget {
  const CheckoutFlowPage({super.key});

  @override
  ConsumerState<CheckoutFlowPage> createState() => _CheckoutFlowPageState();
}

class _CheckoutFlowPageState extends ConsumerState<CheckoutFlowPage> {
  int _currentStep = 0;
  
  // Step selections
  SavedAddress? _selectedAddress;
  DateTime? _selectedDate;
  TimeSlot? _selectedTimeSlot;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Checkout'),
        centerTitle: true,
      ),
      body: Stepper(
        currentStep: _currentStep,
        type: StepperType.horizontal,
        onStepContinue: _onStepContinue,
        onStepCancel: _onStepCancel,
        controlsBuilder: (context, details) {
          return Padding(
            padding: const EdgeInsets.only(top: 24),
            child: Row(
              children: [
                if (details.stepIndex > 0)
                  Expanded(
                    child: OutlinedButton(
                      onPressed: details.onStepCancel,
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      child: const Text('Back'),
                    ),
                  ),
                if (details.stepIndex > 0) const SizedBox(width: 12),
                Expanded(
                  flex: details.stepIndex == 0 ? 1 : 1,
                  child: FilledButton(
                    onPressed: details.onStepContinue,
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: Text(
                      details.stepIndex == 2 ? 'Proceed to Pay' : 'Continue',
                    ),
                  ),
                ),
              ],
            ),
          );
        },
        steps: [
          Step(
            title: const Text('Address'),
            isActive: _currentStep >= 0,
            state: _getStepState(0),
            content: AddressSelectionStep(
              selectedAddress: _selectedAddress,
              onAddressSelected: (address) {
                setState(() {
                  _selectedAddress = address;
                });
              },
            ),
          ),
          Step(
            title: const Text('Schedule'),
            isActive: _currentStep >= 1,
            state: _getStepState(1),
            content: ScheduleSelectionStep(
              selectedDate: _selectedDate,
              selectedTimeSlot: _selectedTimeSlot,
              onDateSelected: (date) {
                setState(() {
                  _selectedDate = date;
                  // Reset time slot when date changes
                  _selectedTimeSlot = null;
                });
              },
              onTimeSlotSelected: (timeSlot) {
                setState(() {
                  _selectedTimeSlot = timeSlot;
                });
              },
            ),
          ),
          Step(
            title: const Text('Confirm'),
            isActive: _currentStep >= 2,
            state: _getStepState(2),
            content: FinalConfirmationStep(
              selectedAddress: _selectedAddress,
              selectedDate: _selectedDate,
              selectedTimeSlot: _selectedTimeSlot,
              onConfirm: _onConfirmBooking,
            ),
          ),
        ],
      ),
    );
  }

  StepState _getStepState(int stepIndex) {
    if (stepIndex < _currentStep) {
      return StepState.complete;
    } else if (stepIndex == _currentStep) {
      return StepState.editing;
    } else {
      return StepState.indexed;
    }
  }

  void _onStepContinue() {
    if (_validateCurrentStep()) {
      if (_currentStep < 2) {
        setState(() {
          _currentStep += 1;
        });
      } else {
        // Last step - proceed to payment
        _onConfirmBooking();
      }
    }
  }

  void _onStepCancel() {
    if (_currentStep > 0) {
      setState(() {
        _currentStep -= 1;
      });
    }
  }

  bool _validateCurrentStep() {
    switch (_currentStep) {
      case 0:
        // Address step validation
        if (_selectedAddress == null) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Please select a delivery address'),
              behavior: SnackBarBehavior.floating,
            ),
          );
          return false;
        }
        return true;
      case 1:
        // Schedule step validation
        if (_selectedDate == null) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Please select a date'),
              behavior: SnackBarBehavior.floating,
            ),
          );
          return false;
        }
        if (_selectedTimeSlot == null) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Please select a time slot'),
              behavior: SnackBarBehavior.floating,
            ),
          );
          return false;
        }
        return true;
      case 2:
        // Final confirmation - all validations should already pass
        return true;
      default:
        return false;
    }
  }

  void _onConfirmBooking() {
    // TODO: Create booking in Firestore
    // TODO: Navigate to payment screen
    
    // For now, show success message
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Booking confirmed! Proceeding to payment...'),
        behavior: SnackBarBehavior.floating,
      ),
    );
    
    // Navigate back after a delay (replace with payment screen navigation)
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        Navigator.of(context).popUntil((route) => route.isFirst);
      }
    });
  }
}

/// Time slot model for scheduling
class TimeSlot {
  final String id;
  final String label;
  final String startTime;
  final String endTime;
  final bool isAvailable;

  const TimeSlot({
    required this.id,
    required this.label,
    required this.startTime,
    required this.endTime,
    this.isAvailable = true,
  });
}
