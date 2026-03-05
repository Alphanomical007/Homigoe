import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/route_constants.dart';
import '../../../bookings/data/booking_repository.dart';
import '../../../cart/application/cart_provider.dart';
import '../../../profile/domain/models/customer_profile.dart';
import '../../../profile/domain/models/saved_address.dart';
import '../../../profile/presentation/controllers/profile_controller.dart';
import '../../domain/models/checkout_models.dart';
import '../widgets/category_checkout_section.dart';

typedef PlaceOrderCallback = Future<CheckoutResult> Function({
  required List<CheckoutItem> items,
  required SavedAddress address,
  required DateTime scheduledDate,
  required String timeSlot,
});

enum _CheckoutPaymentMethod {
  payAfterService,
  googlePayUpi,
  phonePeUpi,
  amazonPayUpi,
  addCard,
  addWallet,
  addUpiId,
}

enum _CheckoutCoupon {
  save64,
  save100,
}

typedef _PaymentMethodInfo = ({
  String title,
  String subtitle,
});

class CheckoutPage extends ConsumerStatefulWidget {
  const CheckoutPage({
    super.key,
    required this.items,
    this.onCheckoutComplete,
    this.onPlaceOrder,
  });

  final List<CheckoutItem> items;
  final VoidCallback? onCheckoutComplete;
  final PlaceOrderCallback? onPlaceOrder;

  @override
  ConsumerState<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends ConsumerState<CheckoutPage> {
  final ScrollController _scrollController = ScrollController();

  SavedAddress? _selectedAddress;
  DateTime? _selectedDate;
  TimeSlot? _selectedTimeSlot;
  List<TimeSlot> _availableSlots = const <TimeSlot>[];
  bool _isLoadingSlots = false;

  bool _isProcessing = false;
  bool _showBookedOverlay = false;
  bool _showFloatingBar = true;

  _CheckoutPaymentMethod _paymentMethod =
      _CheckoutPaymentMethod.payAfterService;

  _CheckoutCoupon? _appliedCoupon;

  _PaymentMethodInfo get _paymentMethodInfo {
    switch (_paymentMethod) {
      case _CheckoutPaymentMethod.payAfterService:
        return (title: 'Pay after service', subtitle: 'UPI/Cash');
      case _CheckoutPaymentMethod.googlePayUpi:
        return (title: 'Google Pay UPI', subtitle: 'UPI');
      case _CheckoutPaymentMethod.phonePeUpi:
        return (title: 'PhonePe UPI', subtitle: 'UPI');
      case _CheckoutPaymentMethod.amazonPayUpi:
        return (title: 'Amazon Pay UPI', subtitle: 'UPI');
      case _CheckoutPaymentMethod.addCard:
        return (title: 'Add credit or debit cards', subtitle: 'Cards');
      case _CheckoutPaymentMethod.addWallet:
        return (title: 'Amazon Pay Balance', subtitle: 'Wallet');
      case _CheckoutPaymentMethod.addUpiId:
        return (title: 'Add new UPI ID', subtitle: 'UPI');
    }
  }

  Future<void> _showPaymentMethodPicker() async {
    final picked = await showModalBottomSheet<_CheckoutPaymentMethod>(
      context: context,
      useSafeArea: true,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) {
        return _PaymentMethodPickerSheet(selected: _paymentMethod);
      },
    );

    if (picked == null) return;
    if (!mounted) return;
    setState(() {
      _paymentMethod = picked;
    });
  }

  @override
  void initState() {
    super.initState();
    _selectedDate = DateUtils.dateOnly(DateTime.now());
    _loadTimeSlotsForDate(_selectedDate!);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _syncDefaultAddress(AsyncValue<CustomerProfile?> profileAsync) {
    final CustomerProfile? profile = profileAsync.valueOrNull;
    if (profile == null) return;

    if (_selectedAddress != null) {
      final stillExists = profile.addresses.any(
        (SavedAddress a) => a.id == _selectedAddress!.id,
      );
      if (stillExists) return;
    }

    if (profile.addresses.isEmpty) return;

    final preferred = profile.addresses.firstWhere(
      (SavedAddress a) => a.isDefault,
      orElse: () => profile.addresses.first,
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      setState(() => _selectedAddress = preferred);
    });
  }

