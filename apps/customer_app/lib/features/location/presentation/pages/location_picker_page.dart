import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import '../../../../shared/theme/design_tokens.dart';

/// Represents a map-picked location with both coordinates and a human-readable address.
class PickedLocation {
  const PickedLocation({
    required this.coordinate,
    required this.address,
    this.placemark,
  });

  final LatLng coordinate;
  final String address;
  final Placemark? placemark;
}

/// Full-screen map that lets the customer fine-tune the service address.
class LocationPickerPage extends StatefulWidget {
  const LocationPickerPage({super.key, this.initialPosition, this.initialAddress});

  final LatLng? initialPosition;
  final String? initialAddress;

  /// Pushes the location picker on top of the current navigation stack.
  static Future<PickedLocation?> push(
    BuildContext context, {
    LatLng? initialPosition,
    String? initialAddress,
  }) {
    return Navigator.of(context).push<PickedLocation>(
      MaterialPageRoute(
        builder: (_) => LocationPickerPage(
          initialPosition: initialPosition,
          initialAddress: initialAddress,
        ),
      ),
    );
  }

  @override
  State<LocationPickerPage> createState() => _LocationPickerPageState();
}

class _LocationPickerPageState extends State<LocationPickerPage> {
  static const LatLng _kolkataFallback = LatLng(22.5743533, 88.3628733);

  final MapController _mapController = MapController();

  LatLng _selectedCoordinate = _kolkataFallback;
  String? _resolvedAddress;
  Placemark? _latestPlacemark;

