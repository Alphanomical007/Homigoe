import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:flutter/foundation.dart';
import '../../../authentication/domain/providers/auth_providers.dart';
import '../../data/location_repository.dart';

/// State of the location tracker
class LocationState {
  final bool isTracking;
  final Position? lastPosition;
  final String? error;

  const LocationState({
    this.isTracking = false,
    this.lastPosition,
    this.error,
  });

  LocationState copyWith({
    bool? isTracking,
    Position? lastPosition,
    String? error,
  }) {
    return LocationState(
      isTracking: isTracking ?? this.isTracking,
      lastPosition: lastPosition ?? this.lastPosition,
      error: error,
    );
  }
}

class LocationNotifier extends StateNotifier<LocationState> {
  final LocationRepository _repository;
  final String _providerId;
  StreamSubscription<Position>? _positionSubscription;

  LocationNotifier(this._repository, this._providerId)
      : super(const LocationState());

  Future<void> startTracking() async {
    if (state.isTracking) return;

    try {
      // 1. Check permissions
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
           state = state.copyWith(error: 'Location permissions are denied');
           return;
        }
      }
      
      if (permission == LocationPermission.deniedForever) {
         state = state.copyWith(error: 'Location permissions are permanently denied');
         return;
      }

      // 2. Start Stream
      state = state.copyWith(isTracking: true, error: null);
      
      _positionSubscription = _repository.getPositionStream().listen(
        (position) {
          state = state.copyWith(lastPosition: position);
          _repository.updateLiveLocation(_providerId, position).catchError((e) {
             debugPrint('Error uploading location: $e');
          });
        },
        onError: (e) {
          state = state.copyWith(error: 'Location stream error: $e');
          stopTracking(); // Safety stop
        },
      );
      
    } catch (e) {
      state = state.copyWith(error: 'Failed to start tracking: $e');
    }
  }

  void stopTracking() {
    _positionSubscription?.cancel();
    _positionSubscription = null;
    state = state.copyWith(isTracking: false);
  }

  @override
  void dispose() {
    _positionSubscription?.cancel();
    super.dispose();
  }
}

final locationProvider = StateNotifierProvider<LocationNotifier, LocationState>((ref) {
  final user = ref.watch(currentUserProvider);
  final repository = ref.watch(locationRepositoryProvider);
  
  // We expect a logged-in provider
  final providerId = user?.uid ?? '';
  
  return LocationNotifier(repository, providerId);
});