  double _itemsSubtotal(List<CheckoutItem> items) {
    return items.fold<double>(0, (sum, item) => sum + item.subtotal);
  }

  ({
    double subtotal,
    double gst,
    double platformFee,
    double discount,
    double total
  }) _calcTotals() {
    final cart = ref.read(cartProvider);

    double discountAmount = 0;
    if (_appliedCoupon == _CheckoutCoupon.save64) {
      discountAmount = 64;
    } else if (_appliedCoupon == _CheckoutCoupon.save100) {
      discountAmount = 100;
    }

    if (cart.isNotEmpty) {
      final totalBeforeDiscount = cart.total;
      final appliedDiscount = discountAmount > totalBeforeDiscount
          ? totalBeforeDiscount
          : discountAmount;
      final totalAfterDiscount = totalBeforeDiscount - appliedDiscount;
      return (
        subtotal: cart.subtotal,
        gst: cart.tax,
        platformFee: cart.platformFee,
        discount: appliedDiscount,
        total: totalAfterDiscount,
      );
    }

    final subtotal = _itemsSubtotal(widget.items);
    final gst = subtotal * 0.18;
    const platformFee = 0.0;

    final totalBeforeDiscount = subtotal + gst + platformFee;
    final appliedDiscount = discountAmount > totalBeforeDiscount
        ? totalBeforeDiscount
        : discountAmount;
    final totalAfterDiscount = totalBeforeDiscount - appliedDiscount;
    return (
      subtotal: subtotal,
      gst: gst,
      platformFee: platformFee,
      discount: appliedDiscount,
      total: totalAfterDiscount,
    );
  }

  Future<void> _loadTimeSlotsForDate(DateTime date) async {
    setState(() {
      _isLoadingSlots = true;
      _availableSlots = const <TimeSlot>[];
      _selectedTimeSlot = null;
    });

    try {
      final repository = ref.read(bookingRepositoryProvider);
      final slots = await repository.getAvailableTimeSlots(date);
      if (!mounted) return;
      setState(() {
        _availableSlots = slots;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _availableSlots = const <TimeSlot>[];
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoadingSlots = false;
        });
      }
    }
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final initial = _selectedDate ?? now;

    final picked = await showDatePicker(
      context: context,
      initialDate: DateUtils.dateOnly(initial),
      firstDate: DateUtils.dateOnly(now),
      lastDate: DateUtils.dateOnly(now.add(const Duration(days: 30))),
      helpText: 'Select service date',
    );

    if (picked == null) return;

