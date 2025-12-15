import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';

import '../../domain/models/checkout_models.dart';

/// Schedule selection step for checkout (date and time slot)
class ScheduleSelectionStep extends StatelessWidget {
  final DateTime? selectedDate;
  final TimeSlot? selectedTimeSlot;
  final List<TimeSlot> availableTimeSlots;
  final ValueChanged<DateTime> onDateSelected;
  final ValueChanged<TimeSlot> onTimeSlotSelected;

  const ScheduleSelectionStep({
    super.key,
    required this.selectedDate,
    required this.selectedTimeSlot,
    required this.availableTimeSlots,
    required this.onDateSelected,
    required this.onTimeSlotSelected,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final now = DateTime.now();
    final firstDay = now;
    final lastDay = now.add(const Duration(days: 30));

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 16),
          Text(
            'Select Date',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: TableCalendar(
                firstDay: firstDay,
                lastDay: lastDay,
                focusedDay: selectedDate ?? now,
                selectedDayPredicate: (day) {
                  return selectedDate != null &&
                      isSameDay(selectedDate, day);
                },
                onDaySelected: (selectedDay, focusedDay) {
                  // Allow selecting today
                  if (selectedDay.year == now.year && selectedDay.month == now.month && selectedDay.day == now.day) {
                     onDateSelected(selectedDay);
                  } else if (selectedDay.isAfter(now)) {
                    onDateSelected(selectedDay);
                  }
                },
                calendarStyle: CalendarStyle(
                  todayDecoration: BoxDecoration(
                    color: theme.colorScheme.primaryContainer,
                    shape: BoxShape.circle,
                  ),
                  selectedDecoration: BoxDecoration(
                    color: theme.colorScheme.primary,
                    shape: BoxShape.circle,
                  ),
                  outsideDaysVisible: false,
                  weekendTextStyle: TextStyle(
                    color: theme.colorScheme.error,
                  ),
                ),
                headerStyle: HeaderStyle(
                  titleTextStyle: theme.textTheme.titleMedium!.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                  formatButtonVisible: false,
                  titleCentered: true,
                ),
                calendarBuilders: CalendarBuilders(
                  disabledBuilder: (context, day, focusedDay) {
                    return Center(
                      child: Text(
                        '${day.day}',
                        style: TextStyle(
                          color: theme.colorScheme.onSurface.withValues(alpha: 0.3),
                        ),
                      ),
                    );
                  },
                ),
                enabledDayPredicate: (day) {
                   return !day.isBefore(DateTime(now.year, now.month, now.day));
                },
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Select Time Slot',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          if (selectedDate == null)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(
                'Please select a date first',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                  fontStyle: FontStyle.italic,
                ),
              ),
            )
          else ...[
            const SizedBox(height: 12),
            _buildTimeSlots(context, theme),
          ],
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildTimeSlots(BuildContext context, ThemeData theme) {
    if (availableTimeSlots.isEmpty) {
       return Padding(
         padding: const EdgeInsets.all(8.0),
         child: Text("No slots available for this date."),
       );
    }

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: availableTimeSlots.map((slot) {
        final isSelected = selectedTimeSlot?.id == slot.id;
        
        return FilterChip(
          selected: isSelected,
          label: Text(slot.label),
          onSelected: slot.isAvailable
              ? (selected) {
                  if (selected) {
                    onTimeSlotSelected(slot);
                  }
                }
              : null,
          backgroundColor: slot.isAvailable
              ? null
              : theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
          selectedColor: theme.colorScheme.primaryContainer,
          checkmarkColor: theme.colorScheme.onPrimaryContainer,
          labelStyle: TextStyle(
            color: !slot.isAvailable
                ? theme.colorScheme.onSurface.withValues(alpha: 0.38)
                : isSelected
                    ? theme.colorScheme.onPrimaryContainer
                    : theme.colorScheme.onSurface,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 8,
          ),
        );
      }).toList(),
    );
  }
}
