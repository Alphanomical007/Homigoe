import 'package:flutter/material.dart';
import '../../models/booking.dart';
import '../widgets/booking_card.dart';
import '../../../booking/presentation/pages/booking_flow_page.dart';
import '../../../services/presentation/pages/service_detail_page.dart';
import '../../../reviews/presentation/widgets/rating_review_bottom_sheet.dart';
import '../../../reviews/models/review.dart';

/// Bookings page for the customer app
class BookingsPage extends StatefulWidget {
  const BookingsPage({super.key});

  @override
  State<BookingsPage> createState() => _BookingsPageState();
}

class _BookingsPageState extends State<BookingsPage> {
  // Demo bookings to showcase actions including rating on completed booking
  late List<Booking> _bookings;

  @override
  void initState() {
    super.initState();
    _bookings = [
      Booking(
        id: 'b1',
        serviceName: 'Express Home Cleaning',
        serviceDescription: 'Quick and thorough cleaning services for your home',
        serviceIcon: 'cleaning',
        scheduledDate: DateTime.now().add(const Duration(days: 2)),
        timeSlot: '10:00 AM',
        address: '221B Baker Street, London',
        price: 1999,
        status: BookingStatus.confirmed,
        providerName: 'CleanCo Services',
        providerRating: 4.7,
        providerPhone: '+44 20 7946 0958',
        createdAt: DateTime.now(),
      ),
      Booking(
        id: 'b2',
        serviceName: 'Plumbing Services',
        serviceDescription: 'Expert plumbing repairs and installations',
        serviceIcon: 'plumbing',
        scheduledDate: DateTime.now().add(const Duration(days: 5)),
        timeSlot: '02:00 PM',
        address: '742 Evergreen Terrace, Springfield',
        price: 2499,
        status: BookingStatus.inProgress,
        providerName: 'Fix-It Pros',
        providerRating: 4.8,
        createdAt: DateTime.now(),
      ),
      Booking(
        id: 'b3',
        serviceName: 'Electrical Services',
        serviceDescription: 'Electrical repairs, wiring, and installations',
        serviceIcon: 'electrical',
        scheduledDate: DateTime.now().subtract(const Duration(days: 3)),
        timeSlot: '09:00 AM',
        address: '1600 Amphitheatre Parkway, Mountain View',
        price: 1799,
        status: BookingStatus.completed,
        providerName: 'ElectroTech',
        providerRating: 4.6,
        createdAt: DateTime.now(),
      ),
    ];
  }

  void _showRatingSheet(Booking booking) {
    RatingReviewBottomSheet.show(
      context: context,
      booking: booking,
      onSubmitReview: (Review review) {
        // For demo: just show a thank-you. In real app, persist to backend.
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Thanks for your review!')),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Bookings'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              for (final booking in _bookings) ...[
                BookingCard(
                  booking: booking,
                  onViewDetails: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Booking details coming soon')),
                    );
                  },
                  onReschedule: () {
                    // Navigate to booking flow prefilled
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => BookingFlowPage(
                          serviceName: booking.serviceName,
                          serviceDescription: booking.serviceDescription,
                          servicePrice: booking.price,
                        ),
                      ),
                    );
                  },
                  onChat: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Chat feature coming soon')),
                    );
                  },
                  onRate: booking.status == BookingStatus.completed
                      ? () => _showRatingSheet(booking)
                      : null,
                  onRebook: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => ServiceDetailPage(
                          serviceName: booking.serviceName,
                          serviceDescription: booking.serviceDescription,
                          serviceIcon: booking.serviceIconData,
                          serviceGradient: const LinearGradient(
                            colors: [Color(0xFF4FC3F7), Color(0xFF29B6F6)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 16),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