  bool _isResolvingAddress = false;
  bool _isRecentering = false;
  String? _errorMessage;
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _selectedCoordinate = widget.initialPosition ?? _kolkataFallback;
    _resolvedAddress = widget.initialAddress;
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.initialPosition != null) {
          _resolveAddress(_selectedCoordinate);
      } else {
        _locateUser();
      }
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _mapController.dispose();
    super.dispose();
  }

  Future<void> _locateUser() async {
    setState(() {
      _isRecentering = true;
      _errorMessage = null;
    });

    try {
      final Position position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
      );
      final LatLng target = LatLng(position.latitude, position.longitude);
      _mapController.move(target, 16);
      setState(() => _selectedCoordinate = target);
      await _resolveAddress(target);
    } on PermissionDeniedException catch (error) {
      setState(() => _errorMessage = 'Location permission denied: ${error.message ?? ''}'.trim());
    } on LocationServiceDisabledException {
      setState(() => _errorMessage = 'Location services are disabled. Enable them to recenter.');
    } catch (error) {
      setState(() => _errorMessage = 'Unable to determine current location: $error');
    } finally {
      if (mounted) {
        setState(() => _isRecentering = false);
      }
    }
  }

  Future<void> _resolveAddress(LatLng coordinate) async {
    setState(() {
      _isResolvingAddress = true;
      _errorMessage = null;
    });

    try {
      final List<Placemark> placemarks = await placemarkFromCoordinates(
        coordinate.latitude,
        coordinate.longitude,
      );
      if (placemarks.isEmpty) {
        setState(() => _resolvedAddress = 'Address unavailable for this point');
        return;
      }
      final Placemark place = placemarks.first;
      final List<String> components = [];
      void addIfPresent(String? value) {
        if (value != null) {
          final trimmed = value.trim();
          if (trimmed.isNotEmpty) {
            components.add(trimmed);
          }
        }
      }

      addIfPresent(place.street);
      addIfPresent(place.subLocality);
      addIfPresent(place.locality);
      addIfPresent(place.administrativeArea);
      addIfPresent(place.postalCode);
      addIfPresent(place.country);

      setState(() {
        _resolvedAddress = components.join(', ');
        _latestPlacemark = place;
      });
    } catch (error) {
      setState(() {
        _resolvedAddress = 'Tap confirm to use coordinates';
        _errorMessage = 'Reverse geocoding failed: ${_cleanErrorMessage(error)}';
        _latestPlacemark = null;
      });
    } finally {
      if (mounted) {
        setState(() => _isResolvingAddress = false);
      }
    }
  }

  String _cleanErrorMessage(dynamic error) {
      return error.toString().replaceAll('Exception:', '').trim();
  }

  void _onMapPositionChanged(MapCamera camera, bool hasGesture) {
    if (hasGesture) {
      setState(() => _selectedCoordinate = camera.center);
      
      if (_debounce?.isActive ?? false) _debounce!.cancel();
      _debounce = Timer(const Duration(milliseconds: 600), () {
        _resolveAddress(camera.center);
      });
    }
  }

  Future<void> _handleConfirm() async {
    if (_resolvedAddress == null || _resolvedAddress!.isEmpty) {
      await _resolveAddress(_selectedCoordinate);
    }
    if (!mounted) return;
    Navigator.of(context).pop(
      PickedLocation(
        coordinate: _selectedCoordinate,
        address: _resolvedAddress ?? 'Selected location (${_selectedCoordinate.latitude.toStringAsFixed(5)}, ${_selectedCoordinate.longitude.toStringAsFixed(5)})',
        placemark: _latestPlacemark,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final address = _resolvedAddress ?? 'Finding address…';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pin service location'),
        actions: [
          TextButton(
            onPressed: _handleConfirm,
            child: const Text('Use this'),
          ),
        ],
      ),
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: _selectedCoordinate,
              initialZoom: 16.0,
              onPositionChanged: _onMapPositionChanged,
              interactionOptions: const InteractionOptions(
                flags: InteractiveFlag.all & ~InteractiveFlag.rotate, 
              ),
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.homigoe.customer_app',
                // Important: Always follow OSM's usage policy using a user agent
              ),
              // Show a marker always at the center of the screen/map
              // But actually, we want the "pin" to stay fixed at center while map moves
              // So we don't necessarily need a MarkerLayer for the selection pin
              // We can just put a centered Icon over the map.
              // However, showing a marker at the _selectedCoordinate is also fine.
            ],
          ),
           
          // Centered Pin
          IgnorePointer(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 60), // Adjusted to align tip with center (Icon 54 + Dot 6)
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.surface, // Add background to circle for contrast
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.2),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.location_on_rounded,
                        size: 54,
                        color: DesignTokens.primary,
                      ),
                    ),
                    // Shadow dot at the actual point
                    Container(
                      width: 6,
                      height: 6,
                      margin: const EdgeInsets.only(top: 2), // Tiny gap
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.5),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          Positioned(
            right: 16,
            bottom: 180, // Moved up slightly to clear the card
            child: FloatingActionButton(
              heroTag: 'recenter_btn',
              onPressed: _isRecentering ? null : _locateUser,
              backgroundColor: Theme.of(context).colorScheme.surface,
               foregroundColor: Theme.of(context).colorScheme.primary,
              child: _isRecentering
                  ? const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.my_location),
            ),
          ),
          Positioned(
            left: 16,
            right: 16,
            bottom: 24,
            child: _LocationSummaryCard(
              isBusy: _isResolvingAddress,
              address: address,
              error: _errorMessage,
              onConfirm: _handleConfirm,
            ),
          ),
        ],
      ),
    );
  }
}

class _LocationSummaryCard extends StatelessWidget {
  const _LocationSummaryCard({
    required this.isBusy,
    required this.address,
    required this.error,
    required this.onConfirm,
  });

  final bool isBusy;
  final String address;
  final String? error;
  final VoidCallback onConfirm;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      elevation: 8,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (error != null) ...[
              Text(
                error!,
                style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.error),
              ),
              const SizedBox(height: 8),
            ],
            Row(
              children: [
                const Icon(Icons.place_outlined, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    address,
                    style: theme.textTheme.bodyLarge,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (isBusy) ...[
                  const SizedBox(width: 12),
                  const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: onConfirm,
                child: const Text('Use this location'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
