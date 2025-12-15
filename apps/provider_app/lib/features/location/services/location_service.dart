
import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

/// Service responsible for tracking the provider's location and updating it in Firestore.
class LocationService {
  LocationService(this._firestore, this._auth);

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;
  StreamSubscription<Position>? _positionSubscription;

  /// Starts tracking the provider's location and updates Firestore.
  /// 
  /// Throws [LocationServiceException] if permissions are denied or services are disabled.
  Future<void> startTracking() async {
    final user = _auth.currentUser;
    if (user == null) return;

    // Check services
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw const LocationServiceException('Location services are disabled.');
    }

    // Check permissions
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw const LocationServiceException('Location permissions are denied');
      }
    }

    if (permission == LocationPermission.deniedForever) {
      throw const LocationServiceException(
          'Location permissions are permanently denied, we cannot request permissions.');
    }

    // Stop any existing subscription
    await stopTracking();

    // Start listening
    const locationSettings = LocationSettings(
      accuracy: LocationAccuracy.high,
      distanceFilter: 50, // Update every 50 meters
    );

    // Mark as online immediately
    await _firestore.collection('providers').doc(user.uid).set({
      'isOnline': true,
      'lastActive': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    _positionSubscription = Geolocator.getPositionStream(locationSettings: locationSettings)
        .listen((Position position) {
      _updateLocationInFirestore(user.uid, position);
    }, onError: (Object error) {
      // Handle stream errors
      // log('Location stream error: $error');
    });
  }

  /// Stops tracking the provider's location.
  Future<void> stopTracking() async {
    await _positionSubscription?.cancel();
    _positionSubscription = null;
    
    final user = _auth.currentUser;
    if (user != null) {
      await _firestore.collection('providers').doc(user.uid).set({
        'isOnline': false,
        'lastActive': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    }
  }

  Future<void> _updateLocationInFirestore(String uid, Position position) async {
    try {
      await _firestore.collection('providers').doc(uid).set({
        'location': GeoPoint(position.latitude, position.longitude),
        'lastLocationUpdate': FieldValue.serverTimestamp(),
        'isOnline': true, // Reinforce online status
        // Also store as generic map for easier querying if needed
        'currentLocation': {
          'latitude': position.latitude,
          'longitude': position.longitude,
          'heading': position.heading,
          'speed': position.speed,
        },
      }, SetOptions(merge: true));
    } catch (e) {
      // Ignore update errors for now, or log them
    }
  }
}

class LocationServiceException implements Exception {
  const LocationServiceException(this.message);
  final String message;

  @override
  String toString() => message;
}

// Providers
final locationServiceProvider = Provider<LocationService>((ref) {
  return LocationService(
    FirebaseFirestore.instance,
    FirebaseAuth.instance,
  );
});
