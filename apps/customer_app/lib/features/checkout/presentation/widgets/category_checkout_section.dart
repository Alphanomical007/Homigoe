import 'package:flutter/material.dart';

/// Category-aware checkout section that shows unique options based on the
/// service category. Manages its own state — drop it anywhere in a ListView.
class CategoryCheckoutSection extends StatefulWidget {
  const CategoryCheckoutSection({super.key, required this.serviceCategory});

  final String? serviceCategory;

  @override
  State<CategoryCheckoutSection> createState() =>
      _CategoryCheckoutSectionState();
}

class _CategoryCheckoutSectionState extends State<CategoryCheckoutSection> {
  // ── Shared state ──
  String _deliverySpeed = 'express';
  bool _leaveAtDoor = false;
  String _urgency = 'regular';
  String _vehicleType = 'sedan';
  String _homeSize = '2BHK';
  int _ticketCount = 1;
  String _seatPref = 'any';
  int _guestCount = 2;
  final _notesCtrl = TextEditingController();

  @override
  void dispose() {
    _notesCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cat = widget.serviceCategory;
    if (cat == null || cat.isEmpty) return const SizedBox.shrink();

    final theme = Theme.of(context);

    const deliveryCats = {'grocery', 'food-delivery', 'medicine'};
    const homeServiceCats = {
      'cleaning', 'electrician', 'plumber', 'carpentry', 'painting',
      'appliance-repair',
    };
    const vehicleCats = {'auto-care', 'mobility'};

    if (deliveryCats.contains(cat)) return _deliverySection(theme, cat);
    if (cat == 'entertainment') return _eventSection(theme);
    if (cat == 'dineout') return _diningSection(theme);
    if (homeServiceCats.contains(cat)) return _homeServiceSection(theme, cat);
    if (vehicleCats.contains(cat)) return _vehicleSection(theme);
    return _generalSection(theme);
  }

  // ──────────────────────── DELIVERY ──────────────────────────────