    setState(() {
      _selectedDate = DateUtils.dateOnly(picked);
    });
    await _loadTimeSlotsForDate(_selectedDate!);
  }

  DateTime _composeScheduledDate(DateTime date, TimeSlot slot) {
    final parts = slot.startTime.split(':');
    final hour = parts.isNotEmpty ? int.tryParse(parts[0]) ?? 9 : 9;
    final minute = parts.length > 1 ? int.tryParse(parts[1]) ?? 0 : 0;
    return DateTime(date.year, date.month, date.day, hour, minute);
  }

  void _pickEarliestAvailableSlot() {
    final TimeSlot? earliest = _availableSlots.where((slot) => slot.isAvailable).cast<TimeSlot?>().firstWhere(
      (slot) => slot != null,
      orElse: () => null,
    );
    if (earliest == null) return;
    setState(() {
      _selectedTimeSlot = earliest;
    });
  }

  Future<void> _copyBillSummary(({double subtotal, double gst, double platformFee, double discount, double total}) totals) async {
    final summary = StringBuffer()
      ..writeln('Item total: ₹${totals.subtotal.toStringAsFixed(0)}')
      ..writeln('GST: ₹${totals.gst.toStringAsFixed(0)}')
      ..writeln('Platform fee: ₹${totals.platformFee.toStringAsFixed(0)}');
    if (totals.discount > 0) {
      summary.writeln('Discount: -₹${totals.discount.toStringAsFixed(0)}');
    }
    summary.writeln('Total payable: ₹${totals.total.toStringAsFixed(0)}');

    await Clipboard.setData(ClipboardData(text: summary.toString()));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Bill summary copied')),
    );
  }

  bool get _canPlaceOrder {
    return !_isProcessing &&
        _selectedAddress != null &&
        _selectedDate != null &&
        _selectedTimeSlot != null;
  }

  Future<void> _placeOrder() async {
    if (_isProcessing) return;

    final address = _selectedAddress;
    final date = _selectedDate;
    final slot = _selectedTimeSlot;

    if (address == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select an address to continue.')),
      );
      return;
    }

    if (date == null || slot == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select date and time slot.')),
      );
      return;
    }

    setState(() {
      _isProcessing = true;
    });

    try {
      final scheduledDate = _composeScheduledDate(date, slot);
      final timeSlotLabel = slot.label;
      final totals = _calcTotals();
      final now = DateTime.now();

      CheckoutResult result;

      if (widget.onPlaceOrder != null) {
        result = await widget.onPlaceOrder!(
          items: widget.items,
          address: address,
          scheduledDate: scheduledDate,
          timeSlot: timeSlotLabel,
        );
      } else {
        final repository = ref.read(bookingRepositoryProvider);

        final submissions = widget.items
            .map(
              (item) => BookingSubmission(
                serviceId: item.id,
                serviceName: item.name,
                serviceDescription: 'Booking for ${item.name}',
                serviceIcon: item.imageUrl ?? 'home_repair_service',
                amount: item.subtotal,
                currency: 'INR',
                scheduledAt: scheduledDate,
                timeSlot: timeSlotLabel,
                address: address.formattedAddress ??
                    '${address.line1}, ${address.city}',
                serviceCategory: item.serviceCategory,
                latitude: address.latitude,
                longitude: address.longitude,
              ),
            )
            .toList(growable: false);

        final created = await repository.createBatchBookings(submissions);
        final bookingId = created.isNotEmpty ? created.first.bookingId : 'batch';

        result = CheckoutResult(
          success: true,
          bookingId: bookingId,
          transactionId: 'txn-${now.millisecondsSinceEpoch}',
          items: widget.items,
          addressLabel: address.label,
          addressLine:
              address.formattedAddress ?? '${address.line1}, ${address.city}',
          scheduledSlot: timeSlotLabel,
          paymentMethodLabel: _paymentMethodInfo.title,
          subtotal: totals.subtotal,
          gst: totals.gst,
          platformFee: totals.platformFee,
          discount: totals.discount,
          total: totals.total,
          createdAt: now,
        );
      }

      if (!mounted) return;

      setState(() {
        _showBookedOverlay = true;
      });

      await Future.delayed(const Duration(milliseconds: 1100));
      if (!mounted) return;

      Navigator.of(context).pop(result);
      widget.onCheckoutComplete?.call();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to place booking: $e')),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isProcessing = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final totals = _calcTotals();
    final screenWidth = MediaQuery.sizeOf(context).width;
    final horizontalInset = screenWidth >= 1200
      ? 40.0
      : screenWidth >= 900
        ? 24.0
        : 16.0;

    final profileAsync = ref.watch(profileControllerProvider);
    _syncDefaultAddress(profileAsync);

    const floatingBarHeight = 86.0;
    final bottomInset = MediaQuery.of(context).padding.bottom;

    final paymentInfo = _paymentMethodInfo;

    return Stack(
      children: [
        Scaffold(
          appBar: AppBar(
            title: const Text('Checkout'),
          ),
          body: NotificationListener<UserScrollNotification>(
            onNotification: (notification) {
              final direction = notification.direction;
              final shouldShow = direction != ScrollDirection.reverse;
              if (shouldShow != _showFloatingBar) {
                setState(() {
                  _showFloatingBar = shouldShow;
                });
              }
              return false;
            },
            child: ListView(
              controller: _scrollController,
              padding: EdgeInsets.fromLTRB(
                horizontalInset,
                16,
                horizontalInset,
                16 + floatingBarHeight + bottomInset,
              ),
              children: [
                _SectionCard(
                  title: 'Address',
                  trailing: TextButton(
                    onPressed: () {
                      Navigator.of(context).pushNamed(RouteConstants.addressList);
                    },
                    child: Text(_selectedAddress == null ? 'Add' : 'Change'),
                  ),
                  child: profileAsync.when(
                    data: (profile) {
                      final addresses =
                          profile?.addresses ?? const <SavedAddress>[];
                      if (addresses.isEmpty) {
                        return Text(
                          'No saved address found. Add one to continue.',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colorScheme.onSurface.withValues(alpha: 0.75),
                          ),
                        );
                      }

                      final selected = _selectedAddress;
                      if (selected == null) {
                        return const SizedBox.shrink();
                      }

                      final addressLine = selected.formattedAddress ??
                          '${selected.line1}, ${selected.city}';

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            selected.label,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            addressLine,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: colorScheme.onSurface.withValues(alpha: 0.8),
                            ),
                          ),
                        ],
                      );
                    },
                    loading: () => const SizedBox(
                      height: 48,
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    ),
                    error: (e, _) => Text(
                      'Failed to load profile: $e',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colorScheme.error,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                _SectionCard(
                  title: 'Schedule',
                  trailing: TextButton(
                    onPressed: _pickDate,
                    child: const Text('Pick date'),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.calendar_month, color: colorScheme.primary),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              _selectedDate == null
                                  ? 'Select a date'
                                  : MaterialLocalizations.of(context)
                                      .formatFullDate(_selectedDate!),
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      if (_isLoadingSlots)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 10),
                          child: LinearProgressIndicator(minHeight: 2),
                        )
                      else
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: _availableSlots.map((slot) {
                            final selected = _selectedTimeSlot?.id == slot.id;
                            return ChoiceChip(
                              label: Text(slot.label),
                              selected: selected,
                              onSelected: slot.isAvailable
                                  ? (_) {
                                      setState(() {
                                        _selectedTimeSlot = slot;
                                      });
                                    }
                                  : null,
                            );
                          }).toList(growable: false),
                        ),
                      if (!_isLoadingSlots && _availableSlots.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton.icon(
                            onPressed: _pickEarliestAvailableSlot,
                            icon: const Icon(Icons.flash_on_rounded),
                            label: const Text('Pick earliest slot'),
                          ),
                        ),
                      ],
                      if (!_isLoadingSlots && _availableSlots.isEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 10),
                          child: Text(
                            'No time slots available.',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: colorScheme.onSurface.withValues(alpha: 0.75),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                CategoryCheckoutSection(
                  serviceCategory: widget.items.isNotEmpty
                      ? widget.items.first.serviceCategory
                      : null,
                ),
                const SizedBox(height: 12),
                _SectionCard(
                  title: 'Payment',
                  child: _PaymentMethodSection(
                    selected: _paymentMethod,
                    onSelected: (method) {
                      setState(() {
                        _paymentMethod = method;
                      });
                    },
                  ),
                ),
                const SizedBox(height: 12),
                _SectionCard(
                  title: 'Coupons',
                  child: Column(
                    children: [
                      _CouponTile(
                        title: 'Save ₹64 with free delivery',
                        subtitle: 'Renew Gold at ₹30 for 3 months',
                        applied: _appliedCoupon == _CheckoutCoupon.save64,
                        onApply: () {
                          setState(() {
                            _appliedCoupon = _appliedCoupon == _CheckoutCoupon.save64
                                ? null
                                : _CheckoutCoupon.save64;
                          });
                        },
                      ),
                      const SizedBox(height: 10),
                      _CouponTile(
                        title: "Save ₹100 with 'TRYNEW'",
                        subtitle: 'View all coupons',
                        applied: _appliedCoupon == _CheckoutCoupon.save100,
                        onApply: () {
                          setState(() {
                            _appliedCoupon = _appliedCoupon == _CheckoutCoupon.save100
                                ? null
                                : _CheckoutCoupon.save100;
                          });
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                _SectionCard(
                  title: 'Bill details',
                  trailing: TextButton.icon(
                    onPressed: () => _copyBillSummary(totals),
                    icon: const Icon(Icons.copy_rounded, size: 16),
                    label: const Text('Copy'),
                  ),
                  child: Column(
                    children: [
                      _BillRow(label: 'Item total', value: totals.subtotal),
                      const SizedBox(height: 10),
                      _BillRow(label: 'GST (18%)', value: totals.gst),
                      const SizedBox(height: 10),
                      _BillRow(label: 'Platform fee', value: totals.platformFee),
                      if (totals.discount > 0) ...[
                        const SizedBox(height: 10),
                        _BillRow(
                          label: 'Discount',
                          value: -totals.discount,
                          isDiscount: true,
                        ),
                      ],
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 12),
                        child: Divider(height: 1),
                      ),
                      _BillRow(
                        label: 'Total payable',
                        value: totals.total,
                        isTotal: true,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        Positioned(
          left: horizontalInset,
          right: horizontalInset,
          bottom: 16 + bottomInset,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 980),
              child: _FloatingCheckoutBar(
                visible: _showFloatingBar,
                isLoading: _isProcessing,
                enabled: _canPlaceOrder,
                total: totals.total,
                paymentTitle: paymentInfo.title,
                paymentSubtitle: paymentInfo.subtitle,
                onTapPayment: _showPaymentMethodPicker,
                onPressed: _placeOrder,
              ),
            ),
          ),
        ),
        Positioned.fill(
          child: _BookedOverlay(visible: _showBookedOverlay),
        ),
      ],
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.child,
    this.trailing,
  });

  final String title;
  final Widget child;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      elevation: 0,
      color: colorScheme.surfaceContainerHighest,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                if (trailing != null) trailing!,
              ],
            ),
            const SizedBox(height: 12),
            child,
          ],
        ),
      ),
    );
  }
}

