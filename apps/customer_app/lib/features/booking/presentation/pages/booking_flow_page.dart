import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:latlong2/latlong.dart';

import 'package:customer_app/features/location/presentation/pages/location_picker_page.dart';

import '../../../../shared/theme/theme.dart' show HomigoeHaptics;

/// Represents a booking request populated from the booking modal.
class BookingRequest {
  BookingRequest({
    required this.serviceId,
    required this.serviceName,
    required this.date,
    required this.timeOfDay,
    required this.address,
    this.coordinate,
  });

  final String serviceId;
  final String serviceName;
  final DateTime date;
  final Duration timeOfDay;
  final String address;
  final LatLng? coordinate;

  String get formattedDate => _formatDate(date);

  String get formattedTime => _formatTime(timeOfDay);
}

/// A Cupertino-style modal sheet for creating a booking.
class BookingSheet extends StatefulWidget {
  const BookingSheet({
    super.key,
    required this.serviceId,
    required this.serviceName,
    this.suggestedAddress,
  });

  final String serviceId;
  final String serviceName;
  final String? suggestedAddress;

  static Future<BookingRequest?> show(
    BuildContext context, {
    required String serviceId,
    required String serviceName,
    String? suggestedAddress,
  }) {
    return showCupertinoModalPopup<BookingRequest>(
  context: context,
  barrierColor: CupertinoColors.black.withValues(alpha: 0.25),
      builder: (_) => BookingSheet(
        serviceId: serviceId,
        serviceName: serviceName,
        suggestedAddress: suggestedAddress,
      ),
    );
  }

  @override
  State<BookingSheet> createState() => _BookingSheetState();
}

class _BookingSheetState extends State<BookingSheet> {
  DateTime? _selectedDate;
  Duration? _selectedTime;
  late final TextEditingController _addressController;
  LatLng? _selectedCoordinate;

  @override
  void initState() {
    super.initState();
    _addressController = TextEditingController(text: widget.suggestedAddress ?? '');
  }

  @override
  void dispose() {
    _addressController.dispose();
    super.dispose();
  }

  bool get _isValid =>
      _selectedDate != null &&
      _selectedTime != null &&
      _addressController.text.trim().isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final textTheme = CupertinoTheme.of(context).textTheme;

