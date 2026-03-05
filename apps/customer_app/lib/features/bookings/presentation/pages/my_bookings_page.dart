import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:action_helpers/action_helpers.dart';
import '../../../../core/constants/route_constants.dart';
import '../../../../shared/widgets/states/empty_state_card.dart';
import '../../../chat/presentation/pages/chat_room_page.dart';
import '../../../chat/models/chat_message.dart';
import '../../../reviews/presentation/widgets/rating_review_bottom_sheet.dart';
import '../../../reviews/services/review_service.dart';
import '../../../reviews/models/review.dart';
import '../../../help/presentation/pages/help_center_screen.dart';
import '../widgets/booking_card.dart';
import '../widgets/filter_tabs.dart';
import '../../models/booking.dart';
import '../../data/booking_repository.dart';
import 'booking_detail_screen.dart';
import '../../../../shared/widgets/states/booking_skeleton.dart';
import '../../../../shared/theme/theme.dart' show HomigoeHaptics;

/// My Bookings screen with filter tabs and rich booking cards
class MyBookingsPage extends ConsumerStatefulWidget {
  final int initialIndex;
  
  const MyBookingsPage({super.key, this.initialIndex = 0});

  @override
  ConsumerState<MyBookingsPage> createState() => _MyBookingsPageState();
}

