import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:customer_app/features/checkout/domain/models/checkout_models.dart';
import 'package:customer_app/features/bookings/data/booking_repository.dart';
import 'package:customer_app/features/profile/presentation/controllers/profile_controller.dart';
import 'package:customer_app/features/profile/domain/models/saved_address.dart';
import 'package:customer_app/shared/theme/design_tokens.dart';
import 'package:customer_app/shared/widgets/buttons/primary_button.dart';
import 'package:customer_app/shared/widgets/buttons/secondary_button.dart';
import 'package:customer_app/features/cart/application/cart_provider.dart';
import '../widgets/schedule_selection_step.dart';

/// Checkout step enum
enum CheckoutStep { address, dateTime, addOns, promo, payment, confirmation }

/// Unified multi-step checkout flow
class CheckoutPage extends ConsumerStatefulWidget {
  final List<CheckoutItem>? items;
  final VoidCallback? onCheckoutComplete;
  final Future<CheckoutResult> Function({
    required List<CheckoutItem> items,
    required SavedAddress address,
    required DateTime scheduledDate,
    required String timeSlot,
  })? onPlaceOrder;

  const CheckoutPage({
    super.key,
    this.items, // Made optional to support navigation from RouteGenerator
    this.onCheckoutComplete,
    this.onPlaceOrder,
  });