    return SafeArea(
      top: false,
      bottom: false,
      child: AnimatedPadding(
        duration: const Duration(milliseconds: 250),
        padding: EdgeInsets.only(bottom: bottomInset),
        curve: Curves.easeOutCubic,
        child: Align(
          alignment: Alignment.bottomCenter,
          child: FractionallySizedBox(
            heightFactor: 0.85,
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
              child: CupertinoPopupSurface(
                child: Column(
                  children: [
                    _buildNavigationBar(textTheme),
                    Expanded(
                      child: CupertinoScrollbar(
                        child: ListView(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          children: [
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    widget.serviceName,
                                    style: textTheme.navLargeTitleTextStyle.copyWith(fontSize: 24),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    'Let’s lock in the perfect slot for your pro.',
                                    style: textTheme.textStyle.copyWith(
                                      color: CupertinoColors.secondaryLabel,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            CupertinoFormSection.insetGrouped(
                              header: const Text('Schedule'),
                              children: [
                                _buildPickerRow(
                                  label: 'Date',
                                  value: _selectedDate != null
                                      ? _selectedDate!.formattedLabel
                                      : 'Select date',
                                  onTap: _handleSelectDate,
                                ),
                                _buildPickerRow(
                                  label: 'Time',
                                  value: _selectedTime != null
                                      ? _formatTime(_selectedTime!)
                                      : 'Choose time',
                                  onTap: _handleSelectTime,
                                ),
                              ],
                            ),
                            CupertinoFormSection.insetGrouped(
                              header: const Text('Service location'),
                              children: [
                                CupertinoFormRow(
                                  prefix: const Text('Address'),
                                  padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 16, 8),
                                  child: CupertinoTextField(
                                    controller: _addressController,
                                    placeholder: 'Apartment, street, landmark…',
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                    maxLines: 2,
                                    decoration: BoxDecoration(
                                      color: CupertinoColors.systemGrey6,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    onChanged: (_) => setState(() {
                                      _selectedCoordinate = null;
                                    }),
                                  ),
                                ),
                                CupertinoFormRow(
                                  prefix: const Text('Map'),
                                  padding: const EdgeInsetsDirectional.fromSTEB(16, 4, 16, 12),
                                  child: CupertinoButton.filled(
                                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                                    onPressed: _handlePickOnMap,
                                    child: const Text('Drop a pin'),
                                  ),
                                ),
                                if (_selectedCoordinate != null)
                                  Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
                                    child: Text(
                                      'Lat: ${_selectedCoordinate!.latitude.toStringAsFixed(5)}, Lng: ${_selectedCoordinate!.longitude.toStringAsFixed(5)}',
                                      style: textTheme.textStyle.copyWith(
                                        fontSize: 14,
                                        color: CupertinoColors.secondaryLabel,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            CupertinoFormSection.insetGrouped(
                              header: const Text('Preferences'),
                              children: const [
                                CupertinoFormRow(
                                  prefix: Text('Notes'),
                                  child: Text('Add any entry instructions after confirming.'),
                                ),
                              ],
                            ),
                            const SizedBox(height: 24),
                          ],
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

  Widget _buildNavigationBar(CupertinoTextThemeData textTheme) {
    return CupertinoNavigationBar(
      middle: const Text('New booking'),
      leading: CupertinoButton(
        padding: EdgeInsets.zero,
        onPressed: () {
          HomigoeHaptics.lightImpact();
          Navigator.of(context).pop();
        },
        child: const Text('Cancel'),
      ),
      trailing: CupertinoButton(
        padding: EdgeInsets.zero,
        onPressed: _isValid ? _handleDone : null,
        child: Text(
          'Done',
          style: textTheme.textStyle.copyWith(
            color: _isValid ? CupertinoColors.activeBlue : CupertinoColors.inactiveGray,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  CupertinoFormRow _buildPickerRow({
    required String label,
    required String value,
    required Future<void> Function() onTap,
  }) {
    final theme = CupertinoTheme.of(context);
    return CupertinoFormRow(
      prefix: Text(label),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () async {
          await HomigoeHaptics.selectionChanged();
          await onTap();
        },
        child: Container(
          alignment: Alignment.centerRight,
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Text(
            value,
            style: theme.textTheme.textStyle.copyWith(
              color: value == 'Select date' || value == 'Choose time'
                  ? CupertinoColors.systemGrey
                  : CupertinoColors.label,
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _handleSelectDate() async {
    final initial = _selectedDate ?? DateTime.now().add(const Duration(hours: 2));
    final picked = await _showDatePicker(context, initialDate: initial);
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _handleSelectTime() async {
    final initial = _selectedTime ?? const Duration(hours: 10);
    final picked = await _showTimePicker(context, initialTime: initial);
    if (picked != null) {
      setState(() => _selectedTime = picked);
    }
  }

  void _handleDone() {
    if (!_isValid) {
      HapticFeedback.heavyImpact();
      return;
    }

    final request = BookingRequest(
      serviceId: widget.serviceId,
      serviceName: widget.serviceName,
      date: _selectedDate!,
      timeOfDay: _selectedTime!,
      address: _addressController.text.trim(),
      coordinate: _selectedCoordinate,
    );
    Navigator.of(context).pop(request);
  }

  Future<void> _handlePickOnMap() async {
    HomigoeHaptics.selectionChanged();
    final String? currentAddress = _addressController.text.trim().isEmpty
        ? null
        : _addressController.text.trim();

    final result = await LocationPickerPage.push(
      context,
      initialPosition: _selectedCoordinate,
      initialAddress: currentAddress,
    );

    if (!mounted || result == null) return;

    setState(() {
      _selectedCoordinate = result.coordinate;
      _addressController
        ..text = result.address
        ..selection = TextSelection.collapsed(offset: result.address.length);
    });
  }
}

Future<DateTime?> _showDatePicker(
  BuildContext context, {
  required DateTime initialDate,
}) {
  DateTime tempDate = initialDate;
  return showCupertinoModalPopup<DateTime>(
  context: context,
  barrierColor: CupertinoColors.black.withValues(alpha: 0.2),
    builder: (ctx) {
      return _PickerSheet(
        child: CupertinoDatePicker(
          mode: CupertinoDatePickerMode.date,
          initialDateTime: tempDate,
          minimumDate: DateTime.now().subtract(const Duration(days: 0)),
          maximumDate: DateTime.now().add(const Duration(days: 120)),
          onDateTimeChanged: (value) => tempDate = value,
        ),
        onDone: () => Navigator.of(ctx).pop(tempDate),
      );
    },
  );
}

Future<Duration?> _showTimePicker(
  BuildContext context, {
  required Duration initialTime,
}) {
  Duration tempTime = initialTime;
  return showCupertinoModalPopup<Duration>(
  context: context,
  barrierColor: CupertinoColors.black.withValues(alpha: 0.2),
    builder: (ctx) {
      return _PickerSheet(
        child: CupertinoDatePicker(
          use24hFormat: false,
          mode: CupertinoDatePickerMode.time,
          initialDateTime: DateTime(0).add(initialTime),
          minuteInterval: 15,
          onDateTimeChanged: (value) {
            tempTime = Duration(hours: value.hour, minutes: value.minute);
          },
        ),
        onDone: () => Navigator.of(ctx).pop(tempTime),
      );
    },
  );
}

class _PickerSheet extends StatelessWidget {
  const _PickerSheet({required this.child, required this.onDone});

  final Widget child;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.bottomCenter,
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        child: Container(
          color: CupertinoColors.systemGroupedBackground,
          height: 300,
          child: Column(
            children: [
              _PickerToolbar(onDone: onDone),
              Expanded(child: child),
            ],
          ),
        ),
      ),
    );
  }
}

class _PickerToolbar extends StatelessWidget {
  const _PickerToolbar({required this.onDone});

  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 44,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      alignment: Alignment.centerRight,
      decoration: const BoxDecoration(
        color: CupertinoColors.systemGrey5,
        border: Border(bottom: BorderSide(color: CupertinoColors.separator)),
      ),
      child: CupertinoButton(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        onPressed: () {
          HomigoeHaptics.selectionChanged();
          onDone();
        },
        child: const Text('Done'),
      ),
    );
  }
}

extension _DateFormatting on DateTime {
  String get formattedLabel => _formatDate(this);
}

String _formatDate(DateTime date) {
  final months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  final weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  final dayLabel = weekdays[date.weekday - 1];
  final monthLabel = months[date.month - 1];
  return '$dayLabel, $monthLabel ${date.day}';
}

String _formatTime(Duration duration) {
  final hours = duration.inHours;
  final minutes = duration.inMinutes.remainder(60);
  final period = hours >= 12 ? 'PM' : 'AM';
  final displayHours = hours % 12 == 0 ? 12 : hours % 12;
  final minuteString = minutes.toString().padLeft(2, '0');
  return '$displayHours:$minuteString $period';
}