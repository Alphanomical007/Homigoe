import 'package:flutter/material.dart';
import '../../../../shared/theme/design_tokens.dart';
import '../../../../shared/widgets/buttons/primary_button.dart';
import '../../models/booking_data.dart';

/// Step 3: Confirmation with booking summary and instructions
class ConfirmationStep extends StatefulWidget {
  final BookingData bookingData;
  final VoidCallback onPrevious;
  final VoidCallback onConfirm;
  final Function(BookingData) onUpdate;

  const ConfirmationStep({
    super.key,
    required this.bookingData,
    required this.onPrevious,
    required this.onConfirm,
    required this.onUpdate,
  });

  @override
  State<ConfirmationStep> createState() => _ConfirmationStepState();
}

class _ConfirmationStepState extends State<ConfirmationStep> {
  final TextEditingController _instructionsController = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.bookingData.instructions != null) {
      _instructionsController.text = widget.bookingData.instructions!;
    }
  }

  @override
  void dispose() {
    _instructionsController.dispose();
    super.dispose();
  }

  void _onInstructionsChanged(String instructions) {
    final updatedData = widget.bookingData.copyWith(
      instructions: instructions,
    );
    widget.onUpdate(updatedData);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Booking Summary',
                style: DesignTokens.headlineMedium.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              
              const SizedBox(height: 8),
              
              Text(
                'Please review your booking details',
                style: DesignTokens.bodyMedium.copyWith(
                  color: DesignTokens.textMuted,
                ),
              ),
            ],
          ),
        ),
        
        const SizedBox(height: 24),
        
        // Scrollable content
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Service details card
                _buildServiceDetailsCard(),
                
                const SizedBox(height: 20),
                
                // Schedule details card
                _buildScheduleDetailsCard(),
                
                const SizedBox(height: 20),
                
                // Address details card
                _buildAddressDetailsCard(),
                
                const SizedBox(height: 20),
                
                // Instructions field
                _buildInstructionsField(),
                
                const SizedBox(height: 20),
                
                // Price breakdown card
                _buildPriceBreakdownCard(),
                
                const SizedBox(height: 24), // Extra padding for bottom
              ],
            ),
          ),
        ),
        
        // Fixed bottom navigation
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: DesignTokens.surface,
            border: Border(
              top: BorderSide(
                color: DesignTokens.borderSubtle,
                width: 1,
              ),
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: widget.onPrevious,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: DesignTokens.textHigh,
                    side: BorderSide(color: DesignTokens.borderSubtle),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    'Back',
                    style: DesignTokens.labelLarge,
                  ),
                ),
                ),
              
              const SizedBox(width: 16),
              
              Expanded(
                flex: 2,
                child: PrimaryButton(
                  text: 'Confirm Booking',
                  onPressed: widget.onConfirm,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// Build service details card
  Widget _buildServiceDetailsCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: DesignTokens.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: DesignTokens.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.home_repair_service,
                color: DesignTokens.primary,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                'Service Details',
                style: DesignTokens.headlineSmall.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 16),
          
          Row(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF4FC3F7), Color(0xFF29B6F6)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.ac_unit,
                  color: Colors.white,
                  size: 24,
                ),
              ),
              
              const SizedBox(width: 16),
              
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.bookingData.serviceName,
                      style: DesignTokens.bodyLarge.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      widget.bookingData.serviceDescription,
                      style: DesignTokens.bodySmall.copyWith(
                        color: DesignTokens.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Build schedule details card
  Widget _buildScheduleDetailsCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: DesignTokens.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: DesignTokens.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.schedule,
                color: DesignTokens.primary,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                'Schedule',
                style: DesignTokens.headlineSmall.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 16),
          
          Row(
            children: [
              Expanded(
                child: _buildInfoItem(
                  icon: Icons.calendar_today,
                  label: 'Date',
                  value: widget.bookingData.formattedDate,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildInfoItem(
                  icon: Icons.access_time,
                  label: 'Time',
                  value: widget.bookingData.formattedTimeSlot,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Build address details card
  Widget _buildAddressDetailsCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: DesignTokens.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: DesignTokens.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.location_on,
                color: DesignTokens.primary,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                'Service Address',
                style: DesignTokens.headlineSmall.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 16),
          
          Text(
            widget.bookingData.selectedAddress ?? 'No address selected',
            style: DesignTokens.bodyMedium,
          ),
        ],
      ),
    );
  }

  /// Build instructions field
  Widget _buildInstructionsField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Additional Instructions',
          style: DesignTokens.headlineSmall.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        
        const SizedBox(height: 12),
        
        Container(
          decoration: BoxDecoration(
            color: DesignTokens.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: DesignTokens.borderSubtle),
          ),
          child: TextField(
            controller: _instructionsController,
            onChanged: _onInstructionsChanged,
            maxLines: 4,
            decoration: InputDecoration(
              hintText: 'Add any special instructions or problem details...',
              hintStyle: DesignTokens.bodyMedium.copyWith(
                color: DesignTokens.textMuted,
                ),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.all(16),
            ),
            style: DesignTokens.bodyMedium,
          ),
        ),
      ],
    );
  }

  /// Build price breakdown card
  Widget _buildPriceBreakdownCard() {
    final servicePrice = widget.bookingData.servicePrice;
    const serviceFee = 50.0; // Example service fee
    final total = servicePrice + serviceFee;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: DesignTokens.primary.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: DesignTokens.primary),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.receipt_long,
                color: DesignTokens.primary,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                'Price Breakdown',
                style: DesignTokens.headlineSmall.copyWith(
                  fontWeight: FontWeight.w600,
                  color: DesignTokens.primary,
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 16),
          
          _buildPriceRow('Service Charge', '₹${servicePrice.toStringAsFixed(0)}'),
          _buildPriceRow('Service Fee', '₹${serviceFee.toStringAsFixed(0)}'),
          
          const SizedBox(height: 12),
          
          Divider(color: DesignTokens.primary.withValues(alpha: 0.3)),
          
          const SizedBox(height: 8),
          
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Total Amount',
                style: DesignTokens.headlineSmall.copyWith(
                  fontWeight: FontWeight.bold,
                  color: DesignTokens.primary,
                ),
              ),
              Text(
                '₹${total.toStringAsFixed(0)}',
                style: DesignTokens.headlineMedium.copyWith(
                  fontWeight: FontWeight.bold,
                  color: DesignTokens.primary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Build individual info item
  Widget _buildInfoItem({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              icon,
              size: 16,
              color: DesignTokens.textMuted,
            ),
            const SizedBox(width: 4),
            Text(
              label,
              style: DesignTokens.labelSmall.copyWith(
                color: DesignTokens.textMuted,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: DesignTokens.bodyMedium.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  /// Build individual price row
  Widget _buildPriceRow(String label, String amount) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: DesignTokens.bodyMedium,
          ),
          Text(
            amount,
            style: DesignTokens.bodyMedium.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}