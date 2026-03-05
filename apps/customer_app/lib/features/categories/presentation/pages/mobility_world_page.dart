import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/theme/theme.dart' show HomigoeHaptics;
import '../../domain/models/main_category.dart';
import '../../domain/models/service.dart';
import '../../../bookings/presentation/pages/active_order_tracking_page.dart';

/// Mobility world — Uber-style ride-hailing: pick location → choose ride → confirm → find driver.
/// No cart, no checkout — direct booking flow.
class MobilityWorldPage extends ConsumerStatefulWidget {
  final MainCategory mainCategory;
  const MobilityWorldPage({super.key, required this.mainCategory});
  @override
  ConsumerState<MobilityWorldPage> createState() => _MobilityWorldPageState();
}

class _MobilityWorldPageState extends ConsumerState<MobilityWorldPage>
    with SingleTickerProviderStateMixin {
  int _selectedSubIndex = 0;
  int _selectedRideIndex = -1;
  final _pickupController = TextEditingController(text: 'Current Location');
  final _dropController = TextEditingController();
  bool _isConfirming = false;
  late final AnimationController _pulseController;

  static const Color kTheme = Color(0xFF212121);
  static const Color kGreen = Color(0xFF1BA672);

  List<Service> get _services {
    final subs = widget.mainCategory.subCategories;
    if (subs.isEmpty) return [];
    return List<Service>.from(subs[_selectedSubIndex].services);
  }

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pickupController.dispose();
    _dropController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  double _estimateFare(Service s) {
    // Simulate Uber-style fare multiplier based on ride type
    final base = s.basePrice;
    final surge = 1.0 + (math.Random(s.name.hashCode).nextDouble() * 0.3);
    return (base * surge).roundToDouble();
  }

  String _estimateEta(Service s) {
    final mins = 3 + math.Random(s.id.hashCode).nextInt(12);
    return '$mins min';
  }

  void _confirmRide() async {
    if (_selectedRideIndex < 0 || _dropController.text.trim().isEmpty) return;
    setState(() => _isConfirming = true);
    HomigoeHaptics.heavyImpact();

    // Simulate booking creation delay
    await Future.delayed(const Duration(milliseconds: 1200));
    if (!mounted) return;

    // Navigate directly to tracking page (searching state) — bypasses cart/checkout entirely
    final fakeBookingId = 'ride_${DateTime.now().millisecondsSinceEpoch}';
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => ActiveOrderTrackingPage(bookingId: fakeBookingId),
        transitionsBuilder: (_, a, __, c) => FadeTransition(opacity: a, child: c),
        transitionDuration: const Duration(milliseconds: 400),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final subs = widget.mainCategory.subCategories;
    final services = _services;
    final hasDropLocation = _dropController.text.trim().isNotEmpty;
    final canConfirm = _selectedRideIndex >= 0 && hasDropLocation && !_isConfirming;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: cs.surface,
        body: Column(
          children: [
            // ── Top section: dark header with pickup/drop ──
            Container(
              decoration: BoxDecoration(
                color: kTheme,
                borderRadius: const BorderRadius.vertical(bottom: Radius.circular(24)),
                boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.15), blurRadius: 20, offset: const Offset(0, 8))],
              ),
              child: SafeArea(
                bottom: false,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // App bar
                    Padding(
                      padding: const EdgeInsets.fromLTRB(4, 4, 16, 0),
                      child: Row(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.arrow_back, color: Colors.white),
                            onPressed: () => Navigator.pop(context),
                          ),
                          Expanded(
                            child: Text(
                              widget.mainCategory.name,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.shield_outlined, color: Colors.white70, size: 14),
                                SizedBox(width: 4),
                                Text('Safety', style: TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w600)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 12),

                    // Pickup / Drop inputs — Uber style
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
                        ),
                        child: Row(
                          children: [
                            Column(
                              children: [
                                Container(width: 10, height: 10, decoration: const BoxDecoration(color: kGreen, shape: BoxShape.circle)),
                                Container(width: 1.5, height: 28, color: Colors.white24),
                                Container(
                                  width: 10, height: 10,
                                  decoration: BoxDecoration(
                                    color: Colors.orange[400],
                                    borderRadius: BorderRadius.circular(2),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                children: [
                                  TextField(
                                    controller: _pickupController,
                                    style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w500),
                                    decoration: InputDecoration(
                                      hintText: 'Pickup location',
                                      hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.4)),
                                      isDense: true,
                                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                      filled: true,
                                      fillColor: Colors.white.withValues(alpha: 0.06),
                                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
                                      suffixIcon: Icon(Icons.my_location, size: 16, color: kGreen),
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  TextField(
                                    controller: _dropController,
                                    style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w500),
                                    onChanged: (_) => setState(() {}),
                                    decoration: InputDecoration(
                                      hintText: 'Where to?',
                                      hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.4), fontWeight: FontWeight.w600, fontSize: 15),
                                      isDense: true,
                                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                      filled: true,
                                      fillColor: Colors.white.withValues(alpha: 0.06),
                                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
                                      suffixIcon: Icon(Icons.search, size: 18, color: Colors.white.withValues(alpha: 0.5)),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    // Quick tags row
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                      child: Row(
                        children: [
                          _quickTag(Icons.schedule, 'Schedule', cs),
                          const SizedBox(width: 8),
                          _quickTag(Icons.people_outline, 'Rentals', cs),
                          const SizedBox(width: 8),
                          _quickTag(Icons.local_shipping_outlined, 'Package', cs),
                          const SizedBox(width: 8),
                          _quickTag(Icons.card_giftcard, 'Offers', cs),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // ── Ride type tabs ──
            if (subs.length > 1)
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
                child: SizedBox(
                  height: 44,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: subs.length,
                    itemBuilder: (_, i) {
                      final sel = i == _selectedSubIndex;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(subs[i].name),
                          selected: sel,
                          onSelected: (_) {
                            setState(() { _selectedSubIndex = i; _selectedRideIndex = -1; });
                            HomigoeHaptics.selectionChanged();
                          },
                          selectedColor: kTheme,
                          labelStyle: TextStyle(
                            color: sel ? Colors.white : cs.onSurfaceVariant,
                            fontWeight: sel ? FontWeight.w700 : FontWeight.normal,
                            fontSize: 13,
                          ),
                          side: sel ? BorderSide.none : BorderSide(color: cs.outlineVariant),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                        ),
                      );
                    },
                  ),
                ),
              ),

            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
              child: Row(
                children: [
                  Text(
                    'CHOOSE A RIDE',
                    style: theme.textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: Colors.grey[600],
                      letterSpacing: 1.2,
                      fontSize: 12,
                    ),
                  ),
                  const Spacer(),
                  if (services.isNotEmpty)
                    Text(
                      '${services.length} options',
                      style: TextStyle(fontSize: 12, color: Colors.grey[500], fontWeight: FontWeight.w500),
                    ),
                ],
              ),
            ),

            // ── Ride option cards — tap to select (Uber style) ──
            Expanded(
              child: services.isNotEmpty
                  ? ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                      itemCount: services.length,
                      itemBuilder: (_, i) => _buildRideOptionCard(theme, cs, services[i], i),
                    )
                  : Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.directions_car_outlined, size: 64, color: Colors.grey[300]),
                          const SizedBox(height: 16),
                          Text('No rides available', style: theme.textTheme.titleMedium?.copyWith(color: Colors.grey[500])),
                        ],
                      ),
                    ),
            ),

            // ── Bottom confirm bar ──
            _buildConfirmBar(theme, cs, services, canConfirm),
          ],
        ),
      ),
    );
  }

  Widget _quickTag(IconData icon, String label, ColorScheme cs) {
    return Expanded(
      child: GestureDetector(
        onTap: () {
          HomigoeHaptics.selectionChanged();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('$label selected'), duration: const Duration(seconds: 1)),
          );
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            color: Colors.white.withValues(alpha: 0.08),
            border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
          ),
          child: Column(
            children: [
              Icon(icon, size: 18, color: Colors.white60),
              const SizedBox(height: 3),
              Text(label, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: Colors.white70)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRideOptionCard(ThemeData theme, ColorScheme cs, Service s, int index) {
    final isSelected = _selectedRideIndex == index;
    final fare = _estimateFare(s);
    final eta = _estimateEta(s);
    final hasRating = s.rating > 0 && s.reviewCount > 0;

    return GestureDetector(
      onTap: () {
        setState(() => _selectedRideIndex = index);
        HomigoeHaptics.selectionChanged();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOutCubic,
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isSelected ? kTheme.withValues(alpha: 0.06) : cs.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? kTheme : cs.outlineVariant.withValues(alpha: 0.3),
            width: isSelected ? 2 : 1,
          ),
          boxShadow: isSelected
              ? [BoxShadow(color: kTheme.withValues(alpha: 0.08), blurRadius: 12, offset: const Offset(0, 4))]
              : [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 6, offset: const Offset(0, 2))],
        ),
        child: Row(
          children: [
            // Vehicle image
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.network(
                s.imageUrl,
                width: 60,
                height: 60,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: isSelected ? kTheme.withValues(alpha: 0.08) : Colors.grey[100],
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(Icons.directions_car, color: isSelected ? kTheme : Colors.grey[400], size: 28),
                ),
              ),
            ),
            const SizedBox(width: 14),

            // Name, rating, ETA
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        s.name,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: isSelected ? kTheme : cs.onSurface,
                        ),
                      ),
                      if (s.isPopular) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.amber.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            'POPULAR',
                            style: TextStyle(fontSize: 8, fontWeight: FontWeight.w800, color: Colors.amber[800], letterSpacing: 0.5),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 3),
                  Row(
                    children: [
                      Icon(Icons.access_time, size: 12, color: Colors.grey[500]),
                      const SizedBox(width: 3),
                      Text(eta, style: TextStyle(fontSize: 12, color: Colors.grey[600], fontWeight: FontWeight.w500)),
                      if (hasRating) ...[
                        Text('  •  ', style: TextStyle(fontSize: 10, color: Colors.grey[400])),
                        Icon(Icons.star, size: 12, color: Colors.amber[700]),
                        const SizedBox(width: 2),
                        Text(s.rating.toStringAsFixed(1), style: TextStyle(fontSize: 12, color: Colors.grey[600])),
                      ],
                    ],
                  ),
                  if (s.description.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(
                        s.description,
                        style: TextStyle(fontSize: 11, color: Colors.grey[500]),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                ],
              ),
            ),

            // Fare
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '₹${fare.toStringAsFixed(0)}',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: isSelected ? kTheme : cs.onSurface,
                  ),
                ),
                Text(
                  'est. fare',
                  style: TextStyle(fontSize: 10, color: Colors.grey[500]),
                ),
              ],
            ),

            if (isSelected)
              Padding(
                padding: const EdgeInsets.only(left: 8),
                child: Icon(Icons.check_circle, color: kGreen, size: 22),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildConfirmBar(ThemeData theme, ColorScheme cs, List<Service> services, bool canConfirm) {
    final selectedService = _selectedRideIndex >= 0 && _selectedRideIndex < services.length
        ? services[_selectedRideIndex]
        : null;
    final fare = selectedService != null ? _estimateFare(selectedService) : 0.0;

    return Container(
      padding: EdgeInsets.fromLTRB(16, 12, 16, MediaQuery.of(context).padding.bottom + 12),
      decoration: BoxDecoration(
        color: cs.surface,
        border: Border(top: BorderSide(color: cs.outlineVariant.withValues(alpha: 0.3))),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, -4))],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (selectedService != null) ...[
            Row(
              children: [
                Icon(Icons.payments_outlined, size: 18, color: Colors.grey[600]),
                const SizedBox(width: 8),
                Text('Cash', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: cs.onSurface)),
                const SizedBox(width: 4),
                Icon(Icons.keyboard_arrow_down, size: 18, color: Colors.grey[500]),
                const Spacer(),
                if (_selectedRideIndex >= 0)
                  Text(
                    '₹${fare.toStringAsFixed(0)}',
                    style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                  ),
              ],
            ),
            const SizedBox(height: 10),
          ],
          SizedBox(
            width: double.infinity,
            height: 52,
            child: AnimatedBuilder(
              animation: _pulseController,
              builder: (context, child) {
                return FilledButton(
                  onPressed: canConfirm ? _confirmRide : null,
                  style: FilledButton.styleFrom(
                    backgroundColor: _isConfirming ? kGreen : kTheme,
                    disabledBackgroundColor: Colors.grey[300],
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  child: _isConfirming
                      ? Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)),
                            const SizedBox(width: 12),
                            Text('Finding your driver...', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15, color: Colors.white.withValues(alpha: 0.9))),
                          ],
                        )
                      : Text(
                          _selectedRideIndex < 0
                              ? 'Select a ride'
                              : (!hasDropLocation ? 'Enter destination' : 'Confirm ${selectedService?.name ?? 'Ride'}'),
                          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                        ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  bool get hasDropLocation => _dropController.text.trim().isNotEmpty;
}
