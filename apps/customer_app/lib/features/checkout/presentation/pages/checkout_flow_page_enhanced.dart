import 'package:flutter/material.dart';
import '../../../../core/constants/app_spacing.dart';
import '../models/checkout_models.dart';

/// Checkout step enum
enum CheckoutStep {
  address,
  dateTime,
  addOns,
  promo,
  payment,
  confirmation,
}

/// Checkout item model
/// Unified multi-step checkout flow
class CheckoutFlowPageEnhanced extends StatefulWidget {
  final List<CheckoutItem> items;

  const CheckoutFlowPageEnhanced({
    super.key,
    required this.items,
  });

  @override
  State<CheckoutFlowPageEnhanced> createState() =>
      _CheckoutFlowPageEnhancedState();
}

class _CheckoutFlowPageEnhancedState extends State<CheckoutFlowPageEnhanced> {
  CheckoutStep _currentStep = CheckoutStep.address;
  String? _selectedAddress;
  String? _selectedTime;
  String? _promoCode;
  String? _selectedPaymentMethod;
  final List<String> _selectedAddOns = [];

  final List<Map<String, String>> _addresses = [
    {'id': 'home', 'label': 'Home', 'address': '123 Main St, City, State 12345'},
    {'id': 'work', 'label': 'Work', 'address': '456 Business Ave, City, State 12345'},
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

  void _nextStep() {
    if (!_validateCurrentStep()) {
      return;
    }

    if (_currentStep == CheckoutStep.confirmation) {
      _completeCheckout();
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

  bool _validateCurrentStep() {
    switch (_currentStep) {
      case CheckoutStep.address:
        if (_selectedAddress == null) {
          _showSnackBar('Please select a delivery address');
          return false;
        }
        return true;
      case CheckoutStep.dateTime:
        if (_selectedTime == null) {
          _showSnackBar('Please choose a preferred time slot');
          return false;
        }
        return true;
      case CheckoutStep.payment:
        if (_selectedPaymentMethod == null) {
          _showSnackBar('Select a payment method to continue');
          return false;
        }
        return true;
      default:
        return true;
    }
  }

  void _completeCheckout() {
    final now = DateTime.now();
    final bookingId = 'BK${now.millisecondsSinceEpoch}';
    final transactionId = 'TXN${now.millisecondsSinceEpoch}';

    final addressData = _addresses.firstWhere(
      (address) => address['id'] == _selectedAddress,
      orElse: () => _addresses.first,
    );

    final paymentMethodData = _paymentMethods.firstWhere(
      (method) => method['id'] == _selectedPaymentMethod,
      orElse: () => _paymentMethods.first,
    );

    final result = CheckoutResult(
      bookingId: bookingId,
      transactionId: transactionId,
      items: widget.items,
      addressLabel: addressData['label'] ?? 'Home',
      addressLine: addressData['address'] ?? 'Not specified',
      scheduledSlot: _selectedTime ?? 'Not specified',
      paymentMethodLabel: paymentMethodData['label'] ?? 'Razorpay',
      subtotal: _subtotal,
      gst: _gst,
      platformFee: _platformFee,
      discount: _discount,
      total: _total,
      createdAt: now,
    );

    Navigator.of(context).pop(result);
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Checkout'),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.all(AppSpacing.lg),
            child: _CheckoutProgressBar(
              currentStep: _currentStep,
              steps: CheckoutStep.values,
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              child: Padding(
                padding: EdgeInsets.all(AppSpacing.lg),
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
            padding: EdgeInsets.all(AppSpacing.lg),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _PriceSummaryRow(label: 'Subtotal', value: _subtotal),
                SizedBox(height: AppSpacing.sm),
                _PriceSummaryRow(label: 'GST (18%)', value: _gst),
                SizedBox(height: AppSpacing.sm),
                _PriceSummaryRow(label: 'Platform Fee', value: _platformFee),
                if (_discount > 0) ...[
                  SizedBox(height: AppSpacing.sm),
                  _PriceSummaryRow(
                    label: 'Discount',
                    value: -_discount,
                    isDiscount: true,
                  ),
                ],
                SizedBox(height: AppSpacing.md),
                Divider(color: colorScheme.outline.withValues(alpha: 0.3)),
                SizedBox(height: AppSpacing.md),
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
                SizedBox(height: AppSpacing.lg),
                Row(
                  children: [
                    if (_currentStep != CheckoutStep.address)
                      Expanded(
                        child: OutlinedButton(
                          onPressed: _previousStep,
                          child: const Text('Back'),
                        ),
                      ),
                    if (_currentStep != CheckoutStep.address)
                      SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: _nextStep,
                        child: Text(
                          _currentStep == CheckoutStep.confirmation
                              ? 'Place Order'
                              : 'Continue',
                        ),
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
        final addressData = _addresses.firstWhere(
          (address) => address['id'] == _selectedAddress,
          orElse: () => _addresses.first,
        );
        return _ConfirmationStep(
          items: widget.items,
          address:
              addressData['address'] ?? 'Address details unavailable',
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

  const _CheckoutProgressBar({
    required this.currentStep,
    required this.steps,
  });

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
        SizedBox(height: AppSpacing.sm),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 8,
            backgroundColor: Theme.of(context)
                .colorScheme
                .surfaceContainerHighest,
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
          style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
        SizedBox(height: AppSpacing.lg),
        ...addresses.map((address) {
          final isSelected = selectedAddress == address['id'];
          return Padding(
            padding: EdgeInsets.only(bottom: AppSpacing.md),
            child: GestureDetector(
              onTap: () => onAddressSelected(address['id']!),
              child: Container(
                padding: EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  border: Border.all(
                    color: isSelected
                        ? colorScheme.primary
                        : colorScheme.outline.withValues(alpha: 0.3),
                    width: isSelected ? 2 : 1,
                  ),
                  borderRadius: BorderRadius.circular(12),
                  color: isSelected
                      ? colorScheme.primary.withValues(alpha: 0.05)
                      : Colors.transparent,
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
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            address['label']!,
                            style: theme.textTheme.titleMedium
                                ?.copyWith(fontWeight: FontWeight.w600),
                          ),
                          SizedBox(height: AppSpacing.xs),
                          Text(
                            address['address']!,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colorScheme.onSurface
                                  .withValues(alpha: 0.7),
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
          style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
        SizedBox(height: AppSpacing.lg),
        Wrap(
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.md,
          children: timeSlots.map((slot) {
            final isSelected = selectedTime == slot;
            return GestureDetector(
              onTap: () => onTimeSelected(slot),
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.sm,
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
          style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
        SizedBox(height: AppSpacing.lg),
        ...addOns.map((addon) {
          final isSelected = selectedAddOns.contains(addon['id']);
          return Padding(
            padding: EdgeInsets.only(bottom: AppSpacing.md),
            child: GestureDetector(
              onTap: () => onAddOnToggle(addon['id']!),
              child: Container(
                padding: EdgeInsets.all(AppSpacing.md),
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
                    Expanded(
                      child: Text(addon['name']!),
                    ),
                    Text(
                      '₹${addon['price']}',
                      style: theme.textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.bold),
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

  const _PromoStep({
    required this.promoCode,
    required this.onPromoChanged,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Promo Code',
          style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
        SizedBox(height: AppSpacing.lg),
        TextField(
          decoration: InputDecoration(
            hintText: 'Enter promo code',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          onChanged: onPromoChanged,
        ),
        SizedBox(height: AppSpacing.lg),
        Text(
          'Available Offers',
          style: theme.textTheme.titleMedium,
        ),
        SizedBox(height: AppSpacing.md),
        _PromoOfferCard(title: 'SAVE10', description: 'Get 10% off'),
        SizedBox(height: AppSpacing.md),
        _PromoOfferCard(title: 'FIRST50', description: 'Get ₹50 off on first booking'),
      ],
    );
  }
}

class _PromoOfferCard extends StatelessWidget {
  final String title;
  final String description;

  const _PromoOfferCard({
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      padding: EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        border: Border.all(
          color: colorScheme.outline.withValues(alpha: 0.3),
        ),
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
                style: theme.textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              Text(description),
            ],
          ),
          ElevatedButton(
            onPressed: () {},
            child: const Text('Apply'),
          ),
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
          style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
        SizedBox(height: AppSpacing.lg),
        ...paymentMethods.map((method) {
          final isSelected = selectedMethod == method['id'];
          return Padding(
            padding: EdgeInsets.only(bottom: AppSpacing.md),
            child: GestureDetector(
              onTap: () => onMethodSelected(method['id']!),
              child: Container(
                padding: EdgeInsets.all(AppSpacing.md),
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
                      value: method['id']!,
                      // ignore: deprecated_member_use
                      groupValue: selectedMethod,
                      // ignore: deprecated_member_use
                      onChanged: (value) {
                        if (value != null) onMethodSelected(value);
                      },
                    ),
                    Text(
                      method['icon']!,
                      style: const TextStyle(fontSize: 24),
                    ),
                    SizedBox(width: AppSpacing.md),
                    Text(
                      method['label']!,
                      style: theme.textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w600),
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Center(
          child: Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: Colors.green.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.check,
              size: 48,
              color: Colors.green,
            ),
          ),
        ),
        SizedBox(height: AppSpacing.lg),
        Center(
          child: Text(
            'Order Confirmed!',
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: Colors.green,
            ),
          ),
        ),
        SizedBox(height: AppSpacing.xl),
        Text(
          'Order Summary',
          style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
        ),
        SizedBox(height: AppSpacing.md),
        ...items.map((item) {
          return Padding(
            padding: EdgeInsets.only(bottom: AppSpacing.sm),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('${item.name} x ${item.quantity}'),
                Text('₹${item.subtotal}'),
              ],
            ),
          );
        }),
        SizedBox(height: AppSpacing.lg),
        Container(
          padding: EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _ConfirmationDetail(label: 'Address', value: address),
              SizedBox(height: AppSpacing.sm),
              _ConfirmationDetail(label: 'Time', value: time),
              SizedBox(height: AppSpacing.sm),
              _ConfirmationDetail(label: 'Total', value: '₹${total.toStringAsFixed(2)}'),
            ],
          ),
        ),
      ],
    );
  }
}

class _ConfirmationDetail extends StatelessWidget {
  final String label;
  final String value;

  const _ConfirmationDetail({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
          ),
        ),
        Text(
          value,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _PriceSummaryRow extends StatelessWidget {
  final String label;
  final double value;
  final bool isDiscount;

  const _PriceSummaryRow({
    required this.label,
    required this.value,
    this.isDiscount = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: colorScheme.onSurface.withValues(alpha: 0.7),
          ),
        ),
        Text(
          '₹${value.toStringAsFixed(2)}',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: isDiscount ? Colors.green : colorScheme.onSurface,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