  @override
  ConsumerState<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends ConsumerState<CheckoutPage> {
  CheckoutStep _currentStep = CheckoutStep.address;
  String? _selectedAddress;
  DateTime _selectedDate = DateTime.now().add(const Duration(days: 1)); // Default to tomorrow
  TimeSlot? _selectedTimeSlot;
  List<TimeSlot> _availableSlots = [];
  
  String? _promoCode;
  String? _selectedPaymentMethod;
  final List<String> _selectedAddOns = [];
  bool _isProcessing = false;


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

  List<CheckoutItem> get _items {
    if (widget.items != null) return widget.items!;
    
    // Fallback to cart provider if no items passed
    final cart = ref.read(cartProvider);
    return cart.items.map((item) => CheckoutItem(
      id: item.service.id,
      name: item.service.name,
      subtotal: item.totalPrice,
      price: item.service.price,
      quantity: item.quantity,
      imageUrl: item.service.imageUrl,
      serviceCategory: item.service.parentServiceId,
    )).toList();
  }

  double get _subtotal {
    double total = _items.fold(0, (sum, item) => sum + item.subtotal);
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

  Future<void> _fetchTimeSlots() async {
    final slots = await ref.read(bookingRepositoryProvider).getAvailableTimeSlots(_selectedDate);
    if (mounted) {
      setState(() {
         _availableSlots = slots;
         // Reset selected time if not available in new slots (by ID)
         if (_selectedTimeSlot != null && !slots.any((s) => s.id == _selectedTimeSlot!.id)) {
            _selectedTimeSlot = null;
         }
      });
    }
  }

  DateTime _getFinalScheduledDate() {
     if (_selectedTimeSlot == null) return _selectedDate;
     
     final parts = _selectedTimeSlot!.startTime.split(':');
     if (parts.length != 2) return _selectedDate;
     
     final int hour = int.parse(parts[0]);
     final int minute = int.parse(parts[1]);
     
     return DateTime(
        _selectedDate.year,
        _selectedDate.month,
        _selectedDate.day,
        hour,
        minute
     );
  }

  Future<void> _nextStep() async {
    if (_currentStep == CheckoutStep.confirmation) {
      setState(() {
        _isProcessing = true;
      });

      try {
        final now = DateTime.now();
        final userProfile = ref.read(profileControllerProvider).value;
        final addresses = userProfile?.addresses ?? [];
        
        final selectedAddress = addresses.firstWhere(
          (address) => address.id == _selectedAddress,
          orElse: () => addresses.first, // Fallback, might crash if empty, should validate before
        );


        final DateTime scheduledDate = _getFinalScheduledDate();
        final String timeSlotLabel = _selectedTimeSlot?.label ?? 'Anytime';

        if (widget.onPlaceOrder != null) {
          final result = await widget.onPlaceOrder!(
            items: _items,
            address: selectedAddress,
            scheduledDate: scheduledDate,
            timeSlot: timeSlotLabel,
          );

          if (mounted) {
            Navigator.of(context).pop(result);
            widget.onCheckoutComplete?.call();
          }
          return;
        }

        final submission = BookingSubmission(
          serviceId: _items.first.id,
          serviceName: _items.first.name,
          serviceDescription: 'Booking for ${_items.map((i) => i.name).join(", ")}',
          serviceIcon: 'home_repair_service',
          amount: _total,
          currency: 'inr',
          scheduledAt: scheduledDate,
          timeSlot: timeSlotLabel,
          address: selectedAddress.formattedAddress ?? '${selectedAddress.line1}, ${selectedAddress.city}',
          serviceCategory: 'General',
        );

        final bookingResult = await ref
            .read(bookingRepositoryProvider)
            .createBooking(submission);

        final result = CheckoutResult(
          success: true,
          bookingId: bookingResult.bookingId,
          transactionId: bookingResult.paymentReference ?? 'txn-${now.millisecondsSinceEpoch}',
          items: _items,
          addressLabel: selectedAddress.label,
          addressLine: selectedAddress.formattedAddress ?? '${selectedAddress.line1}, ${selectedAddress.city}',
          scheduledSlot: timeSlotLabel,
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
    // Fetch initial slots
    _fetchTimeSlots();
    
    // Address selection initialized in build or via post-frame callback if needed
    // But ref.watch in build is better for reactive updates

    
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

  Widget _buildBillDetailsCard(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      elevation: 0,
      color: colorScheme.surfaceContainerHighest,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: EdgeInsets.all(DesignTokens.spacing20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Bill details',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            SizedBox(height: DesignTokens.spacing16),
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
            Divider(color: colorScheme.outline.withValues(alpha: 0.25)),
            SizedBox(height: DesignTokens.spacing12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Total',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w900,
                  ),
                ),
                Text(
                  '₹${_total.toStringAsFixed(2)}',
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: colorScheme.primary,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final userProfile = ref.watch(profileControllerProvider).value;
    final addresses = userProfile?.addresses ?? [];

    // Auto-select Default Address if none selected
    if (_selectedAddress == null && addresses.isNotEmpty) {
       final defaultAddr = addresses.where((a) => a.isDefault).firstOrNull ?? addresses.first;
       WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted && _selectedAddress == null) {
              setState(() => _selectedAddress = defaultAddr.id);
          }
       });
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('Bill total: ₹${_total.toStringAsFixed(0)}'),
        centerTitle: false,
      ),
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
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildStepContent(context, addresses),
                    SizedBox(height: DesignTokens.spacing24),
                    _buildBillDetailsCard(context),
                    SizedBox(height: DesignTokens.spacing24),
                  ],
                ),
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
            padding: EdgeInsets.all(DesignTokens.spacing20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'To pay',
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: colorScheme.onSurface.withValues(alpha: 0.75),
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        SizedBox(height: DesignTokens.spacing4),
                        Text(
                          '₹${_total.toStringAsFixed(0)}',
                          style: theme.textTheme.headlineSmall?.copyWith(
                            color: colorScheme.primary,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      'Incl. taxes & fees',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: colorScheme.onSurface.withValues(alpha: 0.6),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: DesignTokens.spacing16),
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
                            ? 'Place order • ₹${_total.toStringAsFixed(0)}'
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

  Widget _buildStepContent(BuildContext context, List<SavedAddress> addresses) {
    switch (_currentStep) {
      case CheckoutStep.address:
        return _AddressStep(
          addresses: addresses,
          selectedAddress: _selectedAddress,
          onAddressSelected: (addressId) {
            setState(() => _selectedAddress = addressId);
          },
        );
      case CheckoutStep.dateTime:
        return ScheduleSelectionStep(
          selectedDate: _selectedDate,
          selectedTimeSlot: _selectedTimeSlot,
          availableTimeSlots: _availableSlots,
          onDateSelected: (date) {
            setState(() {
               _selectedDate = date;
               _selectedTimeSlot = null; // Reset slot when date changes
            });
            _fetchTimeSlots();
          },
          onTimeSlotSelected: (slot) {
             setState(() {
                _selectedTimeSlot = slot;
             });
          },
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
          items: _items,
          address: (addresses.isNotEmpty 
             ? addresses.firstWhere((a) => a.id == _selectedAddress, orElse: () => addresses.first)
             : const SavedAddress(id: 'temp', label: 'Temp', line1: 'No Address', city: '', state: '', postalCode: '', country: '')
          ).formattedAddress ?? 'No Address Selected',
          time: _selectedTimeSlot?.label ?? 'Not selected',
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
  final List<SavedAddress> addresses;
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
          final isSelected = selectedAddress == address.id;
          return Padding(
            padding: EdgeInsets.only(bottom: DesignTokens.spacing16),
            child: GestureDetector(
              onTap: () => onAddressSelected(address.id),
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
                      value: address.id,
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
                            address.label,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          SizedBox(height: DesignTokens.spacing4),
                          Text(
                            address.formattedAddress ?? '${address.line1}, ${address.city}',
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
          ElevatedButton(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Promo code applied successfully!')),
              );
            },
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

  Widget _infoTile(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String value,
  }) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: colorScheme.primary.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: colorScheme.primary, size: 20),
        ),
        SizedBox(width: DesignTokens.spacing12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: colorScheme.onSurface.withValues(alpha: 0.65),
                  fontWeight: FontWeight.w700,
                ),
              ),
              SizedBox(height: DesignTokens.spacing4),
              Text(
                value,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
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
            fontWeight: FontWeight.w800,
          ),
        ),
        SizedBox(height: DesignTokens.spacing24),
        Card(
          elevation: 0,
          color: colorScheme.surfaceContainerHighest,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Padding(
            padding: EdgeInsets.all(DesignTokens.spacing16),
            child: Column(
              children: [
                _infoTile(
                  context,
                  icon: Icons.location_on_rounded,
                  title: 'Address',
                  value: address,
                ),
                SizedBox(height: DesignTokens.spacing16),
                Divider(color: colorScheme.outline.withValues(alpha: 0.2)),
                SizedBox(height: DesignTokens.spacing16),
                _infoTile(
                  context,
                  icon: Icons.schedule_rounded,
                  title: 'Scheduled slot',
                  value: time,
                ),
              ],
            ),
          ),
        ),
        SizedBox(height: DesignTokens.spacing16),
        Card(
          elevation: 0,
          color: colorScheme.surfaceContainerHighest,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Padding(
            padding: EdgeInsets.all(DesignTokens.spacing16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.shopping_bag_rounded,
                      color: colorScheme.primary,
                      size: 18,
                    ),
                    SizedBox(width: DesignTokens.spacing8),
                    Text(
                      'Items (${items.length})',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: DesignTokens.spacing12),
                ...items.map((item) {
                  return Padding(
                    padding: EdgeInsets.only(bottom: DesignTokens.spacing8),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            item.name,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        SizedBox(width: DesignTokens.spacing12),
                        Text(
                          'x${item.quantity}',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color:
                                colorScheme.onSurface.withValues(alpha: 0.7),
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        SizedBox(width: DesignTokens.spacing12),
                        Text(
                          '₹${item.subtotal.toStringAsFixed(0)}',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ],
            ),
          ),
        ),
        SizedBox(height: DesignTokens.spacing16),
        Card(
          elevation: 0,
          color: colorScheme.surfaceContainerHighest,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Padding(
            padding: EdgeInsets.all(DesignTokens.spacing16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Total payable',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  '₹${total.toStringAsFixed(0)}',
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: colorScheme.primary,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