class _BillRow extends StatelessWidget {
  const _BillRow({
    required this.label,
    required this.value,
    this.isTotal = false,
    this.isDiscount = false,
  });

  final String label;
  final double value;
  final bool isTotal;
  final bool isDiscount;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final labelStyle = isTotal
        ? theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w900)
        : theme.textTheme.bodyMedium?.copyWith(
            color: colorScheme.onSurface.withValues(alpha: 0.78),
            fontWeight: FontWeight.w700,
          );

    final valueStyle = isTotal
        ? theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w900)
        : theme.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w800,
            color: isDiscount ? colorScheme.primary : null,
          );

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: labelStyle),
        Text(
          value < 0
              ? '-₹${value.abs().toStringAsFixed(0)}'
              : '₹${value.toStringAsFixed(0)}',
          style: valueStyle,
        ),
      ],
    );
  }
}

class _FloatingCheckoutBar extends StatefulWidget {
  const _FloatingCheckoutBar({
    required this.visible,
    required this.enabled,
    required this.isLoading,
    required this.total,
    required this.paymentTitle,
    required this.paymentSubtitle,
    required this.onTapPayment,
    required this.onPressed,
  });

  final bool visible;
  final bool enabled;
  final bool isLoading;
  final double total;
  final String paymentTitle;
  final String paymentSubtitle;
  final VoidCallback onTapPayment;
  final VoidCallback onPressed;

