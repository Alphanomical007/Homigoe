import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import 'package:customer_app/features/bookings/models/booking.dart';
import 'package:action_helpers/action_helpers.dart';
import '../../data/tracking_repository.dart';
import 'package:customer_app/features/chat/presentation/providers/chat_providers.dart';
import 'package:customer_app/features/chat/presentation/pages/chat_detail_page.dart';
import '../providers/tracking_provider.dart';

class LiveTrackingPage extends ConsumerStatefulWidget {
  final Booking booking;

  const LiveTrackingPage({
    super.key,
    required this.booking,
  });

  @override
  ConsumerState<LiveTrackingPage> createState() => _LiveTrackingPageState();
}

class _LiveTrackingPageState extends ConsumerState<LiveTrackingPage> {
  final MapController _mapController = MapController();
  LatLng? _customerLocation;
  bool _isLoadingCustomerLoc = true;
  bool _hasFitBoundsInitially = false;

  @override
  void initState() {
    super.initState();
    _resolveCustomerLocation();
  }

  Future<void> _resolveCustomerLocation() async {
    // 1. Try from booking first
    if (widget.booking.latitude != null && widget.booking.longitude != null) {
      if (mounted) {
        setState(() {
          _customerLocation = LatLng(widget.booking.latitude!, widget.booking.longitude!);
          _isLoadingCustomerLoc = false;
        });
      }
      return;
    }

    // 2. Fallback to current device location
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        // Just use default if disabled to avoid blocking UI
        _useDefaultLocation();
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
           _useDefaultLocation();
           return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        _useDefaultLocation();
        return;
      }

