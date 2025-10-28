import 'dart:async';

import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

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

  final Completer<GoogleMapController> _mapController = Completer();

  LatLng _cameraTarget = _kolkataFallback;
  LatLng _selectedCoordinate = _kolkataFallback;
  String? _resolvedAddress;
  Placemark? _latestPlacemark;

  bool _isResolvingAddress = false;
  bool _isRecentering = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _selectedCoordinate = widget.initialPosition ?? _kolkataFallback;
    _cameraTarget = _selectedCoordinate;
    _resolvedAddress = widget.initialAddress;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _resolveAddress(_selectedCoordinate);
      if (widget.initialPosition == null) {
        _locateUser();
      }
    });
  }

  @override
  void dispose() {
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
      await _animateTo(target);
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

  Future<void> _animateTo(LatLng position) async {
    if (!_mapController.isCompleted) {
      return;
    }
    final controller = await _mapController.future;
    await controller.animateCamera(
      CameraUpdate.newCameraPosition(
        CameraPosition(target: position, zoom: 16),
      ),
    );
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
        _errorMessage = 'Reverse geocoding failed: $error';
        _latestPlacemark = null;
      });
    } finally {
      if (mounted) {
        setState(() => _isResolvingAddress = false);
      }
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
          GoogleMap(
            initialCameraPosition: CameraPosition(target: _selectedCoordinate, zoom: 16),
            onMapCreated: (controller) => _mapController.complete(controller),
            myLocationButtonEnabled: false,
            myLocationEnabled: true,
            zoomControlsEnabled: false,
            onCameraMove: (position) {
              _cameraTarget = position.target;
              setState(() => _selectedCoordinate = position.target);
            },
            onCameraIdle: () => _resolveAddress(_cameraTarget),
          ),
          const Center(
            child: Icon(
              Icons.location_on,
              size: 36,
              color: Colors.redAccent,
            ),
          ),
          Positioned(
            right: 16,
            bottom: 160,
            child: FloatingActionButton(
              onPressed: _isRecentering ? null : _locateUser,
              child: _isRecentering
                  ? const CircularProgressIndicator(strokeWidth: 2)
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
