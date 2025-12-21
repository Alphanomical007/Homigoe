import 'package:flutter/foundation.dart';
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
import '../widgets/green_status_banner.dart';
import '../widgets/pulse_marker.dart';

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
    if (kIsWeb) {
      // return const Center(child: Text("Map not supported on web yet"));
    }

    final bookingAsync = ref.watch(bookingStreamProvider(widget.bookingId));

    return bookingAsync.when(
      loading: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (err, stack) => Scaffold(body: Center(child: Text('Error: $err'))),
      data: (booking) {
        
        // Default center if logic fails
        LatLng customerLatLng = const LatLng(22.5726, 88.3639); 
        if (booking.latitude != null && booking.longitude != null) {
          customerLatLng = LatLng(booking.latitude!, booking.longitude!);
        }

        LatLng? providerLatLng;
        double providerHeading = 0.0;
        
        // Live Provider Location tracking
        if (booking.providerId != null) {
          final locationAsync = ref.watch(providerLocationStreamProvider(booking.providerId!));
          final loc = locationAsync.valueOrNull;
          if (loc != null && loc['latitude'] != null && loc['longitude'] != null) {
            final currentProviderLatLng = LatLng(loc['latitude'], loc['longitude']);
            providerLatLng = currentProviderLatLng;
            providerHeading = (loc['heading'] as num?)?.toDouble() ?? 0.0;

            // Auto-center map on provider once if available
            if (!_hasCenteredOnProvider) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                _mapController.move(currentProviderLatLng, 15.0);
              });
              _hasCenteredOnProvider = true;
            }
          }
        }
        
        final String? providerId = booking.providerId;
        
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

        return Scaffold(
          extendBodyBehindAppBar: true,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            leading: Container(
              margin: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [BoxShadow(blurRadius: 4, color: Colors.black12)],
              ),
              child: const BackButton(color: Colors.black),
            ),
          ),
          body: Stack(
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

                  // Route Line (Polyline)
                  if (providerLatLng != null && booking.status != BookingStatus.searching)
                    PolylineLayer(
                      polylines: [
                        Polyline(
                          points: [providerLatLng, customerLatLng],
                          color: Colors.blue,
                          strokeWidth: 4.0,
                          pattern: StrokePattern.dashed(segments: const [10.0, 5.0]),
                        ),
                      ],
                    ),

                  // Provider Markers (Online providers when searching)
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
                               child: const Icon(Icons.two_wheeler, color: Color(0xFF166534), size: 24),
                             ),
                           ),
                         );
                       }).whereType<Marker>().toList();

                       return MarkerLayer(markers: markers);
                     },
                   ),
                   
                   // Assigned Provider & Home Markers
                   if (booking.status != BookingStatus.searching)
                    MarkerLayer(
                      markers: [
                        if (providerId != null && providerLatLng != null)
                          Marker(
                            point: providerLatLng,
                            width: 60,
                            height: 60,
                            child: PulseMarker(
                              color: Colors.green,
                              child: Transform.rotate(
                                angle: providerHeading * (3.14159 / 180),
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    shape: BoxShape.circle,
                                    boxShadow: const [BoxShadow(blurRadius: 4, color: Colors.black26)],
                                    border: Border.all(color: Colors.white, width: 2),
                                  ),
                                  child: const Padding(
                                    padding: EdgeInsets.all(4.0),
                                    child: Icon(Icons.two_wheeler, color: Color(0xFF2E7D32), size: 28),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        Marker(
                          point: customerLatLng,
                          width: 60,
                          height: 60,
                          child: booking.status == BookingStatus.searching 
                              ? PulseMarker(
                                  color: Colors.green,
                                  child: const Icon(Icons.location_on, color: Colors.red, size: 40),
                                )
                              : const Icon(Icons.location_on, color: Colors.red, size: 40),
                        ),
                      ],
                    ),
                ],
              ),

              // 1b. On-map overlays (status + quick actions)
              Positioned(
                top: MediaQuery.of(context).padding.top + 12,
                left: 16,
                right: 16,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        color: Colors.white,
                        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, 4))],
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(status, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                                const SizedBox(height: 4),
                                Text(
                                  subStatus,
                                  style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.grey[700]),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                              color: Colors.green.shade50,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.timer_outlined, size: 16, color: Colors.green),
                                const SizedBox(width: 6),
                                Text(
                                  booking.status == BookingStatus.inProgress ? 'In progress' : 'Arriving soon',
                                  style: TextStyle(color: Colors.green.shade800, fontWeight: FontWeight.w600),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        _QuickPill(
                          icon: Icons.chat_bubble_outline,
                          label: 'Chat',
                          onTap: () => _handleChat(booking),
                          enabled: booking.providerId != null,
                        ),
                        const SizedBox(width: 10),
                        _QuickPill(
                          icon: Icons.call,
                          label: 'Call',
                          onTap: booking.providerPhone != null ? () => _handleCall(booking.providerPhone!) : null,
                          enabled: booking.providerPhone != null,
                        ),
                        const SizedBox(width: 10),
                        _QuickPill(
                          icon: Icons.support_agent,
                          label: 'Support',
                          onTap: () => Navigator.pushNamed(context, RouteConstants.help),
                        ),
                        const Spacer(),
                        IconButton.filled(
                          style: IconButton.styleFrom(backgroundColor: Colors.white, shadowColor: Colors.black12, elevation: 2),
                          onPressed: () {
                            final target = providerLatLng ?? customerLatLng;
                            _mapController.move(target, 15);
                          },
                          icon: const Icon(Icons.my_location, color: Colors.black87),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // 2. Draggable Bottom Sheet for Status & Details
              DraggableScrollableSheet(
                initialChildSize: 0.35,
                minChildSize: 0.25,
                maxChildSize: 0.8,
                builder: (context, scrollController) {
                  return Container(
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
                    child: SingleChildScrollView(
                      controller: scrollController,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Handle
                          Center(
                            child: Container(
                              margin: const EdgeInsets.only(top: 12, bottom: 8),
                              width: 40,
                              height: 4,
                              decoration: BoxDecoration(
                                color: Colors.grey.shade300,
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),
                          ),
                          
                          // Green Banner Compact
                          GreenStatusBanner(
                            status: status,
                            subStatus: subStatus,
                          ),
                          
                          const SizedBox(height: 16),
                          
                          // Provider Info Section
                          if (booking.providerId != null)
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 24),
                              child: Column(
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.all(2),
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          border: Border.all(color: Colors.green, width: 2),
                                        ),
                                        child: CircleAvatar(
                                          radius: 28,
                                          backgroundColor: Colors.grey.shade200,
                                          backgroundImage: booking.providerPhoto != null 
                                              ? NetworkImage(booking.providerPhoto!) 
                                              : null,
                                          child: booking.providerPhoto == null 
                                              ? const Icon(Icons.person, color: Colors.grey)
                                              : null,
                                        ),
                                      ),
                                      const SizedBox(width: 16),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              booking.providerName ?? 'Provider Assigned',
                                              style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                                            ),
                                            Row(
                                              children: [
                                                Container(
                                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                                  decoration: BoxDecoration(
                                                    color: Colors.amber.shade100,
                                                    borderRadius: BorderRadius.circular(4),
                                                  ),
                                                  child: Row(
                                                    children: [
                                                      const Icon(Icons.star, color: Colors.amber, size: 14),
                                                      const SizedBox(width: 2),
                                                      Text(
                                                        (booking.providerRating ?? 4.8).toStringAsFixed(1),
                                                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                                const SizedBox(width: 8),
                                                Text(
                                                  "Vaccinated",
                                                  style: TextStyle(color: Colors.green.shade700, fontSize: 12, fontWeight: FontWeight.bold),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                      // Call Button
                                      if (booking.providerPhone != null)
                                        IconButton.filled(
                                          style: IconButton.styleFrom(backgroundColor: Colors.green.shade50),
                                          icon: const Icon(Icons.call, color: Colors.green),
                                          onPressed: () => _handleCall(booking.providerPhone!),
                                        ),
                                    ],
                                  ),
                                  const SizedBox(height: 24),
                                  
                                  // Action Grid
                                  Row(
                                    children: [
                                      Expanded(
                                        child: OutlinedButton.icon(
                                          onPressed: () => _handleChat(booking),
                                          icon: const Icon(Icons.chat_bubble_outline),
                                          label: const Text('Chat'),
                                          style: OutlinedButton.styleFrom(
                                            padding: const EdgeInsets.symmetric(vertical: 12),
                                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: ElevatedButton.icon(
                                          onPressed: () {
                                            Navigator.pushNamed(context, RouteConstants.help);
                                          },
                                          icon: const Icon(Icons.support_agent),
                                          label: const Text('Support'),
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: Colors.black,
                                            foregroundColor: Colors.white,
                                            padding: const EdgeInsets.symmetric(vertical: 12),
                                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            )
                          else
                            // Searching State Info
                            Padding(
                              padding: const EdgeInsets.all(24.0),
                              child: Column(
                                children: [
                                  const CircularProgressIndicator(),
                                  const SizedBox(height: 16),
                                  Text(
                                    "Connecting you with nearby providers...",
                                    style: Theme.of(context).textTheme.bodyLarge,
                                    textAlign: TextAlign.center,
                                  ),
                                ],
                              ),
                            ),

                          // Bill / Order Details Placeholder
                          const Divider(height: 48),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 24),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Instructions
                                if (booking.instructions != null && booking.instructions!.isNotEmpty) ...[
                                  const SizedBox(height: 12),
                                  Text("Instructions", style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold)),
                                  const SizedBox(height: 4),
                                  Text(booking.instructions!, style: Theme.of(context).textTheme.bodyMedium),
                                ],

                                // OTP Display
                                if (booking.otp != null && (booking.status == BookingStatus.confirmed || booking.status == BookingStatus.inProgress)) ...[
                                  const SizedBox(height: 16),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                    decoration: BoxDecoration(
                                      color: Colors.green.shade50,
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(color: Colors.green.shade200),
                                    ),
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              "Start OTP",
                                              style: TextStyle(fontSize: 12, color: Colors.green.shade800, fontWeight: FontWeight.bold),
                                            ),
                                            Text(
                                              booking.otp!,
                                              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, letterSpacing: 4, color: Colors.green.shade900),
                                            ),
                                          ],
                                        ),
                                        const Icon(Icons.lock_outline, color: Colors.green, size: 28),
                                      ],
                                    ),
                                  ),
                                ],

                                const SizedBox(height: 12),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(booking.serviceName),
                                    Text("₹${booking.price.toStringAsFixed(0)}"),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  "Payment: ${booking.paymentStatus == 'paid' ? 'Paid Online' : 'Cash on Delivery'}",
                                  style: const TextStyle(color: Colors.grey),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 100), // Bottom padding for scroll
                        ],
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        );
      },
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

class _QuickPill extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final bool enabled;

  const _QuickPill({
    required this.icon,
    required this.label,
    this.onTap,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveOnTap = enabled ? onTap : null;

    return GestureDetector(
      onTap: effectiveOnTap,
      child: Opacity(
        opacity: enabled ? 1.0 : 0.4,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Colors.grey.shade200),
            boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 2))],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 18, color: Colors.black87),
              const SizedBox(width: 6),
              Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      ),
    );
  }
}
