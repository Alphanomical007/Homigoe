import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:intl/intl.dart';
import '../../../../shared/theme/design_tokens.dart';
import '../../../authentication/domain/providers/auth_providers.dart';
import '../../../profile/data/services/provider_profile_service.dart';
import '../../../profile/domain/models/provider_profile.dart';

final providerProfileStreamProvider = StreamProvider.autoDispose<ProviderProfile?>((ref) {
  final providerId = ref.watch(currentProviderIdProvider);
  if (providerId.isEmpty) return Stream.value(null);
  return ProviderProfileService().watchProfile(providerId: providerId);
});

class SchedulePage extends ConsumerStatefulWidget {
  static const routeName = '/schedule';
  const SchedulePage({super.key});

  @override
  ConsumerState<SchedulePage> createState() => _SchedulePageState();
}

class _SchedulePageState extends ConsumerState<SchedulePage> {
  final ProviderProfileService _profileService = ProviderProfileService();
  
  // Calendar state
  CalendarFormat _calendarFormat = CalendarFormat.twoWeeks;
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;

  // Ordered days of week
  final List<String> _days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  @override
  Widget build(BuildContext context) {
    final profileAsync = ref.watch(providerProfileStreamProvider);
    final providerId = ref.watch(currentProviderIdProvider);

    return Scaffold(
      backgroundColor: DesignTokens.background,
      appBar: AppBar(
        backgroundColor: DesignTokens.surface,
        foregroundColor: DesignTokens.textHigh,
        title: Text('Schedule & Availability', style: DesignTokens.headlineSmall.copyWith(fontWeight: FontWeight.w600)),
        elevation: 0,
      ),
      body: SafeArea(
        child: profileAsync.when(
          data: (profile) {
            if (profile == null) {
              return const Center(child: Text('Profile not found'));
            }

            final availability = profile.availability;

            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _buildCalendar(),
                const SizedBox(height: 24),
                _buildSectionHeader('Weekly Availability'),
                const SizedBox(height: 8),
                Card(
                  color: DesignTokens.surface,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: Column(
                    children: _days.map((day) {
                      final isAvailable = availability[day] ?? false;
                      return Column(
                        children: [
                          SwitchListTile(
                            title: Text(day, style: DesignTokens.bodyMedium.copyWith(fontWeight: FontWeight.w500)),
                            value: isAvailable,
                            activeThumbColor: DesignTokens.primary,
                            onChanged: (value) => _updateAvailability(providerId, profile, day, value),
                          ),
                          if (day != _days.last)
                            const Divider(height: 1, indent: 16, endIndent: 16),
                        ],
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 24),
                _buildSectionHeader('Status'),
                const SizedBox(height: 8),
                Card(
                  color: DesignTokens.surface,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: SwitchListTile(
                    title: const Text('Go Online'),
                    subtitle: Text(
                      profile.isOnline ? 'You are visible to customers' : 'You are currently offline',
                      style: DesignTokens.bodySmall,
                    ),
                    value: profile.isOnline,
                    activeThumbColor: DesignTokens.success,
                    secondary: Icon(
                      Icons.circle,
                      color: profile.isOnline ? DesignTokens.success : DesignTokens.textDisabled,
                      size: 12,
                    ),
                    onChanged: (value) => _updateOnlineStatus(providerId, value),
                  ),
                ),
              ],
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stack) => Center(child: Text('Error: $error')),
        ),
      ),
    );
  }

  Widget _buildCalendar() {
    return Card(
      color: DesignTokens.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: TableCalendar(
          firstDay: DateTime.now().subtract(const Duration(days: 365)),
          lastDay: DateTime.now().add(const Duration(days: 365)),
          focusedDay: _focusedDay,
          calendarFormat: _calendarFormat,
          selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
          onDaySelected: (selectedDay, focusedDay) {
            setState(() {
              _selectedDay = selectedDay;
              _focusedDay = focusedDay;
            });
            // Here we would filter jobs by selectedDay
          },
          onFormatChanged: (format) {
            if (_calendarFormat != format) {
              setState(() => _calendarFormat = format);
            }
          },
          onPageChanged: (focusedDay) {
            _focusedDay = focusedDay;
          },
          eventLoader: (day) {
            // Mock events
            if (day.day % 2 == 0) return ['Job 1'];
            return [];
          },
          calendarStyle: CalendarStyle(
            todayDecoration: BoxDecoration(
              color: DesignTokens.primary.withValues(alpha: 0.5),
              shape: BoxShape.circle,
            ),
            selectedDecoration: const BoxDecoration(
              color: DesignTokens.primary,
              shape: BoxShape.circle,
            ),
            markerDecoration: const BoxDecoration(
              color: DesignTokens.secondary,
              shape: BoxShape.circle,
            ),
          ),
          headerStyle: const HeaderStyle(
            formatButtonVisible: false,
            titleCentered: true,
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 4),
      child: Text(
        title,
        style: DesignTokens.headlineSmall.copyWith(
          fontSize: 16,
          color: DesignTokens.textMuted,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Future<void> _updateAvailability(
    String providerId,
    ProviderProfile profile,
    String day,
    bool isAvailable,
  ) async {
    final updatedAvailability = Map<String, bool>.from(profile.availability);
    updatedAvailability[day] = isAvailable;

    try {
      await _profileService.updateAvailability(updatedAvailability, providerId: providerId);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to update availability: $e')),
        );
      }
    }
  }

  Future<void> _updateOnlineStatus(String providerId, bool isOnline) async {
    try {
      await _profileService.updateOnlineStatus(isOnline, providerId: providerId);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to update status: $e')),
        );
      }
    }
  }
}

