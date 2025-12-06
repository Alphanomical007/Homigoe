import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:customer_app/features/checkout/domain/models/checkout_models.dart';
import 'package:customer_app/features/bookings/data/booking_repository.dart';
import 'package:customer_app/shared/theme/design_tokens.dart';
import 'package:customer_app/shared/widgets/buttons/primary_button.dart';
import 'package:customer_app/shared/widgets/buttons/secondary_button.dart';

/// Checkout step enum
enum CheckoutStep { address, dateTime, addOns, promo, payment, confirmation }

/// Unified multi-step checkout flow
class CheckoutPage extends ConsumerStatefulWidget {
  final List<CheckoutItem> items;
  final VoidCallback? onCheckoutComplete;
  final Future<CheckoutResult> Function({
    required List<CheckoutItem> items,
    required String address,
    required DateTime scheduledDate,
    required String timeSlot,
  })? onPlaceOrder;

  const CheckoutPage({
    super.key,
    required this.items,
    this.onCheckoutComplete,
    this.onPlaceOrder,
  });

  @override
  ConsumerState<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends ConsumerState<CheckoutPage> {
  CheckoutStep _currentStep = CheckoutStep.address;
  String? _selectedAddress;
  String? _selectedTime;
  String? _promoCode;
  String? _selectedPaymentMethod;
  final List<String> _selectedAddOns = [];
  bool _isProcessing = false;

  final List<Map<String, String>> _addresses = [
    {
      'id': 'home',
      'label': 'Home',
      'address': '123 Main St, City, State 12345',
    },
    {
      'id': 'work',
      'label': 'Work',
      'address': '456 Business Ave, City, State 12345',
    },
  ];

  final List<String> _timeSlots = [
    '09:00 AM',
    '10:00 AM',
    '11:00 AM',
    '02:00 PM',
    '03:00 PM',
    '04:00 PM',
  ];

  final List<Map<String, String>> _addOns = [
    {'id': 'addon1', 'name': 'Extra Cleaning', 'price': '199'},
    {'id': 'addon2', 'name': 'Premium Service', 'price': '299'},
    {'id': 'addon3', 'name': 'Eco-Friendly Products', 'price': '99'},
  ];

  final List<Map<String, String>> _paymentMethods = [
    {'id': 'upi', 'label': 'UPI', 'icon': '📱'},
    {'id': 'card', 'label': 'Credit/Debit Card', 'icon': '💳'},
    {'id': 'wallet', 'label': 'Wallet', 'icon': '👛'},
    {'id': 'gpay', 'label': 'Google Pay', 'icon': '🔵'},
  ];

  double get _subtotal {
    double total = widget.items.fold(0, (sum, item) => sum + item.subtotal);
    total += _selectedAddOns.fold(0, (sum, addonId) {
      final addon = _addOns.firstWhere((a) => a['id'] == addonId);
      return sum + (double.tryParse(addon['price'] ?? '0') ?? 0);
    });
    return total;
  }

  double get _gst => _subtotal * 0.18;
  double get _platformFee => 49.0;
  double get _discount => _promoCode != null ? _subtotal * 0.1 : 0;
  double get _total => _subtotal + _gst + _platformFee - _discount;

  String? _getPaymentMethodLabel(String? methodId) {
    if (methodId == null) return null;
    for (final method in _paymentMethods) {
      if (method['id'] == methodId) {
        return method['label'];
      }
    }
    return null;
  }

  DateTime _parseScheduledDate(DateTime baseDate, String? timeSlot) {
    if (timeSlot == null) return baseDate;

    try {
      final parts = timeSlot.split(' '); // ["09:00", "AM"]
      if (parts.length != 2) return baseDate;

      final timeParts = parts[0].split(':');
      if (timeParts.length != 2) return baseDate;

      int hour = int.parse(timeParts[0]);
      final int minute = int.parse(timeParts[1]);
      final bool isPM = parts[1] == 'PM';

      if (isPM && hour != 12) {
        hour += 12;
      } else if (!isPM && hour == 12) {
        hour = 0;
      }

      return DateTime(
        baseDate.year,
        baseDate.month,
        baseDate.day,
        hour,
        minute,
      );
    } catch (e) {
      debugPrint('Error parsing time slot: $e');
      return baseDate;
    }
  }

  Future<void> _nextStep() async {
    if (_currentStep == CheckoutStep.confirmation) {
      setState(() {
        _isProcessing = true;
      });

      try {
        final now = DateTime.now();
        final selectedAddress = _addresses.firstWhere(
          (address) => address['id'] == _selectedAddress,
          orElse: () => _addresses.first,
        );

        final DateTime baseDate = now.add(const Duration(days: 1));
        final DateTime scheduledDate = _parseScheduledDate(baseDate, _selectedTime);

        if (widget.onPlaceOrder != null) {
          final result = await widget.onPlaceOrder!(
            items: widget.items,
            address: selectedAddress['address']!,
            scheduledDate: scheduledDate,
            timeSlot: _selectedTime ?? 'Anytime',
          );

          if (mounted) {
            Navigator.of(context).pop(result);
            widget.onCheckoutComplete?.call();
          }
          return;
        }

        final submission = BookingSubmission(
          serviceName: widget.items.first.name,
          serviceDescription: 'Booking for ${widget.items.map((i) => i.name).join(", ")}',
          serviceIcon: 'home_repair_service',
          amount: _total,
          currency: 'inr',
          scheduledAt: scheduledDate,
          timeSlot: _selectedTime ?? 'Anytime',
          address: selectedAddress['address']!,
          serviceCategory: 'General',
        );

        final bookingResult = await ref
            .read(bookingRepositoryProvider)
            .createBooking(submission);

        final result = CheckoutResult(
          success: true,
          bookingId: bookingResult.bookingId,
          transactionId: bookingResult.paymentReference ?? 'txn-${now.millisecondsSinceEpoch}',
          items: widget.items,
          addressLabel: selectedAddress['label'],
          addressLine: selectedAddress['address'],
          scheduledSlot: _selectedTime,
          paymentMethodLabel: _getPaymentMethodLabel(_selectedPaymentMethod),
          subtotal: _subtotal,
          gst: _gst,
          platformFee: _platformFee,
          discount: _discount,
          total: _total,
          createdAt: now,
        );

        if (mounted) {
          Navigator.of(context).pop(result);
          widget.onCheckoutComplete?.call();
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Failed to create booking: $e')),
          );
        }
      } finally {
        if (mounted) {
          setState(() {
            _isProcessing = false;
          });
        }
      }
      return;
    }

    setState(() {
      switch (_currentStep) {
        case CheckoutStep.address:
          _currentStep = CheckoutStep.dateTime;
          break;
        case CheckoutStep.dateTime:
          _currentStep = CheckoutStep.addOns;
          break;
        case CheckoutStep.addOns:
          _currentStep = CheckoutStep.promo;
          break;
        case CheckoutStep.promo:
          _currentStep = CheckoutStep.payment;
          break;
        case CheckoutStep.payment:
          _currentStep = CheckoutStep.confirmation;
          break;
        case CheckoutStep.confirmation:
          break;
      }
    });
  }