      final pos = await Geolocator.getCurrentPosition();
      if (mounted) {
        setState(() {
          _customerLocation = LatLng(pos.latitude, pos.longitude);
          _isLoadingCustomerLoc = false;
        });
      }
    } catch (e) {
      debugPrint('Error getting location: $e');
      _useDefaultLocation();
    }
  }

  void _useDefaultLocation() {
    if (mounted) {
      setState(() {
        _customerLocation = const LatLng(22.5726, 88.3639); // Kolkata (Default)
        _isLoadingCustomerLoc = false;
      });
    }
  }
  
  @override
  Widget build(BuildContext context) {
    if (_isLoadingCustomerLoc || _customerLocation == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final providerId = widget.booking.providerId;
    if (providerId == null) {
      return _buildMapWithoutProvider();
    }

    final providerLocationAsync = ref.watch(providerLocationStreamProvider(providerId));

    return Scaffold(
      extendBodyBehindAppBar: true,
      body: Stack(
        children: [
          providerLocationAsync.when(
            data: (location) {
              // Create provider LatLng if location exists
              final providerLatLng = location != null 
                  ? LatLng(location.latitude, location.longitude) 
                  : null;

              // Auto-fit bounds logic
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (!_hasFitBoundsInitially && providerLatLng != null) {
                  _fitBounds(providerLatLng);
                  _hasFitBoundsInitially = true; // Only auto-fit once on load
                }
              });
              
              final String eta = _calculateETA(location);
              
              return Stack(
               children: [
                 FlutterMap(
                  mapController: _mapController,
                  options: MapOptions(
                    initialCenter: _customerLocation!,
                    initialZoom: 13.0,
                    interactionOptions: const InteractionOptions(
                      flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
                    ),
                  ),
                  children: [
                    TileLayer(
                      urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName: 'com.homigoe.customer_app',
                    ),
                    // Route Polyline (Currently a direct line, can be upgraded to OSRM later)
                    if (providerLatLng != null && _customerLocation != null)
                      PolylineLayer(
                        polylines: [
                          Polyline(
                            points: [providerLatLng, _customerLocation!],
                            strokeWidth: 4.0,
                            color: Colors.blueAccent,
                          ),
                        ],
                      ),
                    MarkerLayer(
                      markers: _createMarkers(providerLatLng, location?.heading ?? 0),
                    ),
                    // Customer Pulse Circle (Simulated with a large semi-transparent marker for now 
                    // or CircleLayer if we want precise meters)
                    CircleLayer(
                      circles: [
                         CircleMarker(
                          point: _customerLocation!,
                          color: Colors.blue.withValues(alpha: 0.2),
                          borderColor: Colors.blue,
                          borderStrokeWidth: 2,
                          useRadiusInMeter: true,
                          radius: 50, // 50 meters
                        ),
                      ],
                    ),
                  ],
                ),
                 // Top Green Banner (Zomato Style)
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: _buildTopBanner(eta),
                ),
                 // Bottom Provider Card
                Align(
                  alignment: Alignment.bottomCenter,
                  child: _buildTrackingOverlay(eta),
                ),
               ], 
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (err, stack) => Center(child: Text('Error: $err')),
          ),
        ],
      ),
    );
  }

  void _fitBounds(LatLng providerLoc) {
    if (_customerLocation == null) return;
    
    final bounds = LatLngBounds.fromPoints([
      _customerLocation!,
      providerLoc,
    ]);
    
    // Fit bounds with padding
    _mapController.fitCamera(
      CameraFit.bounds(
        bounds: bounds,
        padding: const EdgeInsets.only(top: 150, bottom: 250, left: 50, right: 50),
      ),
    );
  }

  List<Marker> _createMarkers(LatLng? providerLoc, double heading) {
    final markers = <Marker>[];
    
    // Customer Marker
    if (_customerLocation != null) {
      markers.add(
        Marker(
          point: _customerLocation!,
          width: 40,
          height: 40,
          child: const Icon(Icons.location_on, color: Colors.blue, size: 40),
        ),
      );
    }

    // Provider Marker
    if (providerLoc != null) {
      markers.add(
        Marker(
          point: providerLoc,
          width: 50,
          height: 50,
          child: Transform.rotate(
            angle: heading * (3.14159 / 180), // Convert degrees to radians
            child: Container(
               decoration: const BoxDecoration(
                 color: Colors.white,
                 shape: BoxShape.circle,
                 boxShadow: [BoxShadow(blurRadius: 4, color: Colors.black26)],
               ),
               padding: const EdgeInsets.all(4),
               child: const Icon(Icons.navigation, color: Colors.green, size: 30),
            ),
          ), 
        ),
      );
    }
    return markers;
  }
  
  String _calculateETA(ProviderLocation? location) {
    if (location == null || _customerLocation == null) return 'Calculating...';
    
    final distanceInMeters = Geolocator.distanceBetween(
      location.latitude, 
      location.longitude,
      _customerLocation!.latitude, 
      _customerLocation!.longitude
    );
    
    // Assume 30 km/h average city speed = 500 meters/minute
    final minutes = (distanceInMeters / 500).ceil();
    
    if (minutes < 1) return 'Arriving now';
    if (minutes > 60) return '> 1 hour';
    return '$minutes mins';
  }

  Widget _buildMapWithoutProvider() {
    return Scaffold(
      appBar: AppBar(title: const Text('Searching for Provider...')),
      body: const Center(
        child: CircularProgressIndicator(),
      ),
    );
  }

  Widget _buildTopBanner(String eta) {
    return Container(
      padding: EdgeInsets.only(top: MediaQuery.of(context).padding.top + 8, bottom: 16, left: 16, right: 16),
      decoration: BoxDecoration(
        color: Colors.green[700], // Zomato Green
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(24),
          bottomRight: Radius.circular(24),
        ),
        boxShadow: const [
          BoxShadow(color: Color.fromRGBO(0, 0, 0, 0.1), blurRadius: 8, offset: Offset(0, 4)),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.white),
                onPressed: () => Navigator.of(context).pop(),
              ),
              const Text(
                'Order is on the way',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18, 
                  fontWeight: FontWeight.bold
                ),
              ),
              const SizedBox(width: 48), // Balance for back button
            ],
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.green[800],
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.timer, color: Colors.white, size: 16),
                const SizedBox(width: 8),
                Text(
                  'Arriving in $eta', 
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTrackingOverlay(String eta) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(
            color: Color.fromRGBO(0, 0, 0, 0.1),
            blurRadius: 20,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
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
                  backgroundImage: widget.booking.providerPhoto != null
                      ? NetworkImage(widget.booking.providerPhoto!)
                      : null,
                  backgroundColor: Colors.grey[200],
                  child: widget.booking.providerPhoto == null
                      ? const Icon(Icons.person, size: 30, color: Colors.grey)
                      : null,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.booking.providerName ?? 'Delivery Partner',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.green[50],
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            '4.9 ★', // Mock rating, fetch if available
                            style: TextStyle(color: Colors.green[700], fontSize: 12, fontWeight: FontWeight.bold),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Vaccinated',
                          style: TextStyle(color: Colors.grey[600], fontSize: 13),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              // Call Button
              _buildActionButton(
                icon: Icons.call,
                color: Colors.red[50]!,
                iconColor: Colors.red,
                onTap: () async {
                  await ActionHelpers.makePhoneCall(context, widget.booking.providerPhone);
                },
              ),
            ],
          ),
          const SizedBox(height: 20),
          
          // "On the way" message bubble
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.grey[50],
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey[200]!),
            ),
            child: Row(
              children: [
                const Icon(Icons.chat_bubble_outline, color: Colors.grey, size: 20),
                const SizedBox(width: 12),
                 const Expanded(
                  child: Text(
                    'I am on the way to your location',
                    style: TextStyle(color: Colors.black87, fontStyle: FontStyle.italic),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Chat Button (Full Width)
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => _handleChatPressed(context, ref),
              icon: const Icon(Icons.chat),
              label: const Text('Chat with Partner'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green[700], // Zomato Primary
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 0,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required Color color,
    required Color iconColor,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: iconColor),
      ),
    );
  }

  Future<void> _handleChatPressed(BuildContext context, WidgetRef ref) async {
    final booking = widget.booking;
    final providerId = booking.providerId;
    
    if (providerId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Cannot chat: Provider not assigned yet')),
      );
      return;
    }

    try {
      // Show loading indicator
      if (!context.mounted) return;
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => const Center(child: CircularProgressIndicator()),
      );

      final threadId = await ref.read(getOrCreateChatThreadProvider(
        GetOrCreateChatThreadParams(
          userId: booking.userId,
          providerId: providerId,
          serviceId: booking.id,
          serviceName: booking.serviceName,
          providerImageUrl: booking.providerPhoto,
          providerName: booking.providerName,
        )
      ).future);

      if (context.mounted) {
        Navigator.of(context).pop(); // Remove loading
        
        // Construct a ChatThread object to pass to the detail page
        final chatThread = ChatThread(
          id: threadId,
          userId: booking.userId,
          providerId: providerId,
          serviceId: booking.id,
          serviceName: booking.serviceName,
          lastMessage: '', 
          lastMessageTime: DateTime.now(),
          unreadCount: 0,
          providerImageUrl: booking.providerPhoto,
          providerName: booking.providerName,
          participants: [booking.userId, providerId], 
        );

        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => ChatDetailPage(chatThread: chatThread),
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        Navigator.of(context).pop(); // Remove loading
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error starting chat: $e')),
        );
      }
    }
  }
}
