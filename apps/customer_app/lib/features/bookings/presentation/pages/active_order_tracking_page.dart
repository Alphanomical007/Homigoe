import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';


import '../../../../core/constants/route_constants.dart';
import '../../../chat/presentation/pages/chat_room_page.dart';
import '../../../chat/models/chat_message.dart';
import '../providers/bookings_provider.dart';
import '../../data/tracking_repository.dart';
import '../../models/booking.dart';

class ActiveOrderTrackingPage extends ConsumerStatefulWidget {
  final String bookingId;

  const ActiveOrderTrackingPage({
    super.key, 
    required this.bookingId,
  });

  @override
  ConsumerState<ActiveOrderTrackingPage> createState() => _ActiveOrderTrackingPageState();
}

class _ActiveOrderTrackingPageState extends ConsumerState<ActiveOrderTrackingPage> {
  final MapController _mapController = MapController();
  bool _hasCenteredOnProvider = false;

  @override
  Widget build(BuildContext context) {
    final bookingAsync = ref.watch(bookingStreamProvider(widget.bookingId));

    return Scaffold(
      body: bookingAsync.when(
        data: (booking) => _buildContent(context, booking),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Error: $err')),
      ),
    );
  }

  Widget _buildContent(BuildContext context, Booking booking) {
    // 1. Get Provider Location if available
    final providerId = booking.providerId;
    AsyncValue<Map<String, dynamic>?>? locationAsync;
    
    if (providerId != null) {
      locationAsync = ref.watch(providerLocationStreamProvider(providerId));
    }

    // Determine Provider Position
    // Default to booking address location or Kolkata if null
    LatLng providerLatLng = const LatLng(22.5726, 88.3639); 
    double? providerHeading;
    
    // Check if we have live data
    if (locationAsync != null && locationAsync.value != null) {
      final loc = locationAsync.value!;
      if (loc['latitude'] != null && loc['longitude'] != null) {
        providerLatLng = LatLng(loc['latitude'], loc['longitude']);
        providerHeading = loc['heading'] != null ? (loc['heading'] as num).toDouble() : 0.0;
        
        // Auto-center map on provider once
        if (!_hasCenteredOnProvider) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
             _mapController.move(providerLatLng, 15.0);
          });
          _hasCenteredOnProvider = true;
        }
      }
    }

    // Customer Location
    final customerLatLng = LatLng(
      booking.latitude ?? 22.5726, 
      booking.longitude ?? 88.3639
    );

    // Dynamic Status Text
    String status = booking.statusText;
    String subStatus = "Your service is in progress";
    
    if (booking.status == BookingStatus.inProgress) {
      status = "Service in progress";
      subStatus = "Provider is working on your request";

    } else if (booking.status == BookingStatus.confirmed) {
      status = "Provider assigned";
      subStatus = "Provider will arrive at scheduled time";
    } else if (booking.status == BookingStatus.searching) {
      status = "Finding nearby providers...";
      subStatus = "We are looking for the best provider for you";
    }
    // "Arriving" logic could be added if we calculate distance

    return Stack(
      children: [
        // 1. Full Screen Map
        FlutterMap(
          mapController: _mapController,
          options: MapOptions(
            initialCenter: customerLatLng,
            initialZoom: 15.0,
          ),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'com.homigoe.customer',
            ),
            // Route Line (Polyline) - could add if we want to show path

            // Show all nearby providers if searching
            if (booking.status == BookingStatus.searching)
             StreamBuilder<QuerySnapshot>(
               stream: FirebaseFirestore.instance
                   .collection('providers')
                   .where('isOnline', isEqualTo: true)
                   .snapshots(),
               builder: (context, snapshot) {
                 if (!snapshot.hasData) return const MarkerLayer(markers: []);

                 final markers = snapshot.data!.docs.map((doc) {
                   final data = doc.data() as Map<String, dynamic>;
                   final GeoPoint? location = data['location'] as GeoPoint?;
                   if (location == null) return null;

                   return Marker(
                     point: LatLng(location.latitude, location.longitude),
                     width: 40,
                     height: 40,
                     child: GestureDetector(
                       onTap: () => _showProviderDetails(context, data),
                       child: Container(
                         decoration: BoxDecoration(
                           color: Colors.white,
                           shape: BoxShape.circle,
                           boxShadow: const [BoxShadow(blurRadius: 3, color: Colors.black26)],
                           border: Border.all(color: const Color(0xFF166534), width: 2),
                         ),
                         child: const Icon(Icons.person, color: Color(0xFF166534), size: 24),
                       ),
                     ),
                   );
                 }).whereType<Marker>().toList();

                 return MarkerLayer(markers: markers);
               },
             ),
             // Show assigned provider if matched
             if (booking.status != BookingStatus.searching)
              MarkerLayer(
                markers: [
                  // Provider Marker
                  if (providerId != null)
                    Marker(
                      point: providerLatLng,
                      width: 60,
                      height: 60,
                      child: Transform.rotate(
                        angle: (providerHeading ?? 0) * (3.14159 / 180), // Heading in radians if needed
                        child: Container(
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            boxShadow: [BoxShadow(blurRadius: 5, color: Colors.black26)],
                          ),
                          child: const Icon(Icons.delivery_dining, color: Color(0xFF166534), size: 32),
                        ),
                      ),
                    ),
                  // Home Marker
                  Marker(
                    point: customerLatLng,
                    width: 48,
                    height: 48,
                    child: const Icon(Icons.location_on, color: Colors.red, size: 40),
                  ),
                ],
              ),
          ],
        ),
        
        // 2. Top Status Card
        Positioned(
          top: MediaQuery.of(context).padding.top + 16,
          left: 64, // Space for Back Button (16 + 48)
          right: 16,
          child: Card(
            elevation: 4,
            shadowColor: Colors.black12,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                 Row(
                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
                   children: [
                      Text(
                        status,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: const Color(0xFF166534), // Dark Green
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                   ],
                 ),
                  const SizedBox(height: 4),
                 Row(
                   children: [
                     const Icon(Icons.info_outline, size: 14, color: Colors.green),
                     const SizedBox(width: 4),
                     Expanded(
                       child: Text(
                         subStatus, 
                         style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.green),
                         maxLines: 1,
                         overflow: TextOverflow.ellipsis,
                       ),
                     ),
                   ],
                 ),
                ],
              ),
            ),
          ),
        ),

        // 3. Back Button
        Positioned(
          top: MediaQuery.of(context).padding.top + 16,
          left: 16,
          child: const BackButton(),
        ),

        // 4. Bottom Driver Sheet
        Align(
          alignment: Alignment.bottomCenter,
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black12,
                  blurRadius: 20,
                  offset: Offset(0, -5),
                ),
              ],
            ),
            child: SafeArea(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Driver Info Row
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 24,
                        backgroundColor: Colors.grey.shade200,
                        backgroundImage: booking.providerPhoto != null 
                            ? NetworkImage(booking.providerPhoto!) 
                            : null,
                        child: booking.providerPhoto == null 
                            ? const Icon(Icons.person, color: Colors.grey)
                            : null,
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "I'm ${booking.providerName ?? 'your provider'}",
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            Text(
                              "your service partner", 
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.grey),
                            ),
                          ],
                        ),
                      ),
                      // Call Action
                       Container(
                        decoration: BoxDecoration(
                          color: Colors.red.shade50,
                          shape: BoxShape.circle,
                        ),
                        child: IconButton(
                          icon: const Icon(Icons.call, color: Colors.red),
                          onPressed: booking.providerPhone != null 
                              ? () => _handleCall(booking.providerPhone!)
                              : null,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  
                  // Chat Interface / Preview
                  GestureDetector(
                    onTap: () => _handleChat(booking),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade50,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.grey.shade200),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              "Send a message to ${booking.providerName ?? 'provider'}...",
                              style: TextStyle(color: Colors.grey.shade400),
                            ),
                          ),
                          const Icon(Icons.send_rounded, color: Colors.red),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _handleCall(String phoneNumber) async {
    final Uri launchUri = Uri(
      scheme: 'tel',
      path: phoneNumber,
    );
    if (await canLaunchUrl(launchUri)) {
      await launchUrl(launchUri);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not launch phone dialer')),
        );
      }
    }
  }

  void _handleChat(Booking booking) {
    if (booking.providerId == null || booking.providerName == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Provider information missing')),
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

  void _showProviderDetails(BuildContext context, Map<String, dynamic> data) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        final name = data['name'] as String? ?? 'Unknown Provider';
        final category = data['serviceCategory'] as String? ?? 'General';
        final rating = data['rating'] as num? ?? 0.0;
        final photoUrl = data['photoUrl'] as String?;

        return Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundImage: photoUrl != null ? NetworkImage(photoUrl) : null,
                    child: photoUrl == null ? const Icon(Icons.person, size: 30) : null,
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        Text(
                          category,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: Colors.grey,
                              ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.amber.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.star, color: Colors.amber, size: 16),
                        const SizedBox(width: 4),
                        Text(
                          rating.toStringAsFixed(1),
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              // Could add more details here if available in provider document
            ],
          ),
        );
      },
    );
  }
}
