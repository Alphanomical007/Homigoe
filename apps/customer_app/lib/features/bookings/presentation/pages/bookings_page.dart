import 'package:flutter/material.dart';

/// Bookings page for the customer app
class BookingsPage extends StatefulWidget {
  const BookingsPage({super.key});

  @override
  State<BookingsPage> createState() => _BookingsPageState();
}

class _BookingsPageState extends State<BookingsPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Bookings'),
      ),
      body: const SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(16.0),
          child: Column(
            children: [
              // TODO: Add booking list
              // For now, show sample bookings
              _BookingCard(
                serviceName: 'House Cleaning',
                providerName: 'CleanCo Services',
                date: 'Dec 25, 2024',
                time: '10:00 AM',
                status: 'Confirmed',
                statusColor: Colors.green,
              ),
              _BookingCard(
                serviceName: 'Plumbing Repair',
                providerName: 'Fix-It Pros',
                date: 'Dec 28, 2024',
                time: '2:00 PM',
                status: 'Pending',
                statusColor: Colors.orange,
              ),
              _BookingCard(
                serviceName: 'Electrical Work',
                providerName: 'ElectroTech',
                date: 'Dec 20, 2024',
                time: '9:00 AM',
                status: 'Completed',
                statusColor: Colors.blue,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BookingCard extends StatelessWidget {
  final String serviceName;
  final String providerName;
  final String date;
  final String time;
  final String status;
  final Color statusColor;

  const _BookingCard({
    required this.serviceName,
    required this.providerName,
    required this.date,
    required this.time,
    required this.status,
    required this.statusColor,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    serviceName,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    status,
                    style: TextStyle(
                      color: statusColor,
                      fontWeight: FontWeight.w500,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.business, size: 16, color: Colors.grey),
                const SizedBox(width: 4),
                Text(
                  providerName,
                  style: const TextStyle(color: Colors.grey),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                const Icon(Icons.calendar_today, size: 16, color: Colors.grey),
                const SizedBox(width: 4),
                Text(
                  '$date at $time',
                  style: const TextStyle(color: Colors.grey),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                if (status == 'Pending') ...[
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        // Cancel booking
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.red,
                        side: const BorderSide(color: Colors.red),
                      ),
                      child: const Text('Cancel'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        // Reschedule booking
                      },
                      child: const Text('Reschedule'),
                    ),
                  ),
                ],
                if (status == 'Confirmed') ...[
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        // View details
                      },
                      child: const Text('View Details'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        // Contact provider
                      },
                      child: const Text('Contact'),
                    ),
                  ),
                ],
                if (status == 'Completed') ...[
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        // View receipt
                      },
                      child: const Text('Receipt'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        // Rate service
                      },
                      child: const Text('Rate'),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}