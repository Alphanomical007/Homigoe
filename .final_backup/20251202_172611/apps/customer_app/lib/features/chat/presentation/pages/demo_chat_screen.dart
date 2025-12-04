import 'package:flutter/material.dart';
import '../../../bookings/models/booking.dart';

/// Placeholder demo chat screen kept for backwards compatibility while the
/// production chat experience lives in [ChatRoomPage].
class DemoChatScreen extends StatelessWidget {
  const DemoChatScreen({super.key, required this.booking});

  final Booking booking;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Chat Demo'),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            'The interactive chat demo has been retired. Tap the chat button on a booking to try the new real-time chat for ${booking.serviceName}.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
        ),
      ),
    );
  }
}
