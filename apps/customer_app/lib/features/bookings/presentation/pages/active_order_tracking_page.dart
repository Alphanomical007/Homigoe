import 'package:flutter/foundation.dart';
import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;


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

class _ActiveOrderTrackingPageState extends ConsumerState<ActiveOrderTrackingPage>
  with SingleTickerProviderStateMixin {
  final MapController _mapController = MapController();
  final Distance _distance = const Distance();
  bool _hasCenteredOnProvider = false;
  bool _mapReady = false;
  LatLng? _pendingMoveCenter;
  double? _pendingMoveZoom;
  bool _pendingMoveScheduled = false;
  bool _isAutoFollowEnabled = true;
  LatLng? _lastCameraCenter;

  late final AnimationController _providerMoveController;
  LatLng? _animatedProviderLatLng;
  LatLng? _providerFromLatLng;
  LatLng? _providerToLatLng;
  double _animatedProviderHeading = 0.0;
  double _providerFromHeading = 0.0;
  double _providerToHeading = 0.0;
  LatLng? _queuedProviderLatLng;
  double? _queuedProviderHeading;
  bool _providerAnimationQueued = false;
  List<LatLng>? _roadRoutePoints;
  String? _roadRouteKey;
  bool _isFetchingRoadRoute = false;

  static const double _providerMoveThresholdMeters = 2.5;
  static const double _defaultProviderSpeedKmph = 22.0;
  static const double _cameraFollowThresholdMeters = 25.0;

  @override
  void initState() {
    super.initState();
    _providerMoveController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..addListener(_onProviderMoveTick);
  }

  @override
  void dispose() {
    _providerMoveController
      ..removeListener(_onProviderMoveTick)
      ..dispose();
    super.dispose();
  }

  void _onProviderMoveTick() {
    final from = _providerFromLatLng;
    final to = _providerToLatLng;
    if (from == null || to == null || !mounted) return;

    final t = Curves.easeOutCubic.transform(_providerMoveController.value);
    final lat = from.latitude + (to.latitude - from.latitude) * t;
    final lng = from.longitude + (to.longitude - from.longitude) * t;
    final heading = _lerpHeading(_providerFromHeading, _providerToHeading, t);

    setState(() {
      _animatedProviderLatLng = LatLng(lat, lng);
      _animatedProviderHeading = heading;
    });
  }

  double _normalizeHeading(double value) {
    var normalized = value % 360;
    if (normalized < 0) normalized += 360;
    return normalized;
  }

  double _lerpHeading(double from, double to, double t) {
    final start = _normalizeHeading(from);
    final end = _normalizeHeading(to);
    var diff = end - start;
    if (diff > 180) diff -= 360;
    if (diff < -180) diff += 360;
    return _normalizeHeading(start + diff * t);
  }

  bool _hasProviderMoved(LatLng a, LatLng b) {
    final meters = _distance.as(LengthUnit.Meter, a, b);
    return meters >= _providerMoveThresholdMeters;
  }

  void _scheduleProviderAnimation(LatLng target, double heading) {
    final normalizedHeading = _normalizeHeading(heading);
    final previousTarget = _providerToLatLng;
    final headingChanged = (_providerToHeading - normalizedHeading).abs() >= 1;
    final positionChanged =
        previousTarget == null || _hasProviderMoved(previousTarget, target);

    if (!positionChanged && !headingChanged) {
      return;
    }

    _queuedProviderLatLng = target;
    _queuedProviderHeading = normalizedHeading;

    if (_providerAnimationQueued) return;
    _providerAnimationQueued = true;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _providerAnimationQueued = false;
      if (!mounted) return;

      final queuedTarget = _queuedProviderLatLng;
      final queuedHeading = _queuedProviderHeading;
      if (queuedTarget == null || queuedHeading == null) return;

      _queuedProviderLatLng = null;
      _queuedProviderHeading = null;
      _startProviderAnimation(queuedTarget, queuedHeading);
    });
  }

  void _startProviderAnimation(LatLng target, double heading) {
    if (_animatedProviderLatLng == null) {
      _providerFromLatLng = target;
      _providerToLatLng = target;
      _providerFromHeading = heading;
      _providerToHeading = heading;
      _animatedProviderLatLng = target;
      _animatedProviderHeading = heading;
      return;
    }

    _providerMoveController.stop();
    _providerFromLatLng = _animatedProviderLatLng;
    _providerToLatLng = target;
    _providerFromHeading = _animatedProviderHeading;
    _providerToHeading = heading;
    _providerMoveController.forward(from: 0.0);
  }

  List<LatLng> _buildRoutePoints(LatLng from, LatLng to) {
    final distanceMeters = _distance.as(LengthUnit.Meter, from, to);
    final pointCount = (distanceMeters / 150).clamp(8, 28).round();
    final points = <LatLng>[];

    for (var i = 0; i <= pointCount; i++) {
      final t = i / pointCount;
      final lat = from.latitude + (to.latitude - from.latitude) * t;
      final lng = from.longitude + (to.longitude - from.longitude) * t;
      points.add(LatLng(lat, lng));
    }

    return points;
  }

  String _routeKey(LatLng from, LatLng to) {
    String normalized(double value) => value.toStringAsFixed(4);
    return '${normalized(from.latitude)},${normalized(from.longitude)}->${normalized(to.latitude)},${normalized(to.longitude)}';
  }

  Future<void> _ensureRoadRoute(LatLng from, LatLng to) async {
    final key = _routeKey(from, to);
    if (_roadRouteKey == key || _isFetchingRoadRoute) return;

    _isFetchingRoadRoute = true;
    _roadRouteKey = key;

    try {
      final uri = Uri.parse(
        'https://router.project-osrm.org/route/v1/driving/'
        '${from.longitude},${from.latitude};${to.longitude},${to.latitude}'
        '?overview=full&geometries=geojson',
      );

      final response = await http.get(uri).timeout(const Duration(seconds: 8));
      if (response.statusCode != 200) return;

      final body = jsonDecode(response.body) as Map<String, dynamic>;
      final routes = body['routes'];
      if (routes is! List || routes.isEmpty) return;
      final route = routes.first;
      if (route is! Map<String, dynamic>) return;
      final geometry = route['geometry'];
      if (geometry is! Map<String, dynamic>) return;
      final coordinates = geometry['coordinates'];
      if (coordinates is! List) return;

      final points = <LatLng>[];
      for (final coordinate in coordinates) {
        if (coordinate is! List || coordinate.length < 2) continue;
        final lon = (coordinate[0] as num?)?.toDouble();
        final lat = (coordinate[1] as num?)?.toDouble();
        if (lat == null || lon == null) continue;
        points.add(LatLng(lat, lon));
      }

      if (!mounted || points.length < 2) return;
      setState(() {
        _roadRoutePoints = points;
      });
    } catch (_) {
      // Fallback remains straight-line interpolation.
    } finally {
      _isFetchingRoadRoute = false;
    }
  }

  String? _buildEtaText({
    required BookingStatus bookingStatus,
    required LatLng? provider,
    required LatLng customer,
  }) {
    if (provider == null) return null;
    if (bookingStatus == BookingStatus.searching ||
        bookingStatus == BookingStatus.paymentProcessing) {
      return null;
    }

    final distanceKm = _distance.as(LengthUnit.Kilometer, provider, customer);
    if (!distanceKm.isFinite) return null;

    if (bookingStatus == BookingStatus.inProgress) {
      return '${distanceKm.toStringAsFixed(1)} km away';
    }

    final etaMinutes = math.max(
      1,
      ((distanceKm / _defaultProviderSpeedKmph) * 60).round(),
    );
    return '$etaMinutes min • ${distanceKm.toStringAsFixed(1)} km';
  }

  bool _canFollowProvider(BookingStatus status) {
    return status == BookingStatus.confirmed ||
        status == BookingStatus.enRoute ||
        status == BookingStatus.inProgress;
  }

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

  void _followProviderCamera(LatLng center, {double zoom = 15.0}) {
    if (!_isAutoFollowEnabled) return;

    final previousCenter = _lastCameraCenter;
    final shouldMove = previousCenter == null ||
        _distance.as(LengthUnit.Meter, previousCenter, center) >=
            _cameraFollowThresholdMeters;

    if (!shouldMove) return;

    _moveMapSafe(center, zoom);
    _lastCameraCenter = center;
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
        double providerHeading = _animatedProviderHeading;
        
        // Live Provider Location tracking
        if (booking.providerId != null) {
          final locationAsync = ref.watch(providerLocationStreamProvider(booking.providerId!));
          final loc = locationAsync.valueOrNull;
          if (loc != null && loc['latitude'] != null && loc['longitude'] != null) {
            final currentProviderLatLng = LatLng(loc['latitude'], loc['longitude']);
            final currentProviderHeading =
                (loc['heading'] as num?)?.toDouble() ?? _animatedProviderHeading;

            _scheduleProviderAnimation(currentProviderLatLng, currentProviderHeading);

            providerLatLng = _animatedProviderLatLng ?? currentProviderLatLng;
            providerHeading = _animatedProviderLatLng == null
                ? _normalizeHeading(currentProviderHeading)
                : _animatedProviderHeading;

            // Auto-center map on provider once if available
            if (!_hasCenteredOnProvider) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                _moveMapSafe(currentProviderLatLng, 15.0);
                _lastCameraCenter = currentProviderLatLng;
              });
              _hasCenteredOnProvider = true;
            } else {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (!mounted) return;
                if (providerLatLng == null) return;
                if (!_canFollowProvider(booking.status)) return;
                _followProviderCamera(providerLatLng);
              });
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

        final etaText = _buildEtaText(
          bookingStatus: booking.status,
          provider: providerLatLng,
          customer: customerLatLng,
        );
        final bool showStartOtpOnMap = booking.otp != null &&
            (booking.status == BookingStatus.confirmed ||
                booking.status == BookingStatus.enRoute ||
                booking.status == BookingStatus.inProgress);
        if (providerLatLng != null) {
          final currentProviderLatLng = providerLatLng;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted) return;
            _ensureRoadRoute(currentProviderLatLng, customerLatLng);
          });
        }

        final routePoints = providerLatLng == null
            ? null
            : (_roadRoutePoints ?? _buildRoutePoints(providerLatLng, customerLatLng));
        if (etaText != null) {
          if (booking.status == BookingStatus.enRoute) {
            subStatus = 'Provider is on the way • ETA $etaText';
          } else if (booking.status == BookingStatus.confirmed) {
            subStatus = 'Provider assigned • ETA $etaText';
          } else if (booking.status == BookingStatus.inProgress) {
            subStatus = 'Provider is working • $etaText';
          }
        }

        return Scaffold(
          extendBodyBehindAppBar: true,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            leading: Container(
              margin: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                shape: BoxShape.circle,
                boxShadow: const [BoxShadow(blurRadius: 4, color: Colors.black12)],
              ),
              child: BackButton(color: Theme.of(context).colorScheme.onSurface),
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
                  if (routePoints != null && booking.status != BookingStatus.searching)
                    PolylineLayer(
                      polylines: [
                        Polyline(
                          points: routePoints,
                          color: Colors.blue.withValues(alpha: 0.15),
                          strokeWidth: 8.0,
                        ),
                        Polyline(
                          points: routePoints,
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
                                angle: providerHeading * (math.pi / 180),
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

              if (etaText != null && providerLatLng != null)
                Positioned(
                  top: MediaQuery.of(context).padding.top + 108,
                  left: 16,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surface,
                      borderRadius: BorderRadius.circular(999),
                      boxShadow: const [
                        BoxShadow(
                          color: Colors.black12,
                          blurRadius: 8,
                          offset: Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.two_wheeler,
                          size: 16,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'ETA $etaText',
                          style: Theme.of(context).textTheme.labelLarge?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                      ],
                    ),
                  ),
                ),

              if (showStartOtpOnMap)
                Positioned(
                  bottom: 132,
                  left: 16,
                  right: 16,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.25),
                      ),
                      boxShadow: const [
                        BoxShadow(
                          color: Colors.black12,
                          blurRadius: 10,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.lock_outline,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Start OTP: ${booking.otp!}',
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 1.0,
                                ),
                          ),
                        ),
                        TextButton.icon(
                          onPressed: () async {
                            final messenger = ScaffoldMessenger.of(context);
                            await Clipboard.setData(ClipboardData(text: booking.otp!));
                            if (!mounted) return;
                            messenger.showSnackBar(
                              const SnackBar(content: Text('OTP copied')),
                            );
                          },
                          icon: const Icon(Icons.copy, size: 16),
                          label: const Text('Copy'),
                        ),
                      ],
                    ),
                  ),
                ),

              Positioned(
                bottom: 24,
                right: 16,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    FloatingActionButton.small(
                      heroTag: 'customer_recenter_map_btn_${widget.bookingId}',
                      tooltip: 'Recenter map',
                      backgroundColor: Theme.of(context).colorScheme.surface,
                      foregroundColor: Theme.of(context).colorScheme.primary,
                      onPressed: () {
                        if (providerLatLng != null && _canFollowProvider(booking.status)) {
                          _moveMapSafe(providerLatLng, 15.0);
                          _lastCameraCenter = providerLatLng;
                        } else {
                          _moveMapSafe(customerLatLng, 15.0);
                          _lastCameraCenter = customerLatLng;
                        }
                      },
                      child: const Icon(Icons.center_focus_strong),
                    ),
                    const SizedBox(height: 10),
                    FloatingActionButton.small(
                      heroTag: 'customer_follow_map_btn_${widget.bookingId}',
                      tooltip: _isAutoFollowEnabled
                          ? 'Disable auto-follow'
                          : 'Enable auto-follow',
                      backgroundColor: Theme.of(context).colorScheme.surface,
                      foregroundColor: _isAutoFollowEnabled
                          ? Theme.of(context).colorScheme.primary
                          : Theme.of(context).colorScheme.onSurfaceVariant,
                      onPressed: () {
                        setState(() {
                          _isAutoFollowEnabled = !_isAutoFollowEnabled;
                        });
                        if (_isAutoFollowEnabled &&
                            providerLatLng != null &&
                            _canFollowProvider(booking.status)) {
                          _followProviderCamera(providerLatLng);
                        }
                      },
                      child: Icon(
                        _isAutoFollowEnabled
                            ? Icons.my_location
                            : Icons.location_searching,
                      ),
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
                  final sheetTheme = Theme.of(context);
                  final sheetCs = sheetTheme.colorScheme;

                  return Container(
                    decoration: BoxDecoration(
                      color: sheetCs.surface,
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.08),
                          blurRadius: 20,
                          offset: const Offset(0, -5),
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
                                color: sheetCs.outlineVariant,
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
                                          border: Border.all(color: sheetCs.primary, width: 2),
                                        ),
                                        child: CircleAvatar(
                                          radius: 28,
                                          backgroundColor: sheetCs.surfaceContainerHighest,
                                          backgroundImage: _isProbablyHttpUrl(booking.providerPhoto)
                                              ? NetworkImage(booking.providerPhoto!.trim())
                                              : null,
                                          child: !_isProbablyHttpUrl(booking.providerPhoto)
                                              ? Icon(Icons.person, color: sheetCs.onSurfaceVariant)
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
                                              style: sheetTheme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                                            ),
                                            const SizedBox(height: 4),
                                            Row(
                                              children: [
                                                Container(
                                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                                  decoration: BoxDecoration(
                                                    color: Colors.amber.withValues(alpha: 0.15),
                                                    borderRadius: BorderRadius.circular(6),
                                                  ),
                                                  child: Row(
                                                    children: [
                                                      const Icon(Icons.star_rounded, color: Colors.amber, size: 14),
                                                      const SizedBox(width: 2),
                                                      Text(
                                                        (booking.providerRating ?? 4.8).toStringAsFixed(1),
                                                        style: sheetTheme.textTheme.labelSmall?.copyWith(
                                                          fontWeight: FontWeight.bold,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                                const SizedBox(width: 8),
                                                Icon(Icons.verified_user, size: 14, color: sheetCs.primary),
                                                const SizedBox(width: 2),
                                                Text(
                                                  'Verified',
                                                  style: sheetTheme.textTheme.labelSmall?.copyWith(
                                                    color: sheetCs.primary,
                                                    fontWeight: FontWeight.bold,
                                                  ),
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
                            // Searching State — engaging "finding provider" experience
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                              child: Column(
                                children: [
                                  // Animated radar / searching indicator
                                  SizedBox(
                                    width: 80,
                                    height: 80,
                                    child: Stack(
                                      alignment: Alignment.center,
                                      children: [
                                        // Outer pulsing ring
                                        TweenAnimationBuilder<double>(
                                          tween: Tween(begin: 0.6, end: 1.0),
                                          duration: const Duration(milliseconds: 1200),
                                          curve: Curves.easeInOut,
                                          builder: (_, value, child) {
                                            return Transform.scale(
                                              scale: value,
                                              child: Container(
                                                width: 80,
                                                height: 80,
                                                decoration: BoxDecoration(
                                                  shape: BoxShape.circle,
                                                  border: Border.all(
                                                    color: sheetCs.tertiary.withValues(alpha: 1.0 - value),
                                                    width: 2,
                                                  ),
                                                ),
                                              ),
                                            );
                                          },
                                          onEnd: () {},
                                        ),
                                        // Middle ring
                                        Container(
                                          width: 56,
                                          height: 56,
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            color: sheetCs.tertiary.withValues(alpha: 0.08),
                                            border: Border.all(
                                              color: sheetCs.tertiary.withValues(alpha: 0.2),
                                              width: 1.5,
                                            ),
                                          ),
                                        ),
                                        // Center icon
                                        Container(
                                          width: 40,
                                          height: 40,
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            color: sheetCs.tertiary,
                                          ),
                                          child: Icon(Icons.radar, color: sheetCs.onTertiary, size: 22),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  Text(
                                    'Finding a provider near you',
                                    style: sheetTheme.textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    "Hold tight — we're connecting you with the best available provider in your area",
                                    style: sheetTheme.textTheme.bodySmall?.copyWith(
                                      color: sheetCs.onSurfaceVariant,
                                      height: 1.4,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                  const SizedBox(height: 16),
                                  // Progress bar
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(4),
                                    child: LinearProgressIndicator(
                                      minHeight: 4,
                                      backgroundColor: sheetCs.tertiary.withValues(alpha: 0.15),
                                      color: sheetCs.tertiary,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  // Tips row
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(Icons.info_outline, size: 14, color: sheetCs.onSurfaceVariant),
                                      const SizedBox(width: 6),
                                      Text(
                                        'Usually takes 1-3 minutes',
                                        style: sheetTheme.textTheme.labelSmall?.copyWith(
                                          color: sheetCs.onSurfaceVariant,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),

                          // Service & Payment Details
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 24),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Divider(color: sheetCs.outlineVariant.withValues(alpha: 0.5)),
                                const SizedBox(height: 8),

                                // Instructions
                                if (booking.instructions != null && booking.instructions!.isNotEmpty) ...[
                                  Row(
                                    children: [
                                      Icon(Icons.note_alt_outlined, size: 18, color: sheetCs.primary),
                                      const SizedBox(width: 8),
                                      Text(
                                        'Instructions',
                                        style: sheetTheme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: sheetCs.surfaceContainerHighest.withValues(alpha: 0.5),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      booking.instructions!,
                                      style: sheetTheme.textTheme.bodyMedium,
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                ],

                                // Order summary card
                                Container(
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: sheetCs.surfaceContainerHighest.withValues(alpha: 0.4),
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                      color: sheetCs.outlineVariant.withValues(alpha: 0.3),
                                    ),
                                  ),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Icon(Icons.receipt_long_outlined, size: 18, color: sheetCs.primary),
                                          const SizedBox(width: 8),
                                          Text(
                                            'Order Summary',
                                            style: sheetTheme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 12),
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Expanded(
                                            child: Row(
                                              children: [
                                                Container(
                                                  padding: const EdgeInsets.all(6),
                                                  decoration: BoxDecoration(
                                                    color: sheetCs.primary.withValues(alpha: 0.1),
                                                    borderRadius: BorderRadius.circular(8),
                                                  ),
                                                  child: Icon(booking.serviceIconData, size: 16, color: sheetCs.primary),
                                                ),
                                                const SizedBox(width: 10),
                                                Expanded(
                                                  child: Text(
                                                    booking.serviceName,
                                                    style: sheetTheme.textTheme.bodyMedium?.copyWith(
                                                      fontWeight: FontWeight.w600,
                                                    ),
                                                    maxLines: 1,
                                                    overflow: TextOverflow.ellipsis,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          Text(
                                            booking.formattedAmount,
                                            style: sheetTheme.textTheme.titleSmall?.copyWith(
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 12),
                                      Divider(height: 1, color: sheetCs.outlineVariant.withValues(alpha: 0.3)),
                                      const SizedBox(height: 12),
                                      Row(
                                        children: [
                                          Icon(
                                            booking.paymentStatus == 'paid'
                                                ? Icons.credit_card
                                                : Icons.payments_outlined,
                                            size: 16,
                                            color: sheetCs.onSurfaceVariant,
                                          ),
                                          const SizedBox(width: 8),
                                          Text(
                                            booking.paymentStatus == 'paid'
                                                ? 'Paid Online'
                                                : 'Cash on Delivery',
                                            style: sheetTheme.textTheme.bodySmall?.copyWith(
                                              color: sheetCs.onSurfaceVariant,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                          const Spacer(),
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                            decoration: BoxDecoration(
                                              color: booking.paymentStatus == 'paid'
                                                  ? sheetCs.primary.withValues(alpha: 0.1)
                                                  : Colors.amber.withValues(alpha: 0.15),
                                              borderRadius: BorderRadius.circular(6),
                                            ),
                                            child: Text(
                                              booking.paymentStatus == 'paid' ? 'Paid' : 'Pending',
                                              style: sheetTheme.textTheme.labelSmall?.copyWith(
                                                fontWeight: FontWeight.w700,
                                                color: booking.paymentStatus == 'paid'
                                                    ? sheetCs.primary
                                                    : Colors.amber.shade800,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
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
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    showModalBottomSheet(
      context: context,
      backgroundColor: colorScheme.surface,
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
                    backgroundColor: colorScheme.surfaceContainerHighest,
                    backgroundImage: _isProbablyHttpUrl(photoUrl)
                        ? NetworkImage(photoUrl!.trim())
                        : null,
                    child: !_isProbablyHttpUrl(photoUrl)
                        ? Icon(Icons.person, size: 30, color: colorScheme.onSurfaceVariant)
                        : null,
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          style: theme.textTheme.titleLarge,
                        ),
                        Text(
                          category,
                          style: theme.textTheme.bodyMedium?.copyWith(
                                color: colorScheme.onSurfaceVariant,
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
                        const Icon(Icons.star_rounded, color: Colors.amber, size: 16),
                        const SizedBox(width: 4),
                        Text(
                          rating.toStringAsFixed(1),
                          style: theme.textTheme.labelMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
            ],
          ),
        );
      },
    );
  }
}