  Widget _deliverySection(ThemeData theme, String cat) {
    final isGrocery = cat == 'grocery';
    return _card(
      theme,
      title: isGrocery ? 'Delivery Preferences' : 'Delivery Options',
      children: [
        _radioOption(
          theme,
          groupValue: _deliverySpeed,
          value: 'express',
          title: isGrocery ? 'Express (10 min)' : 'Express Delivery',
          subtitle: isGrocery ? 'Priority delivery' : 'Fastest option',
          icon: Icons.flash_on,
          iconColor: Colors.amber,
          onChanged: (v) => setState(() => _deliverySpeed = v),
        ),
        _radioOption(
          theme,
          groupValue: _deliverySpeed,
          value: 'standard',
          title: 'Standard',
          subtitle: cat == 'medicine' ? '30-45 minutes' : '25-35 minutes',
          icon: Icons.schedule,
          iconColor: Colors.grey,
          onChanged: (v) => setState(() => _deliverySpeed = v),
        ),
        if (isGrocery)
          SwitchListTile(
            value: _leaveAtDoor,
            onChanged: (v) => setState(() => _leaveAtDoor = v),
            title: const Text('Leave at door',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
            contentPadding: EdgeInsets.zero,
            dense: true,
          ),
        const SizedBox(height: 4),
        _notesField(
          cat == 'food-delivery'
              ? 'Cooking instructions, allergies...'
              : 'Delivery instructions...',
        ),
      ],
    );
  }

  // ──────────────────────── EVENTS ────────────────────────────────

  Widget _eventSection(ThemeData theme) {
    return _card(
      theme,
      title: 'Booking Details',
      children: [
        _stepper(
          theme,
          icon: Icons.confirmation_num_outlined,
          label: 'Number of Tickets',
          value: _ticketCount,
          min: 1,
          max: 10,
          onChanged: (v) => setState(() => _ticketCount = v),
        ),
        const SizedBox(height: 14),
        Text('Seat Preference',
            style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Colors.grey[600])),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: ['Any', 'Balcony', 'Mezzanine', 'Stalls', 'VIP']
              .map((seat) {
            final key = seat.toLowerCase();
            return ChoiceChip(
              label: Text(seat),
              selected: _seatPref == key,
              onSelected: (_) => setState(() => _seatPref = key),
            );
          }).toList(),
        ),
      ],
    );
  }

  // ──────────────────────── DINING ────────────────────────────────

  Widget _diningSection(ThemeData theme) {
    return _card(
      theme,
      title: 'Reservation Details',
      children: [
        _stepper(
          theme,
          icon: Icons.people_outline,
          label: 'Number of Guests',
          value: _guestCount,
          min: 1,
          max: 20,
          onChanged: (v) => setState(() => _guestCount = v),
        ),
        const SizedBox(height: 12),
        _notesField('Special requests, dietary preferences...'),
      ],
    );
  }

  // ──────────────────────── HOME SERVICES ─────────────────────────

  Widget _homeServiceSection(ThemeData theme, String cat) {
    return _card(
      theme,
      title: 'Service Details',
      children: [
        if (cat == 'cleaning') ...[
          Text('Home Size',
              style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey[600])),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: ['1BHK', '2BHK', '3BHK', '4BHK+'].map((size) {
              return ChoiceChip(
                label: Text(size),
                selected: _homeSize == size,
                onSelected: (_) => setState(() => _homeSize = size),
              );
            }).toList(),
          ),
          const SizedBox(height: 14),
        ],
        Text('Priority',
            style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Colors.grey[600])),
        const SizedBox(height: 8),
        _radioOption(
          theme,
          groupValue: _urgency,
          value: 'regular',
          title: 'Regular',
          subtitle: 'Standard scheduling',
          icon: Icons.schedule,
          iconColor: Colors.grey,
          onChanged: (v) => setState(() => _urgency = v),
        ),
        _radioOption(
          theme,
          groupValue: _urgency,
          value: 'urgent',
          title: 'Urgent (+\u20B950)',
          subtitle: 'Priority dispatch',
          icon: Icons.bolt,
          iconColor: Colors.orange,
          onChanged: (v) => setState(() => _urgency = v),
        ),
        const SizedBox(height: 8),
        _notesField(_homeServiceHint(cat)),
      ],
    );
  }

  String _homeServiceHint(String cat) {
    switch (cat) {
      case 'electrician':
        return 'Describe the electrical issue...';
      case 'plumber':
        return 'Describe the plumbing issue...';
      case 'carpentry':
        return 'Describe the work needed...';
      case 'painting':
        return 'Rooms, area size, paint preferences...';
      default:
        return 'Additional notes or instructions...';
    }
  }

  // ──────────────────────── VEHICLE ───────────────────────────────

  Widget _vehicleSection(ThemeData theme) {
    return _card(
      theme,
      title: 'Vehicle Details',
      children: [
        Text('Vehicle Type',
            style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Colors.grey[600])),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children:
              ['2-Wheeler', 'Hatchback', 'Sedan', 'SUV'].map((type) {
            final key = type.toLowerCase();
            return ChoiceChip(
              label: Text(type),
              selected: _vehicleType == key,
              onSelected: (_) => setState(() => _vehicleType = key),
            );
          }).toList(),
        ),
        const SizedBox(height: 12),
        _notesField('Vehicle number, additional details...'),
      ],
    );
  }

  // ──────────────────────── GENERAL ──────────────────────────────

  Widget _generalSection(ThemeData theme) {
    return _card(
      theme,
      title: 'Additional Notes',
      children: [
        _notesField('Special requests or instructions...'),
      ],
    );
  }

  // ──────────────────────── SHARED BUILDERS ──────────────────────

  Widget _card(ThemeData theme,
      {required String title, required List<Widget> children}) {
    return Card(
      elevation: 0,
      color: theme.colorScheme.surfaceContainerHighest,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title,
                style: theme.textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w900)),
            const SizedBox(height: 12),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _radioOption(
    ThemeData theme, {
    required String groupValue,
    required String value,
    required String title,
    required String subtitle,
    required IconData icon,
    required Color iconColor,
    required ValueChanged<String> onChanged,
  }) {
    final selected = groupValue == value;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => onChanged(value),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected
                  ? theme.colorScheme.primary
                  : theme.dividerColor,
            ),
            color: selected
                ? theme.colorScheme.primary.withValues(alpha: 0.06)
                : null,
          ),
          child: Row(
            children: [
              Icon(icon, color: iconColor, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: const TextStyle(
                            fontWeight: FontWeight.w700, fontSize: 13)),
                    Text(subtitle,
                        style: TextStyle(
                            fontSize: 11, color: Colors.grey[600])),
                  ],
                ),
              ),
              if (selected)
                Icon(Icons.check_circle,
                    color: theme.colorScheme.primary, size: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _stepper(
    ThemeData theme, {
    required IconData icon,
    required String label,
    required int value,
    required int min,
    required int max,
    required ValueChanged<int> onChanged,
  }) {
    return Row(
      children: [
        Icon(icon, size: 20),
        const SizedBox(width: 10),
        Expanded(
          child: Text(label,
              style:
                  const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
        ),
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: theme.dividerColor),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                icon: const Icon(Icons.remove, size: 16),
                onPressed: value > min ? () => onChanged(value - 1) : null,
                constraints:
                    const BoxConstraints(minWidth: 32, minHeight: 32),
                padding: EdgeInsets.zero,
              ),
              Text('$value',
                  style: const TextStyle(
                      fontWeight: FontWeight.w800, fontSize: 15)),
              IconButton(
                icon: const Icon(Icons.add, size: 16),
                onPressed: value < max ? () => onChanged(value + 1) : null,
                constraints:
                    const BoxConstraints(minWidth: 32, minHeight: 32),
                padding: EdgeInsets.zero,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _notesField(String hint) {
    return TextField(
      controller: _notesCtrl,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(fontSize: 13, color: Colors.grey[400]),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        isDense: true,
      ),
      style: const TextStyle(fontSize: 13),
      maxLines: 2,
    );
  }
}