class _MyBookingsPageState extends ConsumerState<MyBookingsPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  String _searchQuery = '';
  BookingStatus? _statusFilter;

  // Services
  final ReviewService _reviewService = ReviewService();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this, initialIndex: widget.initialIndex);
    _tabController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  List<Booking> _filteredBookings(List<Booking> allBookings) {
    List<Booking> filtered;

    if (_tabController.index == 0) {
      filtered = allBookings.where((booking) => booking.isUpcoming).toList()
        ..sort((a, b) => a.scheduledDate.compareTo(b.scheduledDate));
    } else {
      filtered = allBookings.where((booking) => booking.isPast).toList()
        ..sort((a, b) => b.scheduledDate.compareTo(a.scheduledDate));
    }

    if (_searchQuery.isNotEmpty) {
      final query = _searchQuery.toLowerCase();
      filtered = filtered
          .where((booking) => _matchesSearchQuery(booking, query))
          .toList();
    }

    if (_statusFilter != null) {
      filtered = filtered
          .where((booking) => booking.status == _statusFilter)
          .toList();
    }

    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    final bookingsState = ref.watch(userBookingsProvider);

    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    // Eager check removed - reviews are now triggered on completion or manual action


    return Scaffold(
      backgroundColor: colorScheme.surface,
      appBar: _buildAppBar(theme),
      body: bookingsState.when(
        data: (bookings) => Column(
          children: [
            FilterTabs(
              tabController: _tabController,
              onTabChanged: (index) => setState(() {}),
            ),
            if (_hasActiveFilters) _buildActiveFiltersBar(),
            Expanded(child: _buildBookingsList(bookings)),
          ],
        ),
        loading: () => Column(
          children: [
            FilterTabs(
              tabController: _tabController,
              onTabChanged: (index) => setState(() {}),
            ),
            if (_hasActiveFilters) _buildActiveFiltersBar(),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: 4,
                itemBuilder: (_, __) => const BookingSkeleton(),
              ),
            ),
          ],
        ),
        error: (error, stackTrace) => _buildErrorState(error),
      ),
    );
  }

  /// Build the app bar
  PreferredSizeWidget _buildAppBar(ThemeData theme) {
    final colorScheme = theme.colorScheme;

    return AppBar(
      backgroundColor: colorScheme.surface,
      elevation: 0,
      scrolledUnderElevation: 0,
      title: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.history, color: theme.textTheme.titleLarge?.color, size: 24),
          const SizedBox(width: 8),
          Text(
            'History',
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
      centerTitle: false,
      actions: [
        Tooltip(
          message: 'Search bookings',
          child: IconButton(
            icon: Icon(Icons.search, color: colorScheme.onSurface),
            onPressed: _showSearchSheet,
          ),
        ),
        Tooltip(
          message: 'Filter bookings',
          child: IconButton(
            icon: Icon(Icons.filter_list, color: colorScheme.onSurface),
            onPressed: _showFilterSheet,
          ),
        ),
      ],
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1),
        child: Container(height: 1, color: colorScheme.outlineVariant),
      ),
    );
  }

  /// Build the bookings list
  Widget _buildBookingsList(List<Booking> allBookings) {
    final bookings = _filteredBookings(allBookings);

    if (bookings.isEmpty) {
      return _buildEmptyState();
    }

    return RefreshIndicator(
      color: Theme.of(context).colorScheme.primary,
      onRefresh: _refreshBookings,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final horizontalPadding = constraints.maxWidth < 380 ? 12.0 : 16.0;
          return ListView.separated(
            padding: EdgeInsets.fromLTRB(horizontalPadding, 16, horizontalPadding, 20),
            itemCount: bookings.length,
            separatorBuilder: (_, __) => const SizedBox(height: 14),
            itemBuilder: (context, index) {
              final booking = bookings[index];
              return BookingCard(
                booking: booking,
                onTap: () => _handleViewDetails(booking),
                onCall: booking.providerPhone != null
                    ? () => _handleCall(booking)
                    : null,
                onChat: booking.providerId != null
                    ? () => _handleChat(booking)
                    : null,
                onReschedule: booking.isUpcoming
                    ? () => _handleReschedule(booking)
                    : null,
                onNeedHelp: () => _handleNeedHelp(booking),
                onRate: booking.status == BookingStatus.completed
                    ? () => _handleRate(booking)
                    : null,
                onReorder: (booking.status == BookingStatus.completed || 
                            booking.status == BookingStatus.cancelled)
                    ? () => _handleReorder(booking)
                    : null,
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildErrorState(Object error) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.cloud_off,
              size: 56,
              color: colorScheme.onSurfaceVariant.withValues(alpha: 0.4),
            ),
            const SizedBox(height: 16),
            Text(
              'Unable to load your bookings',
              style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Text(
              '$error',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: () {
                ref.invalidate(userBookingsProvider);
              },
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }

  /// Build empty state widget
  Widget _buildEmptyState() {
    final isUpcoming = _tabController.index == 0;

    return RefreshIndicator(
      color: Theme.of(context).colorScheme.primary,
      onRefresh: _refreshBookings,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 24),
        children: [
          const SizedBox(height: 72),
          EmptyStateCard(
            icon: isUpcoming ? Icons.event_available : Icons.history,
            title: isUpcoming ? 'No Upcoming Bookings' : 'No Past Bookings',
            message: isUpcoming
                ? 'Browse Homigoe services and schedule your next visit in a tap.'
                : 'Wrap up a service and it will appear here for easy rebooking.',
            actionLabel: isUpcoming ? 'Explore services' : null,
            onAction: isUpcoming ? _navigateToHome : null,
          ),
          const SizedBox(height: 72),
        ],
      ),
    );
  }

  /// Handle reschedule action
  Future<void> _handleReschedule(Booking booking) async {
    await HomigoeHaptics.lightImpact();
    if (!mounted) return;

    final request = await showModalBottomSheet<_RescheduleRequest>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (sheetContext) {
        final theme = Theme.of(sheetContext);
        final colorScheme = theme.colorScheme;

        DateTime selectedDate = booking.scheduledDate.isAfter(DateTime.now())
            ? booking.scheduledDate
            : DateTime.now().add(const Duration(days: 1));
        String selectedSlot = booking.timeSlot;
        final slots = _availableSlotsForBooking(booking.timeSlot);

        return StatefulBuilder(
          builder: (context, modalSetState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 24,
                right: 24,
                top: 8,
                bottom: 24 + MediaQuery.of(context).viewInsets.bottom,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: colorScheme.primary.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(Icons.calendar_month, color: colorScheme.primary),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Reschedule Booking',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              booking.serviceName,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Date picker card
                  InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () async {
                      final now = DateTime.now();
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: selectedDate,
                        firstDate: now,
                        lastDate: now.add(const Duration(days: 60)),
                      );
                      if (picked != null) {
                        modalSetState(() => selectedDate = picked);
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: colorScheme.outlineVariant.withValues(alpha: 0.5),
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.event, color: colorScheme.primary, size: 20),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'New date',
                                  style: theme.textTheme.labelMedium?.copyWith(
                                    color: colorScheme.onSurfaceVariant,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  DateFormat('EEE, d MMM yyyy').format(selectedDate),
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Icon(Icons.edit_calendar, size: 18, color: colorScheme.primary),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  Text(
                    'Select a time slot',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: slots
                        .map(
                          (slot) => ChoiceChip(
                            label: Text(slot),
                            selected: selectedSlot == slot,
                            onSelected: (_) =>
                                modalSetState(() => selectedSlot = slot),
                          ),
                        )
                        .toList(),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: () {
                        Navigator.of(context).pop(
                          _RescheduleRequest(
                            date: selectedDate,
                            slot: selectedSlot,
                          ),
                        );
                      },
                      icon: const Icon(Icons.check_circle_outline),
                      label: const Text('Confirm Reschedule'),
                    ),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('Cancel'),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );

    if (!mounted || request == null) return;

    final formattedDate = DateFormat('EEE, d MMM').format(request.date);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Reschedule request sent for $formattedDate at ${request.slot}.',
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  /// Handle chat action
  void _handleChat(Booking booking) {
    if (booking.providerId == null || booking.providerName == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Provider information not available')),
      );
      return;
    }

    final args = ChatRoomPageArgs(
      jobId: booking.id,
      jobTitle: booking.serviceName,
      otherUserId: booking.providerId!,
      otherUserName: booking.providerName!,
      otherUserRole: ChatParticipantRole.provider,
      otherUserAvatar: booking.providerPhoto,
      otherUserPhone: booking.providerPhone,
      otherUserRating: booking.providerRating,
      serviceIcon: booking.serviceIconData,
      currentUserRole: ChatParticipantRole.customer,
    );

    Navigator.of(context).pushNamed(RouteConstants.chatRoom, arguments: args);
  }

  /// Handle view details action
  void _handleViewDetails(Booking booking) {
    HomigoeHaptics.lightImpact();
    Navigator.of(context).push(
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => BookingDetailScreen(booking: booking),
        transitionsBuilder: (_, a, __, c) => SlideTransition(
          position: Tween<Offset>(begin: const Offset(1, 0), end: Offset.zero)
              .animate(CurvedAnimation(parent: a, curve: Curves.easeOutCubic)),
          child: c,
        ),
        transitionDuration: const Duration(milliseconds: 300),
      ),
    );
  }

  /// Handle call action
  Future<void> _handleCall(Booking booking) async {
    await HomigoeHaptics.lightImpact();
    if (!mounted) return;
    await ActionHelpers.makePhoneCall(
      context,
      booking.providerPhone,
      errorMessage: 'Provider phone number not available',
    );
  }

  /// Handle need help action
  void _handleNeedHelp(Booking booking) {
    HomigoeHaptics.lightImpact();
    Navigator.of(context).push(
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => const HelpCenterScreen(),
        transitionsBuilder: (_, a, __, c) => SlideTransition(
          position: Tween<Offset>(begin: const Offset(0, 1), end: Offset.zero)
              .animate(CurvedAnimation(parent: a, curve: Curves.easeOutCubic)),
          child: c,
        ),
        transitionDuration: const Duration(milliseconds: 300),
      ),
    );
  }

  /// Handle rate action
  void _handleRate(Booking booking) {
    RatingReviewBottomSheet.show(
      context: context,
      booking: booking,
      onSubmitReview: (review) => _onReviewSubmitted(review),
    );
  }

  /// Handle reorder action
  void _handleReorder(Booking booking) {
    HomigoeHaptics.lightImpact();
    final serviceId = booking.serviceCategoryKey;
    
    if (serviceId == null || serviceId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Service details not available for reordering'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    Navigator.of(context).pushNamed(
      RouteConstants.serviceDetails,
      arguments: serviceId,
    );
  }

  /// Handle review submission
  void _onReviewSubmitted(Review review) async {
    try {
      await _reviewService.submitReview(review);
      setState(() {});
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to submit review: $e'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }



  Future<void> _refreshBookings() async {
    ref.invalidate(userBookingsProvider);
    await ref.read(userBookingsProvider.future);
  }

  void _navigateToHome() {
    if (!mounted) return;
    Navigator.of(context).pushReplacementNamed(RouteConstants.home);
  }

  bool _matchesSearchQuery(Booking booking, String query) {
    return booking.serviceName.toLowerCase().contains(query) ||
        (booking.providerName?.toLowerCase().contains(query) ?? false) ||
        booking.address.toLowerCase().contains(query);
  }

  bool get _hasActiveFilters =>
      _searchQuery.isNotEmpty || _statusFilter != null;

  Widget _buildActiveFiltersBar() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: SafeArea(
        top: false,
        bottom: false,
        child: Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            if (_searchQuery.isNotEmpty)
              InputChip(
                label: Text('Search: $_searchQuery'),
                onDeleted: () => setState(() => _searchQuery = ''),
              ),
            if (_statusFilter != null)
              InputChip(
                label: Text('Status: ${_readableStatusLabel(_statusFilter!)}'),
                onDeleted: () => setState(() => _statusFilter = null),
              ),
            if (_hasActiveFilters)
              TextButton(
                onPressed: () => setState(() {
                  _searchQuery = '';
                  _statusFilter = null;
                }),
                child: const Text('Clear all'),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _showSearchSheet() async {
    final controller = TextEditingController(text: _searchQuery);

    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            left: 24,
            right: 24,
            top: 24,
            bottom: 24 + MediaQuery.of(context).viewInsets.bottom,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Search bookings',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: controller,
                autofocus: true,
                decoration: const InputDecoration(
                  hintText: 'Search by service, provider, or address',
                  prefixIcon: Icon(Icons.search),
                ),
                textInputAction: TextInputAction.search,
                onSubmitted: (_) {
                  setState(() => _searchQuery = controller.text.trim());
                  Navigator.of(context).pop();
                },
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  TextButton(
                    onPressed: () {
                      setState(() => _searchQuery = '');
                      controller.clear();
                      Navigator.of(context).pop();
                    },
                    child: const Text('Clear'),
                  ),
                  const Spacer(),
                  ElevatedButton(
                    onPressed: () {
                      setState(() => _searchQuery = controller.text.trim());
                      Navigator.of(context).pop();
                    },
                    child: const Text('Apply'),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );

    controller.dispose();
  }

  Future<void> _showFilterSheet() async {
    final availableStatuses = [
      BookingStatus.pending,
      BookingStatus.paymentProcessing,
      BookingStatus.confirmed,
      BookingStatus.inProgress,
      BookingStatus.completed,
      BookingStatus.cancelled,
      BookingStatus.rescheduled,
    ];

    BookingStatus? tempSelection = _statusFilter;

    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, modalSetState) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Filter by status',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      ChoiceChip(
                        label: const Text('All statuses'),
                        selected: tempSelection == null,
                        onSelected: (_) => modalSetState(() => tempSelection = null),
                      ),
                      ...availableStatuses.map(
                        (status) => ChoiceChip(
                          label: Text(_readableStatusLabel(status)),
                          selected: tempSelection == status,
                          onSelected: (_) =>
                              modalSetState(() => tempSelection = status),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      TextButton(
                        onPressed: () {
                          modalSetState(() => tempSelection = null);
                        },
                        child: const Text('Clear'),
                      ),
                      const Spacer(),
                      ElevatedButton(
                        onPressed: () {
                          setState(() => _statusFilter = tempSelection);
                          Navigator.of(context).pop();
                        },
                        child: const Text('Apply'),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  List<String> _availableSlotsForBooking(String currentSlot) {
    const slots = <String>[
      '8:00 AM - 10:00 AM',
      '10:00 AM - 12:00 PM',
      '12:00 PM - 2:00 PM',
      '2:00 PM - 4:00 PM',
      '4:00 PM - 6:00 PM',
      '6:00 PM - 8:00 PM',
    ];

    if (slots.contains(currentSlot)) {
      return slots;
    }
    return [currentSlot, ...slots];
  }

  String _readableStatusLabel(BookingStatus status) {
    final words = status.label.toLowerCase().split(' ');
    return words
        .map((word) => word.isEmpty
            ? word
            : '${word[0].toUpperCase()}${word.substring(1)}')
        .join(' ');
  }
}

class _RescheduleRequest {
  final DateTime date;
  final String slot;

  const _RescheduleRequest({required this.date, required this.slot});
}