  void _previousStep() {
    setState(() {
      switch (_currentStep) {
        case CheckoutStep.dateTime:
          _currentStep = CheckoutStep.address;
          break;
        case CheckoutStep.addOns:
          _currentStep = CheckoutStep.dateTime;
          break;
        case CheckoutStep.promo:
          _currentStep = CheckoutStep.addOns;
          break;
        case CheckoutStep.payment:
          _currentStep = CheckoutStep.promo;
          break;
        case CheckoutStep.confirmation:
          _currentStep = CheckoutStep.payment;
          break;
        default:
          break;
      }
    });
  }

  @override
  void initState() {
    super.initState();
    _selectedAddress = _addresses.first['id'];
    _selectedTime = _timeSlots.isNotEmpty ? _timeSlots.first : null;
    _selectedPaymentMethod = _paymentMethods.isNotEmpty
        ? _paymentMethods.first['id']
        : null;
  }

  Widget _buildPriceSummaryRow(
    BuildContext context, {
    required String label,
    required double amount,
    bool isDiscounted = false,
  }) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: isDiscounted
                ? colorScheme.primary
                : colorScheme.onSurface.withValues(alpha: 0.7),
          ),
        ),
        Text(
          '₹${amount.abs().toStringAsFixed(2)}',
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w600,
            color: isDiscounted ? colorScheme.primary : null,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Checkout'), centerTitle: true),
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.all(DesignTokens.spacing24),
            child: _CheckoutProgressBar(
              currentStep: _currentStep,
              steps: CheckoutStep.values,
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              child: Padding(
                padding: EdgeInsets.all(DesignTokens.spacing24),
                child: _buildStepContent(context),
              ),
            ),
          ),
          Container(
            decoration: BoxDecoration(
              color: colorScheme.surfaceContainerHighest,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(20),
              ),
            ),
            padding: EdgeInsets.all(DesignTokens.spacing24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildPriceSummaryRow(context, label: 'Subtotal', amount: _subtotal),
                SizedBox(height: DesignTokens.spacing8),
                _buildPriceSummaryRow(context, label: 'GST (18%)', amount: _gst),
                SizedBox(height: DesignTokens.spacing8),
                _buildPriceSummaryRow(context, label: 'Platform Fee', amount: _platformFee),
                if (_discount > 0) ...[
                  SizedBox(height: DesignTokens.spacing8),
                  _buildPriceSummaryRow(
                    context,
                    label: 'Discount',
                    amount: -_discount,
                    isDiscounted: true,
                  ),
                ],
                SizedBox(height: DesignTokens.spacing16),
                Divider(color: colorScheme.outline.withValues(alpha: 0.3)),
                SizedBox(height: DesignTokens.spacing16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Total Amount',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      '₹${_total.toStringAsFixed(2)}',
                      style: theme.textTheme.headlineSmall?.copyWith(
                        color: colorScheme.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: DesignTokens.spacing24),
                Row(
                  children: [
                    if (_currentStep != CheckoutStep.address)
                      Expanded(
                        child: SecondaryButton(
                          text: 'Back',
                          onPressed: _previousStep,
                        ),
                      ),
                    if (_currentStep != CheckoutStep.address)
                      SizedBox(width: DesignTokens.spacing16),
                    Expanded(
                      child: PrimaryButton(
                        text: _currentStep == CheckoutStep.confirmation
                            ? 'Place Order'
                            : 'Continue',
                        onPressed: _nextStep,
                        isLoading: _isProcessing,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStepContent(BuildContext context) {
    switch (_currentStep) {
      case CheckoutStep.address:
        return _AddressStep(
          addresses: _addresses,
          selectedAddress: _selectedAddress,
          onAddressSelected: (address) {
            setState(() => _selectedAddress = address);
          },
        );
      case CheckoutStep.dateTime:
        return _DateTimeStep(
          timeSlots: _timeSlots,
          selectedTime: _selectedTime,
          onTimeSelected: (time) => setState(() => _selectedTime = time),
        );
      case CheckoutStep.addOns:
        return _AddOnsStep(
          addOns: _addOns,
          selectedAddOns: _selectedAddOns,
          onAddOnToggle: (addonId) {
            setState(() {
              if (_selectedAddOns.contains(addonId)) {
                _selectedAddOns.remove(addonId);
              } else {
                _selectedAddOns.add(addonId);
              }
            });
          },
        );
      case CheckoutStep.promo:
        return _PromoStep(
          promoCode: _promoCode,
          onPromoChanged: (code) => setState(() => _promoCode = code),
        );
      case CheckoutStep.payment:
        return _PaymentStep(
          paymentMethods: _paymentMethods,
          selectedMethod: _selectedPaymentMethod,
          onMethodSelected: (method) {
            setState(() => _selectedPaymentMethod = method);
          },
        );
      case CheckoutStep.confirmation:
        return _ConfirmationStep(
          items: widget.items,
          address: _addresses.firstWhere(
            (a) => a['id'] == _selectedAddress,
            orElse: () => _addresses.first,
          )['address']!,
          time: _selectedTime ?? 'Not selected',
          total: _total,
        );
    }
  }
}

// Step components

class _CheckoutProgressBar extends StatelessWidget {
  final CheckoutStep currentStep;
  final List<CheckoutStep> steps;

  const _CheckoutProgressBar({required this.currentStep, required this.steps});

  @override
  Widget build(BuildContext context) {
    final stepIndex = steps.indexOf(currentStep);
    final progress = (stepIndex + 1) / steps.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Step ${stepIndex + 1} of ${steps.length}',
          style: Theme.of(context).textTheme.labelMedium,
        ),
        SizedBox(height: DesignTokens.spacing8),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 8,
            backgroundColor: Theme.of(
              context,
            ).colorScheme.surfaceContainerHighest,
            valueColor: AlwaysStoppedAnimation<Color>(
              Theme.of(context).colorScheme.primary,
            ),
          ),
        ),
      ],
    );
  }
}

