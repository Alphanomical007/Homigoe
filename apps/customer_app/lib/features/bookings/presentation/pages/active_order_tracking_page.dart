import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter/services.dart';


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
  bool _mapReady = false;
  LatLng? _pendingMoveCenter;
  double? _pendingMoveZoom;
  bool _pendingMoveScheduled = false;

  bool _isCashPayment(Booking booking) {
    final raw = (booking.paymentStatus ?? '').toLowerCase().trim();
    if (raw.isEmpty) return false;

    // Common online paid values.
    if (raw == 'paid' || raw == 'success' || raw == 'paid_online') {
      return false;
    }

    // Common cash/COD values.
    if (raw.contains('cash') || raw.contains('cod')) {
      return true;
    }
    if (raw.contains('on_delivery') || raw.contains('on delivery')) {
      return true;
    }

    return false;
  }

  bool _isProbablyHttpUrl(String? value) {
    if (value == null) return false;
    final v = value.trim();
    return v.startsWith('http://') || v.startsWith('https://');
  }

  String _normalizePhoneNumber(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return '';

    final buf = StringBuffer();
    for (var i = 0; i < trimmed.length; i++) {
      final ch = trimmed[i];
      if (ch == '+' && buf.isEmpty) {
        buf.write(ch);
        continue;
      }
      if (RegExp(r'[0-9]').hasMatch(ch)) {
        buf.write(ch);
      }
    }
    return buf.toString();
  }

  Future<void> _showCopyPhoneDialog(String phoneNumber) async {
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Call provider'),
          content: Text(phoneNumber),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Close'),
            ),
            TextButton(
              onPressed: () async {
                await Clipboard.setData(ClipboardData(text: phoneNumber));
                if (context.mounted) {
                  Navigator.of(context).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Number copied')),
                  );
                }
              },
              child: const Text('Copy'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildTopTrackingCard({
    required Booking booking,
    required String status,
    required String subStatus,
  }) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    final providerName = (booking.providerName ?? '').trim();
    final hasProvider = (booking.providerId ?? '').trim().isNotEmpty;
    final showOtp = booking.otp != null &&
      (booking.status == BookingStatus.confirmed ||
        booking.status == BookingStatus.enRoute ||
        booking.status == BookingStatus.inProgress);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        color: cs.surface,
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, 4)),
        ],
        border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.6)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: cs.surfaceContainerHighest,
              border: Border.all(
                color: booking.statusColor.withValues(alpha: 0.35),
                width: 2,
              ),
            ),
            clipBehavior: Clip.antiAlias,
            child: _isProbablyHttpUrl(booking.providerPhoto)
                ? Image.network(
                    booking.providerPhoto!.trim(),
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Icon(
                      Icons.person,
                      color: cs.onSurfaceVariant,
                    ),
                  )
                : Icon(
                    hasProvider ? Icons.person : Icons.support_agent,
                    color: cs.onSurfaceVariant,
                  ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        hasProvider
                            ? (providerName.isNotEmpty ? providerName : 'Your provider')
                            : 'Finding provider',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: booking.statusColor.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        status.toUpperCase(),
                        style: theme.textTheme.labelSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: booking.statusColor,
                          letterSpacing: 0.2,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  booking.serviceName,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: cs.onSurface,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  subStatus,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: cs.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                if (showOtp) ...[
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(Icons.lock_outline, size: 16, color: cs.onSurfaceVariant),
                      const SizedBox(width: 6),
                      Text(
                        'Start OTP:',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: cs.onSurfaceVariant,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        booking.otp!,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w900,
                          letterSpacing: 3,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _moveMapSafe(LatLng center, double zoom) {
    _pendingMoveCenter = center;
    _pendingMoveZoom = zoom;
    _schedulePendingMove();
  }

  void _schedulePendingMove() {
    if (!_mapReady) return;
    if (_pendingMoveCenter == null) return;
    if (_pendingMoveScheduled) return;

    _pendingMoveScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _pendingMoveScheduled = false;
      if (!mounted) return;
      if (!_mapReady) return;

      final center = _pendingMoveCenter;
      final zoom = _pendingMoveZoom;
      if (center == null) return;

      try {
        _mapController.move(center, zoom ?? 15);
        _pendingMoveCenter = null;
        _pendingMoveZoom = null;
      } catch (_) {
        _schedulePendingMove();
      }
    });
  }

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
                _moveMapSafe(currentProviderLatLng, 15.0);
              });
              _hasCenteredOnProvider = true;
            }
          }
        }
        
        final String? providerId = booking.providerId;

        final bool isCash = _isCashPayment(booking);
        
        // Dynamic Status Text
        String status = booking.statusText;
        String subStatus = "Your service is in progress";
        
        if (booking.status == BookingStatus.inProgress) {
          status = "Service in progress";
          subStatus = "Provider is working on your request";

        } else if (booking.status == BookingStatus.confirmed) {
          status = "Provider assigned";
          subStatus = "Provider will arrive at scheduled time";
        } else if (booking.status == BookingStatus.enRoute) {
          status = "Provider en route";
          subStatus = "Provider is on the way to your location";
        } else if (booking.status == BookingStatus.paymentProcessing) {
          if (isCash) {
            status = "Finding nearby providers...";
            subStatus = "Connecting you with nearby providers...";
          } else {
            status = "Payment processing";
            subStatus = "Confirming your payment...";
          }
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
          bottomNavigationBar: SafeArea(
            top: false,
            child: Container(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                border: Border(
                  top: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () => _handleChat(booking),
                      icon: const Icon(Icons.chat_bubble_outline),
                      label: const Text('Chat'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton.tonalIcon(
                      onPressed: () => _handleCall((booking.providerPhone ?? '').trim()),
                      icon: const Icon(Icons.call),
                      label: const Text('Call'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => Navigator.pushNamed(context, RouteConstants.help),
                      icon: const Icon(Icons.support_agent),
                      label: const Text('Support'),
                    ),
                  ),
                ],
              ),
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
                  onMapReady: () {
                    if (_mapReady) return;
                    _mapReady = true;
                    _schedulePendingMove();
                  },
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

                  // Provider Markers (Online providers when searching / payment processing)
                  if (booking.status == BookingStatus.searching ||
                      booking.status == BookingStatus.paymentProcessing)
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
                   if (booking.status != BookingStatus.searching &&
                       booking.status != BookingStatus.paymentProcessing)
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
                          child: (booking.status == BookingStatus.searching ||
                                  booking.status == BookingStatus.paymentProcessing)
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

              // 1b. On-map overlay (status)
              Positioned(
                top: MediaQuery.of(context).padding.top + 12,
                left: 16,
                right: 16,
                child: _buildTopTrackingCard(
                  booking: booking,
                  status: status,
                  subStatus: subStatus,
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
                                          backgroundImage: _isProbablyHttpUrl(booking.providerPhoto)
                                              ? NetworkImage(booking.providerPhoto!.trim())
                                              : null,
                                          child: !_isProbablyHttpUrl(booking.providerPhoto)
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
                                      const SizedBox(width: 12),
                                      Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          IconButton(
                                            onPressed: () => _handleChat(booking),
                                            icon: const Icon(Icons.chat_bubble_outline),
                                            tooltip: 'Chat',
                                          ),
                                          IconButton(
                                            onPressed: () => _handleCall((booking.providerPhone ?? '').trim()),
                                            icon: const Icon(Icons.call),
                                            tooltip: 'Call',
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 24),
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
                                if (booking.otp != null && (booking.status == BookingStatus.confirmed || booking.status == BookingStatus.enRoute || booking.status == BookingStatus.inProgress)) ...[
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
    final normalized = _normalizePhoneNumber(phoneNumber);
    if (normalized.isEmpty) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Phone number not available')),
      );
      return;
    }

    if (kIsWeb) {
      await _showCopyPhoneDialog(normalized);
      return;
    }

    final Uri launchUri = Uri(scheme: 'tel', path: normalized);
    final canLaunch = await canLaunchUrl(launchUri);
    if (canLaunch) {
      await launchUrl(launchUri, mode: LaunchMode.externalApplication);
      return;
    }

    if (mounted) {
      await _showCopyPhoneDialog(normalized);
    }
  }

  void _handleChat(Booking booking) {
    final providerId = booking.providerId?.trim();
    if (providerId == null || providerId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Provider not assigned yet')),
      );
      return;
    }

    final args = ChatRoomPageArgs(
      jobId: booking.id,
      jobTitle: booking.serviceName,
      otherUserId: providerId,
      otherUserName: (booking.providerName?.trim().isNotEmpty ?? false)
          ? booking.providerName!.trim()
          : 'Provider',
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
                    backgroundImage: _isProbablyHttpUrl(photoUrl)
                        ? NetworkImage(photoUrl!.trim())
                        : null,
                    child: !_isProbablyHttpUrl(photoUrl)
                        ? const Icon(Icons.person, size: 30)
                        : null,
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

