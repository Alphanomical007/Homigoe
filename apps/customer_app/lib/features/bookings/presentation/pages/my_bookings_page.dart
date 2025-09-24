import 'package:flutter/material.dart';
import '../../../../shared/theme/app_colors.dart';
import '../../../../shared/theme/app_text_styles.dart';
import '../../../chat/presentation/pages/demo_chat_screen.dart';
import '../../../reviews/presentation/widgets/rating_review_bottom_sheet.dart';
import '../../../reviews/services/review_service.dart';
import '../../../reviews/models/review.dart';
import '../widgets/booking_card.dart';
import '../widgets/filter_tabs.dart';
import '../../models/booking.dart';

/// My Bookings screen with filter tabs and rich booking cards
class MyBookingsPage extends StatefulWidget {
  const MyBookingsPage({super.key});

  @override
  State<MyBookingsPage> createState() => _MyBookingsPageState();
}

class _MyBookingsPageState extends State<MyBookingsPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  
  // Mock bookings data
  late List<Booking> _allBookings;
  
  // Services
  final ReviewService _reviewService = ReviewService();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _initializeMockData();
    
    // Check for unrated bookings after the widget is built
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkForUnratedBookings();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  /// Initialize mock booking data
  void _initializeMockData() {
    _allBookings = [
      // Upcoming bookings
      Booking(
        id: '1',
        serviceName: 'AC Service & Repair',
        serviceDescription: 'Complete AC maintenance and cleaning',
        serviceIcon: 'ac',
        scheduledDate: DateTime.now().add(const Duration(days: 2)),
        timeSlot: '10:00 AM - 11:00 AM',
        address: '123, MG Road, Bangalore, Karnataka 560001',
        price: 999.0,
        status: BookingStatus.confirmed,
        providerName: 'Rajesh Kumar',
        providerPhoto: 'https://i.pravatar.cc/150?img=1',
        providerRating: 4.8,
        providerPhone: '+91 98765 43210',
        instructions: 'Please check both bedroom ACs',
        createdAt: DateTime.now().subtract(const Duration(days: 1)),
      ),
      
      Booking(
        id: '2',
        serviceName: 'Express Home Cleaning',
        serviceDescription: 'Deep cleaning for 2BHK apartment',
        serviceIcon: 'cleaning',
        scheduledDate: DateTime.now().add(const Duration(days: 5)),
        timeSlot: '2:00 PM - 4:00 PM',
        address: '456, Brigade Road, Bangalore, Karnataka 560025',
        price: 1299.0,
        status: BookingStatus.confirmed,
        providerName: 'Priya Sharma',
        providerPhoto: 'https://i.pravatar.cc/150?img=5',
        providerRating: 4.9,
        providerPhone: '+91 87654 32109',
        createdAt: DateTime.now().subtract(const Duration(hours: 6)),
      ),
      
      Booking(
        id: '3',
        serviceName: 'Plumbing Repair',
        serviceDescription: 'Kitchen sink and bathroom tap repair',
        serviceIcon: 'plumbing',
        scheduledDate: DateTime.now().add(const Duration(days: 1)),
        timeSlot: '11:00 AM - 12:00 PM',
        address: '789, Koramangala, Bangalore, Karnataka 560034',
        price: 450.0,
        status: BookingStatus.inProgress,
        providerName: 'Suresh Reddy',
        providerPhoto: 'https://i.pravatar.cc/150?img=8',
        providerRating: 4.6,
        providerPhone: '+91 76543 21098',
        instructions: 'Call before arrival',
        createdAt: DateTime.now().subtract(const Duration(days: 2)),
      ),
      
      // Past bookings
      Booking(
        id: '4',
        serviceName: 'Electrical Work',
        serviceDescription: 'Fan installation and wiring check',
        serviceIcon: 'electrical',
        scheduledDate: DateTime.now().subtract(const Duration(days: 3)),
        timeSlot: '3:00 PM - 4:00 PM',
        address: '321, Indiranagar, Bangalore, Karnataka 560038',
        price: 750.0,
        status: BookingStatus.completed,
        providerName: 'Arun Electrician',
        providerPhoto: 'https://i.pravatar.cc/150?img=12',
        providerRating: 4.7,
        providerPhone: '+91 65432 10987',
        createdAt: DateTime.now().subtract(const Duration(days: 5)),
      ),
      
      Booking(
        id: '5',
        serviceName: 'House Painting',
        serviceDescription: 'Living room wall painting',
        serviceIcon: 'painting',
        scheduledDate: DateTime.now().subtract(const Duration(days: 10)),
        timeSlot: '9:00 AM - 3:00 PM',
        address: '654, HSR Layout, Bangalore, Karnataka 560102',
        price: 2500.0,
        status: BookingStatus.completed,
        providerName: 'Painting Pro Team',
        providerPhoto: 'https://i.pravatar.cc/150?img=15',
        providerRating: 4.5,
        providerPhone: '+91 54321 09876',
        instructions: 'Use eco-friendly paint',
        createdAt: DateTime.now().subtract(const Duration(days: 12)),
      ),
      
      Booking(
        id: '6',
        serviceName: 'AC Service & Repair',
        serviceDescription: 'AC not cooling properly',
        serviceIcon: 'ac',
        scheduledDate: DateTime.now().subtract(const Duration(days: 15)),
        timeSlot: '4:00 PM - 5:00 PM',
        address: '987, Whitefield, Bangalore, Karnataka 560066',
        price: 899.0,
        status: BookingStatus.cancelled,
        createdAt: DateTime.now().subtract(const Duration(days: 16)),
      ),
    ];
  }

  /// Get filtered bookings based on selected tab
  List<Booking> get _filteredBookings {
    if (_tabController.index == 0) {
      // Upcoming bookings
      return _allBookings.where((booking) => booking.isUpcoming).toList()
        ..sort((a, b) => a.scheduledDate.compareTo(b.scheduledDate));
    } else {
      // Past bookings
      return _allBookings.where((booking) => booking.isPast).toList()
        ..sort((a, b) => b.scheduledDate.compareTo(a.scheduledDate));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: _buildAppBar(),
      body: Column(
        children: [
          // Filter tabs
          FilterTabs(
            tabController: _tabController,
            onTabChanged: (index) => setState(() {}),
          ),
          
          // Bookings list
          Expanded(
            child: _buildBookingsList(),
          ),
        ],
      ),
    );
  }

  /// Build the app bar
  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: AppColors.surface,
      elevation: 0,
      title: Text(
        'My Bookings',
        style: AppTextStyles.h3.copyWith(
          fontWeight: FontWeight.bold,
        ),
      ),
      centerTitle: false,
      actions: [
        IconButton(
          icon: Icon(
            Icons.search,
            color: AppColors.textPrimary,
          ),
          onPressed: () {
            // TODO: Implement search functionality
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Search functionality coming soon!'),
              ),
            );
          },
        ),
        IconButton(
          icon: Icon(
            Icons.filter_list,
            color: AppColors.textPrimary,
          ),
          onPressed: () {
            // TODO: Implement filter options
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Filter options coming soon!'),
              ),
            );
          },
        ),
      ],
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1),
        child: Container(
          height: 1,
          color: AppColors.border,
        ),
      ),
    );
  }

  /// Build the bookings list
  Widget _buildBookingsList() {
    final bookings = _filteredBookings;
    
    if (bookings.isEmpty) {
      return _buildEmptyState();
    }

    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: () async {
        // TODO: Implement refresh functionality
        await Future.delayed(const Duration(seconds: 1));
        setState(() {});
      },
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: bookings.length,
        itemBuilder: (context, index) {
          final booking = bookings[index];
          return Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: BookingCard(
              booking: booking,
              onReschedule: () => _handleReschedule(booking),
              onChat: () => _handleChat(booking),
              onViewDetails: () => _handleViewDetails(booking),
              onRate: () => _handleRate(booking),
              onRebook: () => _handleRebook(booking),
            ),
          );
        },
      ),
    );
  }

  /// Build empty state widget
  Widget _buildEmptyState() {
    final isUpcoming = _tabController.index == 0;
    
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              isUpcoming ? Icons.event_available : Icons.history,
              size: 80,
              color: AppColors.textSecondary.withValues(alpha: 0.5),
            ),
            
            const SizedBox(height: 24),
            
            Text(
              isUpcoming ? 'No Upcoming Bookings' : 'No Past Bookings',
              style: AppTextStyles.h4.copyWith(
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
            
            const SizedBox(height: 12),
            
            Text(
              isUpcoming
                  ? 'Book a service to see your upcoming appointments here'
                  : 'Your completed bookings will appear here',
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            
            if (isUpcoming) ...[
              const SizedBox(height: 32),
              
              ElevatedButton(
                onPressed: () {
                  // Navigate back to home to book a service
                  Navigator.of(context).pop();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: AppColors.textOnPrimary,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 32,
                    vertical: 16,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  'Book a Service',
                  style: AppTextStyles.buttonMedium.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  /// Handle reschedule action
  void _handleReschedule(Booking booking) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reschedule Booking'),
        content: Text('Reschedule ${booking.serviceName} appointment?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              // TODO: Navigate to reschedule flow
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Reschedule functionality coming soon!'),
                ),
              );
            },
            child: const Text('Reschedule'),
          ),
        ],
      ),
    );
  }

  /// Handle chat action
  void _handleChat(Booking booking) {
    if (booking.providerName == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Provider information not available'),
        ),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DemoChatScreen(
          booking: booking,
        ),
      ),
    );
  }

  /// Handle view details action
  void _handleViewDetails(Booking booking) {
    // TODO: Navigate to booking details screen
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('View details for ${booking.serviceName}'),
        action: SnackBarAction(
          label: 'Coming Soon',
          onPressed: () {},
        ),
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

  /// Handle review submission
  void _onReviewSubmitted(Review review) async {
    try {
      await _reviewService.submitReview(review);
      
      // Show success message is already handled in the bottom sheet
      // Optionally refresh the bookings to update any UI
      setState(() {});
      
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to submit review: $e'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        );
      }
    }
  }

  /// Check and show rating modal for unrated completed bookings
  void _checkForUnratedBookings() {
    final completedBookings = _allBookings.where((booking) => 
      booking.status == BookingStatus.completed
    ).toList();
    
    for (final booking in completedBookings) {
      if (!_reviewService.hasBookingBeenReviewed(booking.id)) {
        // Show rating modal for first unrated completed booking
        WidgetsBinding.instance.addPostFrameCallback((_) {
          RatingReviewBottomSheet.show(
            context: context,
            booking: booking,
            onSubmitReview: (review) => _onReviewSubmitted(review),
          );
        });
        break; // Only show one at a time
      }
    }
  }

  /// Handle rebook action
  void _handleRebook(Booking booking) {
    // TODO: Navigate to booking flow with pre-filled service
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Rebook ${booking.serviceName}'),
        action: SnackBarAction(
          label: 'Coming Soon',
          onPressed: () {},
        ),
      ),
    );
  }
}