class _AddressStep extends StatelessWidget {
  final List<Map<String, String>> addresses;
  final String? selectedAddress;
  final Function(String) onAddressSelected;

  const _AddressStep({
    required this.addresses,
    required this.selectedAddress,
    required this.onAddressSelected,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Select Delivery Address',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: DesignTokens.spacing24),
        ...addresses.map((address) {
          final isSelected = selectedAddress == address['id'];
          return Padding(
            padding: EdgeInsets.only(bottom: DesignTokens.spacing16),
            child: GestureDetector(
              onTap: () => onAddressSelected(address['id']!),
              child: Container(
                padding: EdgeInsets.all(DesignTokens.spacing16),
                decoration: BoxDecoration(
                  border: Border.all(
                    color: isSelected
                        ? colorScheme.primary
                        : colorScheme.outline.withValues(alpha: 0.3),
                    width: isSelected ? 2 : 1,
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    // ignore: deprecated_member_use
                    Radio<String>(
                      value: address['id']!,
                      // ignore: deprecated_member_use
                      groupValue: selectedAddress,
                      // ignore: deprecated_member_use
                      onChanged: (value) {
                        if (value != null) onAddressSelected(value);
                      },
                      activeColor: colorScheme.primary,
                    ),
                    SizedBox(width: DesignTokens.spacing12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            address['label']!,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          SizedBox(height: DesignTokens.spacing4),
                          Text(
                            address['address']!,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: colorScheme.onSurface.withValues(alpha: 0.7),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ],
    );
  }
}

class _DateTimeStep extends StatelessWidget {
  final String? selectedTime;
  final List<String> timeSlots;
  final Function(String) onTimeSelected;

  const _DateTimeStep({
    required this.selectedTime,
    required this.timeSlots,
    required this.onTimeSelected,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Select Time',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: DesignTokens.spacing24),
        Wrap(
          spacing: DesignTokens.spacing16,
          runSpacing: DesignTokens.spacing16,
          children: timeSlots.map((slot) {
            final isSelected = selectedTime == slot;
            return GestureDetector(
              onTap: () => onTimeSelected(slot),
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: DesignTokens.spacing16,
                  vertical: DesignTokens.spacing8,
                ),
                decoration: BoxDecoration(
                  color: isSelected
                      ? theme.colorScheme.primary
                      : theme.colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  slot,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: isSelected
                        ? theme.colorScheme.onPrimary
                        : theme.colorScheme.onSurface,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}

class _AddOnsStep extends StatelessWidget {
  final List<Map<String, String>> addOns;
  final List<String> selectedAddOns;
  final Function(String) onAddOnToggle;

  const _AddOnsStep({
    required this.addOns,
    required this.selectedAddOns,
    required this.onAddOnToggle,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Add-ons',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: DesignTokens.spacing24),
        ...addOns.map((addon) {
          final isSelected = selectedAddOns.contains(addon['id']);
          return Padding(
            padding: EdgeInsets.only(bottom: DesignTokens.spacing16),
            child: GestureDetector(
              onTap: () => onAddOnToggle(addon['id']!),
              child: Container(
                padding: EdgeInsets.all(DesignTokens.spacing16),
                decoration: BoxDecoration(
                  border: Border.all(
                    color: isSelected
                        ? colorScheme.primary
                        : colorScheme.outline.withValues(alpha: 0.3),
                    width: isSelected ? 2 : 1,
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Checkbox(
                      value: isSelected,
                      onChanged: (_) => onAddOnToggle(addon['id']!),
                    ),
                    Expanded(child: Text(addon['name']!)),
                    Text(
                      '₹${addon['price']}',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ],
    );
  }
}

class _PromoStep extends StatelessWidget {
  final String? promoCode;
  final Function(String?) onPromoChanged;

  const _PromoStep({required this.promoCode, required this.onPromoChanged});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Promo Code',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: DesignTokens.spacing24),
        TextField(
          decoration: InputDecoration(
            hintText: 'Enter promo code',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
          ),
          onChanged: onPromoChanged,
        ),
        SizedBox(height: DesignTokens.spacing24),
        Text('Available Offers', style: theme.textTheme.titleMedium),
        SizedBox(height: DesignTokens.spacing16),
        _PromoOfferCard(title: 'SAVE10', description: 'Get 10% off'),
        SizedBox(height: DesignTokens.spacing16),
        _PromoOfferCard(
          title: 'FIRST50',
          description: 'Get ₹50 off on first booking',
        ),
      ],
    );
  }
}

class _PromoOfferCard extends StatelessWidget {
  final String title;
  final String description;

  const _PromoOfferCard({required this.title, required this.description});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      padding: EdgeInsets.all(DesignTokens.spacing16),
      decoration: BoxDecoration(
        border: Border.all(color: colorScheme.outline.withValues(alpha: 0.3)),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(description),
            ],
          ),
          ElevatedButton(onPressed: () {}, child: const Text('Apply')),
        ],
      ),
    );
  }
}

class _PaymentStep extends StatelessWidget {
  final List<Map<String, String>> paymentMethods;
  final String? selectedMethod;
  final Function(String) onMethodSelected;

  const _PaymentStep({
    required this.paymentMethods,
    required this.selectedMethod,
    required this.onMethodSelected,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Payment Method',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: DesignTokens.spacing24),
        ...paymentMethods.map((method) {
          final isSelected = selectedMethod == method['id'];
          return Padding(
            padding: EdgeInsets.only(bottom: DesignTokens.spacing16),
            child: GestureDetector(
              onTap: () => onMethodSelected(method['id']!),
              child: Container(
                padding: EdgeInsets.all(DesignTokens.spacing16),
                decoration: BoxDecoration(
                  border: Border.all(
                    color: isSelected
                        ? colorScheme.primary
                        : colorScheme.outline.withValues(alpha: 0.3),
                    width: isSelected ? 2 : 1,
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Text(
                      method['icon']!,
                      style: const TextStyle(fontSize: 24),
                    ),
                    SizedBox(width: DesignTokens.spacing16),
                    Text(
                      method['label']!,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const Spacer(),
                    if (isSelected)
                      Icon(
                        Icons.check_circle,
                        color: colorScheme.primary,
                      ),
                  ],
                ),
              ),
            ),
          );
        }),
      ],
    );
  }
}

class _ConfirmationStep extends StatelessWidget {
  final List<CheckoutItem> items;
  final String address;
  final String time;
  final double total;

  const _ConfirmationStep({
    required this.items,
    required this.address,
    required this.time,
    required this.total,
  });

  Widget _buildConfirmationRow(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String value,
  }) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Row(
      children: [
        Icon(icon, color: colorScheme.primary, size: 20),
        SizedBox(width: DesignTokens.spacing16),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: theme.textTheme.labelMedium?.copyWith(
                color: colorScheme.onSurface.withValues(alpha: 0.6),
              ),
            ),
            Text(
              value,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Confirm Booking',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: DesignTokens.spacing24),
        Container(
          padding: EdgeInsets.all(DesignTokens.spacing16),
          decoration: BoxDecoration(
            color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              _buildConfirmationRow(
                context,
                icon: Icons.location_on,
                label: 'Address',
                value: address,
              ),
              Divider(height: DesignTokens.spacing24),
              _buildConfirmationRow(
                context,
                icon: Icons.access_time,
                label: 'Time',
                value: time,
              ),
              Divider(height: DesignTokens.spacing24),
              _buildConfirmationRow(
                context,
                icon: Icons.shopping_bag,
                label: 'Items',
                value: '${items.length} items',
              ),
            ],
          ),
        ),
      ],
    );
  }
}
