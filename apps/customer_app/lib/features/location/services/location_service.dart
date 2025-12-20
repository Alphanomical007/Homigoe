import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';

import '../../../shared/providers/location_provider.dart';

/// Provides utilities for fetching and caching the user's current address.
final locationServiceProvider = Provider<LocationService>((ref) {
  return LocationService(ref);
});

/// Convenience type for emitting status messages while requesting location.
typedef LocationStatusCallback = void Function(String status);

/// Result of attempting to resolve and persist the user's current address.
class LocationFetchResult {
  const LocationFetchResult._({
    required this.success,
    this.address,
    this.error,
    this.fromCache = false,
  });

  final bool success;
  final String? address;
  final String? error;
  final bool fromCache;

  bool get hasAddress => success && (address != null && address!.isNotEmpty);

  factory LocationFetchResult.success(String address) {
    return LocationFetchResult._(success: true, address: address);
  }

  factory LocationFetchResult.cached(String address) {
    return LocationFetchResult._(
      success: true,
      address: address,
      fromCache: true,
    );
  }

  factory LocationFetchResult.failure(String message) {
    return LocationFetchResult._(success: false, error: message);
  }
}

/// Handles retrieving the user's current position, converting it to a
/// readable address, and storing it in shared providers for the rest of the
/// application to consume.
class LocationService {
  LocationService(this._ref);

  final Ref _ref;

  Future<LocationFetchResult> ensureAddress({
    bool forceRefresh = false,
    LocationStatusCallback? onStatus,
  }) {
    return fetchCurrentAddress(
      forceRefresh: forceRefresh,
      onStatus: onStatus,
    );
  }

  Future<LocationFetchResult> fetchCurrentAddress({
    bool forceRefresh = false,
    LocationStatusCallback? onStatus,
  }) async {
    final String currentAddress = _ref.read(currentAddressProvider);
    if (!forceRefresh && _isAddressValid(currentAddress)) {
      return LocationFetchResult.cached(currentAddress);
    }

    _setLoading(true);
    _setError(null);

    try {
      onStatus?.call('Checking location services...');
      final bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        const message =
            'Location services are disabled. Please enable them in settings.';
        _setError(message);
        return LocationFetchResult.failure(message);
      }

      onStatus?.call('Requesting location permission...');
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied) {
        const message =
            'Location permission denied. Please grant permission to continue.';
        _setError(message);
        return LocationFetchResult.failure(message);
      }

      if (permission == LocationPermission.deniedForever) {
        const message =
            'Location permissions are permanently denied. Please enable them in app settings.';
        _setError(message);
        return LocationFetchResult.failure(message);
      }

      onStatus?.call('Getting your coordinates...');
      final Position position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          distanceFilter: 10,
        ),
      );

      onStatus?.call('Converting to address...');
      List<Placemark> placemarks;
      try {
        placemarks = await placemarkFromCoordinates(
          position.latitude,
          position.longitude,
        );
      } catch (e) {
        debugPrint('⚠️ Error converting coordinates to address: $e');
        // Fallback or retry logic could go here
        placemarks = [];
      }

      if (placemarks.isEmpty) {
         debugPrint('⚠️ No placemarks found. Returning coordinates as fallback.');
         final fallbackAddress = 
             '${position.latitude.toStringAsFixed(4)}, ${position.longitude.toStringAsFixed(4)}';
         _ref.read(currentAddressProvider.notifier).state = fallbackAddress;
         return LocationFetchResult.success(fallbackAddress);
      }

      final String address = _formatAddress(placemarks.first);
      _ref.read(currentAddressProvider.notifier).state = address;
      onStatus?.call('Location found!');
      debugPrint('✅ Location fetched successfully: $address');
      debugPrint('📍 Coordinates: '
          '${position.latitude}, ${position.longitude}');
      return LocationFetchResult.success(address);
    } on PermissionDeniedException catch (error) {
      final String message = 'Permission denied: ${error.toString()}';
      _setError(message);
      return LocationFetchResult.failure(message);
    } on LocationServiceDisabledException catch (error) {
      final String message =
          'Location service disabled: ${error.toString()}';
      _setError(message);
      return LocationFetchResult.failure(message);
    } catch (error, stackTrace) {
      debugPrint('❌ Unhandled error in LocationService: $error');
      debugPrint('Stack trace: $stackTrace');
      final String message = 'Failed to fetch location: $error';
      _setError(message);
      return LocationFetchResult.failure(message);
    } finally {
      _setLoading(false);
    }
  }

  bool _isAddressValid(String? address) {
    if (address == null || address.isEmpty) {
      return false;
    }
    if (address == 'Location not available') {
      return false;
    }
    return true;
  }

  void _setError(String? message) {
    _ref.read(locationErrorProvider.notifier).state = message;
  }

  void _setLoading(bool value) {
    _ref.read(locationLoadingProvider.notifier).state = value;
  }

  Future<List<String>> searchAddress(String query) async {
    if (query.length < 3) return [];
    
    try {
      List<Location> locations = await locationFromAddress(query);
      if (locations.isEmpty) return [];

      // We only take the top 5 distinct locations to avoid spamming
      final results = <String>{};
      
      for (final loc in locations.take(5)) {
        try {
          // Reverse geocode to get readable address
          List<Placemark> placemarks = await placemarkFromCoordinates(
            loc.latitude,
            loc.longitude,
          );
          if (placemarks.isNotEmpty) {
            results.add(_formatAddress(placemarks.first));
          }
        } catch (_) {
          // Ignore reverse geocode errors for specific items
        }
      }
      
      return results.toList();
    } catch (e) {
      debugPrint('Error searching address: $e');
      return [];
    }
  }

  String _formatAddress(Placemark place) {
    final List<String> parts = <String>[];

    if (place.street != null && place.street!.isNotEmpty) {
      parts.add(place.street!);
    }
    if (place.subLocality != null && place.subLocality!.isNotEmpty) {
      parts.add(place.subLocality!);
    }
    if (place.locality != null && place.locality!.isNotEmpty) {
      parts.add(place.locality!);
    }
    if (place.administrativeArea != null && place.administrativeArea!.isNotEmpty) {
      parts.add(place.administrativeArea!);
    }
    if (place.postalCode != null && place.postalCode!.isNotEmpty) {
      parts.add(place.postalCode!);
    }
    if (place.country != null && place.country!.isNotEmpty) {
      parts.add(place.country!);
    }

    return parts.isNotEmpty ? parts.join(', ') : 'Unknown location';
  }
}