  @override
  State<_FloatingCheckoutBar> createState() => _FloatingCheckoutBarState();
}

class _FloatingCheckoutBarState extends State<_FloatingCheckoutBar> {
  bool _pulse = false;

  Future<void> _handlePlaceOrder() async {
    if (!widget.enabled || widget.isLoading) return;
    HapticFeedback.mediumImpact();

    setState(() => _pulse = true);
    await Future.delayed(const Duration(milliseconds: 90));
    if (!mounted) return;
    setState(() => _pulse = false);

    widget.onPressed();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return AnimatedSlide(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOut,
      offset: widget.visible ? Offset.zero : const Offset(0, 0.25),
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 160),
        opacity: widget.visible ? 1 : 0,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: Material(
              type: MaterialType.transparency,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: colorScheme.surface.withValues(alpha: 0.82),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: colorScheme.outlineVariant.withValues(alpha: 0.6),
                    width: 1,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.12),
                      blurRadius: 18,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        borderRadius: BorderRadius.circular(14),
                        onTap: widget.onTapPayment,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 4,
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'PAY USING',
                                style: theme.textTheme.labelMedium?.copyWith(
                                  color: colorScheme.onSurface
                                      .withValues(alpha: 0.65),
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      widget.paymentTitle,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: theme.textTheme.titleSmall?.copyWith(
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                  ),
                                  Icon(
                                    Icons.keyboard_arrow_up,
                                    size: 18,
                                    color: colorScheme.onSurface
                                        .withValues(alpha: 0.75),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 2),
                              Text(
                                widget.paymentSubtitle,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.labelMedium?.copyWith(
                                  color: colorScheme.onSurface
                                      .withValues(alpha: 0.7),
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Padding(
                      padding: const EdgeInsets.only(right: 10),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            '₹${widget.total.toStringAsFixed(0)}',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          Text(
                            'TOTAL',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color:
                                  colorScheme.onSurface.withValues(alpha: 0.65),
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                    FilledButton(
                      onPressed: widget.enabled ? _handlePlaceOrder : null,
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 12,
                        ),
                      ),
                      child: AnimatedScale(
                        duration: const Duration(milliseconds: 90),
                        curve: Curves.easeOut,
                        scale: _pulse ? 0.96 : 1.0,
                        child: widget.isLoading
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Text(
                                'Place order',
                                style: TextStyle(fontWeight: FontWeight.w800),
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PaymentMethodSection extends StatelessWidget {
  const _PaymentMethodSection({
    required this.selected,
    required this.onSelected,
  });

  final _CheckoutPaymentMethod selected;
  final ValueChanged<_CheckoutPaymentMethod> onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    Text heading(String text) {
      return Text(
        text,
        style: theme.textTheme.labelLarge?.copyWith(
          letterSpacing: 1.2,
          color: colorScheme.onSurface.withValues(alpha: 0.55),
          fontWeight: FontWeight.w900,
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        heading('RECOMMENDED'),
        const SizedBox(height: 10),
        _PaymentMethodTile(
          title: 'Google Pay UPI',
          leading: const Icon(Icons.account_balance_wallet_outlined),
          selected: selected == _CheckoutPaymentMethod.googlePayUpi,
          onTap: () => onSelected(_CheckoutPaymentMethod.googlePayUpi),
        ),
        const SizedBox(height: 6),
        _PaymentMethodTile(
          title: 'PhonePe UPI',
          leading: const Icon(Icons.account_balance_wallet_outlined),
          selected: selected == _CheckoutPaymentMethod.phonePeUpi,
          onTap: () => onSelected(_CheckoutPaymentMethod.phonePeUpi),
        ),
        const SizedBox(height: 6),
        _PaymentMethodTile(
          title: 'Amazon Pay UPI',
          leading: const Icon(Icons.account_balance_wallet_outlined),
          selected: selected == _CheckoutPaymentMethod.amazonPayUpi,
          onTap: () => onSelected(_CheckoutPaymentMethod.amazonPayUpi),
        ),
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 12),
          child: Divider(height: 1),
        ),
        heading('CARDS'),
        const SizedBox(height: 10),
        _PaymentMethodTile(
          title: 'Add credit or debit cards',
          leading: const Icon(Icons.credit_card_outlined),
          selected: selected == _CheckoutPaymentMethod.addCard,
          onTap: () => onSelected(_CheckoutPaymentMethod.addCard),
          trailing: Icon(
            Icons.add,
            color: colorScheme.onSurface.withValues(alpha: 0.7),
          ),
          showChevron: false,
        ),
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 12),
          child: Divider(height: 1),
        ),
        heading('PAY BY ANY UPI APP'),
        const SizedBox(height: 10),
        _PaymentMethodTile(
          title: 'Add new UPI ID',
          leading: const Icon(Icons.qr_code_2_outlined),
          selected: selected == _CheckoutPaymentMethod.addUpiId,
          onTap: () => onSelected(_CheckoutPaymentMethod.addUpiId),
          trailing: Icon(
            Icons.add,
            color: colorScheme.onSurface.withValues(alpha: 0.7),
          ),
          showChevron: false,
        ),
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 12),
          child: Divider(height: 1),
        ),
        heading('WALLETS'),
        const SizedBox(height: 10),
        _PaymentMethodTile(
          title: 'Amazon Pay Balance',
          leading: const Icon(Icons.account_balance_outlined),
          selected: selected == _CheckoutPaymentMethod.addWallet,
          onTap: () => onSelected(_CheckoutPaymentMethod.addWallet),
          trailing: Icon(
            Icons.add,
            color: colorScheme.onSurface.withValues(alpha: 0.7),
          ),
          showChevron: false,
        ),
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 12),
          child: Divider(height: 1),
        ),
        _PaymentMethodTile(
          title: 'Pay after service',
          subtitle: 'UPI/Cash',
          leading: const Icon(Icons.payments_outlined),
          selected: selected == _CheckoutPaymentMethod.payAfterService,
          onTap: () => onSelected(_CheckoutPaymentMethod.payAfterService),
        ),
      ],
    );
  }
}

