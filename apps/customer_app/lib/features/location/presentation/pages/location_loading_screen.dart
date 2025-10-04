import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lottie/lottie.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import '../../../../shared/providers/location_provider.dart';

/// A stateful widget that displays a loading screen while fetching user's location.
/// 
/// This screen shows a Lottie animation of a location pin and fetches the user's
/// current address using the geolocator and geocoding packages. The address is
/// stored in a global Riverpod StateProvider for use throughout the app.
/// 
/// Features:
/// - Animated location pin (Lottie)
/// - Real-time location fetching with permission handling
/// - Graceful error handling with user-friendly messages
/// - Address geocoding (coordinates to human-readable address)
/// - Global state management via Riverpod
class LocationLoadingScreen extends ConsumerStatefulWidget {
  const LocationLoadingScreen({super.key});

  @override
  ConsumerState<LocationLoadingScreen> createState() => _LocationLoadingScreenState();
}

class _LocationLoadingScreenState extends ConsumerState<LocationLoadingScreen> {
  String _statusMessage = 'Fetching your location...';
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    // Use addPostFrameCallback to avoid modifying providers during build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fetchLocation();
    });
  }

  /// Main method to fetch location and convert to address
  Future<void> _fetchLocation() async {
    try {
      // Update loading state
      if (mounted) {
        ref.read(locationLoadingProvider.notifier).state = true;
        ref.read(locationErrorProvider.notifier).state = null;
      }

      // Step 1: Check if location services are enabled
      setState(() {
        _statusMessage = 'Checking location services...';
      });

      final bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        _handleError('Location services are disabled. Please enable them in settings.');
        return;
      }

      // Step 2: Check and request location permissions
      setState(() {
        _statusMessage = 'Requesting location permission...';
      });

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          _handleError('Location permission denied. Please grant permission to continue.');
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        _handleError(
          'Location permissions are permanently denied. Please enable them in app settings.',
        );
        return;
      }

      // Step 3: Get current position
      setState(() {
        _statusMessage = 'Getting your coordinates...';
      });

      final Position position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          distanceFilter: 10,
        ),
      );

      // Step 4: Convert coordinates to address using geocoding
      setState(() {
        _statusMessage = 'Converting to address...';
      });

      final List<Placemark> placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );

      if (placemarks.isEmpty) {
        _handleError('Could not determine your address. Please try again.');
        return;
      }

      // Step 5: Format the address
      final Placemark place = placemarks.first;
      final String address = _formatAddress(place);

      // Step 6: Store address in global state provider
      if (mounted) {
        ref.read(currentAddressProvider.notifier).state = address;
      }

      // Success!
      setState(() {
        _statusMessage = 'Location found!';
        _hasError = false;
      });

      debugPrint('✅ Location fetched successfully: $address');
      debugPrint('📍 Coordinates: ${position.latitude}, ${position.longitude}');

      // Navigate to home page after a brief delay
      await Future.delayed(const Duration(milliseconds: 800));
      if (mounted) {
        Navigator.of(context).pushReplacementNamed('/home');
      }
      
    } on PermissionDeniedException catch (e) {
      _handleError('Permission denied: ${e.toString()}');
    } on LocationServiceDisabledException catch (e) {
      _handleError('Location service disabled: ${e.toString()}');
    } catch (e) {
      _handleError('Failed to fetch location: ${e.toString()}');
    } finally {
      // Update loading state
      if (mounted) {
        ref.read(locationLoadingProvider.notifier).state = false;
      }
    }
  }

  /// Formats a Placemark into a readable address string
  String _formatAddress(Placemark place) {
    final List<String> addressParts = [];

    // Add street number and name
    if (place.street != null && place.street!.isNotEmpty) {
      addressParts.add(place.street!);
    }

    // Add sublocality (neighborhood)
    if (place.subLocality != null && place.subLocality!.isNotEmpty) {
      addressParts.add(place.subLocality!);
    }

    // Add locality (city)
    if (place.locality != null && place.locality!.isNotEmpty) {
      addressParts.add(place.locality!);
    }

    // Add administrative area (state/province)
    if (place.administrativeArea != null && place.administrativeArea!.isNotEmpty) {
      addressParts.add(place.administrativeArea!);
    }

    // Add postal code
    if (place.postalCode != null && place.postalCode!.isNotEmpty) {
      addressParts.add(place.postalCode!);
    }

    // Add country
    if (place.country != null && place.country!.isNotEmpty) {
      addressParts.add(place.country!);
    }

    // Join with commas, or return a fallback
    return addressParts.isNotEmpty 
        ? addressParts.join(', ') 
        : 'Unknown location';
  }

  /// Handles errors gracefully by updating state and UI
  void _handleError(String message) {
    setState(() {
      _statusMessage = message;
      _hasError = true;
    });
    if (mounted) {
      ref.read(locationErrorProvider.notifier).state = message;
    }
    debugPrint('❌ Location error: $message');
  }

  /// Retry button handler
  Future<void> _handleRetry() async {
    setState(() {
      _hasError = false;
      _statusMessage = 'Fetching your location...';
    });
    await _fetchLocation();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32.0, vertical: 24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Lottie Animation
                  SizedBox(
                    width: 280,
                    height: 280,
                  child: Lottie.asset(
                    'assets/animations/location_pin.json',
                    fit: BoxFit.contain,
                    repeat: true,
                    animate: !_hasError, // Stop animation on error
                  ),
                ),
                
                const SizedBox(height: 32),
                
                // Status Message
                Text(
                  _statusMessage,
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: _hasError 
                        ? theme.colorScheme.error 
                        : theme.colorScheme.onSurface,
                    fontWeight: FontWeight.w600,
                  ),
                  textAlign: TextAlign.center,
                ),
                
                const SizedBox(height: 16),
                
                // Loading indicator or error icon
                if (!_hasError) ...[
                  const SizedBox(height: 24),
                  SizedBox(
                    width: 40,
                    height: 40,
                    child: CircularProgressIndicator(
                      strokeWidth: 3,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        theme.colorScheme.primary,
                      ),
                    ),
                  ),
                ] else ...[
                  const SizedBox(height: 8),
                  Icon(
                    Icons.error_outline_rounded,
                    size: 48,
                    color: theme.colorScheme.error,
                  ),
                  const SizedBox(height: 24),
                  
                  // Retry Button
                  ElevatedButton.icon(
                    onPressed: _handleRetry,
                    icon: const Icon(Icons.refresh_rounded),
                    label: const Text('Retry'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 32,
                        vertical: 16,
                      ),
                    ),
                  ),
                  
                  const SizedBox(height: 16),
                  
                  // Skip Button (Optional)
                  TextButton(
                    onPressed: () {
                      // Set a default location message
                      ref.read(currentAddressProvider.notifier).state = 
                          'Location not available';
                      
                      // Navigate to home without location
                      Navigator.of(context).pushReplacementNamed('/home');
                      
                      debugPrint('⚠️ User skipped location');
                    },
                    child: Text(
                      'Continue without location',
                      style: TextStyle(
                        color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                      ),
                    ),
                  ),
                ],
                
                const SizedBox(height: 32),
                
                // Privacy note
                if (!_hasError)
                  Text(
                    'We use your location to show nearby services',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
