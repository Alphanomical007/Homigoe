import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../shared/providers/location_provider.dart';

final locationServiceProvider = Provider<LocationService>((ref) {
  return LocationService(ref);
});

final userLocationProvider = FutureProvider<Position?>((ref) async {
  final service = ref.watch(locationServiceProvider);
  return await service.getCurrentPosition();
});

class LocationService {
  final Ref? _ref;

  LocationService([this._ref]);

  Future<void> ensureAddress() async {
    final ref = _ref;
    if (ref == null) return;
    
    try {
      final position = await getCurrentPosition();
      if (position != null) {
        try {
           List<Placemark> placemarks = await placemarkFromCoordinates(
             position.latitude,
             position.longitude,
           );
           
           if (placemarks.isNotEmpty) {
             final place = placemarks.first;
             final address = '${place.street}, ${place.subLocality}, ${place.locality}';
             ref.read(currentAddressProvider.notifier).state = address;
           } else {
             ref.read(currentAddressProvider.notifier).state = 'Unknown Location';
           }
           
        } catch (e) {
           // Fallback if geocoding fails (e.g. on web sometimes)
           ref.read(currentAddressProvider.notifier).state = 'Lat: ${position.latitude.toStringAsFixed(4)}';
        }
      } else {
        ref.read(currentAddressProvider.notifier).state = 'Location not available';
      }
    } catch (e) {
      ref.read(currentAddressProvider.notifier).state = 'Location error';
    }
  }

  Future<bool> handlePermission() async {
    bool serviceEnabled;
    LocationPermission permission;

    // Test if location services are enabled.
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return false;
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return false;
      }
    }
    
    if (permission == LocationPermission.deniedForever) {
      return false;
    } 

    return true;
  }

  Future<Position?> getCurrentPosition() async {
    final hasPermission = await handlePermission();
    if (!hasPermission) return null;

    return await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
      ),
    );
  }
  
  // Calculate distance in KM between two coordinates
  double distanceBetween(double startLat, double startLng, double endLat, double endLng) {
    return Geolocator.distanceBetween(startLat, startLng, endLat, endLng) / 1000;
  }
}