class _PaymentMethodTile extends StatelessWidget {
  const _PaymentMethodTile({
    required this.title,
    required this.leading,
    required this.selected,
    required this.onTap,
    this.subtitle,
    this.trailing,
    this.showChevron = true,
  });

  final String title;
  final String? subtitle;
  final Widget leading;
  final bool selected;
  final VoidCallback onTap;
  final Widget? trailing;
  final bool showChevron;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: selected
              ? colorScheme.primary.withValues(alpha: 0.08)
              : colorScheme.surface.withValues(alpha: 0.0),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected
                ? colorScheme.primary.withValues(alpha: 0.35)
                : colorScheme.outlineVariant.withValues(alpha: 0.45),
            width: 1,
          ),
        ),
        child: Row(
          children: [
            IconTheme(
              data: IconThemeData(
                color: selected
                    ? colorScheme.primary
                    : colorScheme.onSurface.withValues(alpha: 0.75),
              ),
              child: leading,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle!,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: colorScheme.onSurface.withValues(alpha: 0.65),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (trailing != null) ...[
              const SizedBox(width: 10),
              trailing!,
            ] else if (showChevron) ...[
              const SizedBox(width: 10),
              Icon(
                Icons.chevron_right,
                color: colorScheme.onSurface.withValues(alpha: 0.65),
              ),
            ],
            if (selected) ...[
              const SizedBox(width: 10),
              Icon(
                Icons.check_circle,
                color: colorScheme.primary,
                size: 20,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _BookedOverlay extends StatelessWidget {
  const _BookedOverlay({required this.visible});

  final bool visible;

  @override
  Widget build(BuildContext context) {
    return _BookedOverlayAnimated(visible: visible);
  }
}

class _BookedOverlayAnimated extends StatefulWidget {
  const _BookedOverlayAnimated({required this.visible});

  final bool visible;

  @override
  State<_BookedOverlayAnimated> createState() => _BookedOverlayAnimatedState();
}

class _BookedOverlayAnimatedState extends State<_BookedOverlayAnimated>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  late final Animation<double> _cardScale;
  late final Animation<double> _cardOpacity;
  late final Animation<double> _checkProgress;
  late final Animation<double> _ripple;
  late final Animation<Offset> _textSlide;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );

    final curve = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    _cardScale = Tween<double>(begin: 0.94, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.elasticOut),
    );
    _cardOpacity = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _controller, curve: const Interval(0.0, 0.25)),
    );
    _checkProgress = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _controller, curve: const Interval(0.15, 0.75)),
    );
    _ripple = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _controller, curve: const Interval(0.05, 0.9)),
    );
    _textSlide = Tween<Offset>(
      begin: const Offset(0, 0.12),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: curve, curve: const Interval(0.18, 0.55)));

    if (widget.visible) {
      _controller.forward(from: 0);
    }
  }

  @override
  void didUpdateWidget(covariant _BookedOverlayAnimated oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!oldWidget.visible && widget.visible) {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return IgnorePointer(
      ignoring: !widget.visible,
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 140),
        opacity: widget.visible ? 1 : 0,
        child: Container(
          color: Colors.black.withValues(alpha: 0.35),
          alignment: Alignment.center,
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, _) {
              return Transform.scale(
                scale: _cardScale.value,
                child: Opacity(
                  opacity: _cardOpacity.value,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 22, vertical: 18),
                    decoration: BoxDecoration(
                      color: colorScheme.surface,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: colorScheme.outlineVariant.withValues(alpha: 0.6),
                        width: 1,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(
                          width: 38,
                          height: 38,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              CustomPaint(
                                size: const Size(38, 38),
                                painter: _SuccessRipplePainter(
                                  color: colorScheme.primary,
                                  t: _ripple.value,
                                ),
                              ),
                              Container(
                                width: 34,
                                height: 34,
                                decoration: BoxDecoration(
                                  color: colorScheme.primary
                                      .withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: CustomPaint(
                                  painter: _CheckmarkPainter(
                                    color: colorScheme.primary,
                                    t: _checkProgress.value,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        SlideTransition(
                          position: _textSlide,
                          child: FadeTransition(
                            opacity: CurvedAnimation(
                              parent: _controller,
                              curve: const Interval(0.18, 0.55),
                            ),
                            child: Text(
                              'Booked',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _CheckmarkPainter extends CustomPainter {
  _CheckmarkPainter({required this.color, required this.t});

  final Color color;
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    if (t <= 0) return;

    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // Simple two-segment check: A -> B -> C
    final a = Offset(size.width * 0.30, size.height * 0.52);
    final b = Offset(size.width * 0.44, size.height * 0.66);
    final c = Offset(size.width * 0.72, size.height * 0.38);

    final path = Path()..moveTo(a.dx, a.dy);
    final firstLen = (b - a).distance;
    final secondLen = (c - b).distance;
    final totalLen = firstLen + secondLen;
    final drawLen = totalLen * t.clamp(0.0, 1.0);

    if (drawLen <= firstLen) {
      final p = Offset.lerp(a, b, drawLen / firstLen) ?? b;
      path.lineTo(p.dx, p.dy);
    } else {
      path.lineTo(b.dx, b.dy);
      final remaining = drawLen - firstLen;
      final p = Offset.lerp(b, c, (remaining / secondLen).clamp(0.0, 1.0)) ?? c;
      path.lineTo(p.dx, p.dy);
    }

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _CheckmarkPainter oldDelegate) {
    return oldDelegate.t != t || oldDelegate.color != color;
  }
}

class _SuccessRipplePainter extends CustomPainter {
  _SuccessRipplePainter({required this.color, required this.t});

  final Color color;
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    if (t <= 0) return;

    final center = Offset(size.width / 2, size.height / 2);
    final r = (size.shortestSide * 0.48) * t;
    final alpha = (1.0 - t).clamp(0.0, 1.0);

    final paint = Paint()
      ..color = color.withValues(alpha: 0.22 * alpha)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    canvas.drawCircle(center, r, paint);
  }

  @override
  bool shouldRepaint(covariant _SuccessRipplePainter oldDelegate) {
    return oldDelegate.t != t || oldDelegate.color != color;
  }
}

class _PaymentMethodPickerSheet extends StatefulWidget {
  const _PaymentMethodPickerSheet({required this.selected});

  final _CheckoutPaymentMethod selected;

  @override
  State<_PaymentMethodPickerSheet> createState() =>
      _PaymentMethodPickerSheetState();
}

class _PaymentMethodPickerSheetState extends State<_PaymentMethodPickerSheet> {
  late _CheckoutPaymentMethod _selected = widget.selected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Material(
      color: colorScheme.surface,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Pay using',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 12),
              Flexible(
                child: SingleChildScrollView(
                  child: _PaymentMethodSection(
                    selected: _selected,
                    onSelected: (method) {
                      setState(() => _selected = method);
                      Navigator.of(context).pop(method);
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CouponTile extends StatelessWidget {
  const _CouponTile({
    required this.title,
    required this.subtitle,
    required this.applied,
    required this.onApply,
  });

  final String title;
  final String subtitle;
  final bool applied;
  final VoidCallback onApply;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: colorScheme.outlineVariant.withValues(alpha: 0.45),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurface.withValues(alpha: 0.7),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          OutlinedButton(
            onPressed: onApply,
            child: Text(
              applied ? 'APPLIED' : 'APPLY',
              style: const TextStyle(fontWeight: FontWeight.w900),
            ),
          ),
        ],
      ),
    );
  }
}

