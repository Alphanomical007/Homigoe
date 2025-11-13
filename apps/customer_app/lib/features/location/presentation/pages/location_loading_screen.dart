import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lottie/lottie.dart';
import '../../../../shared/providers/location_provider.dart';
import '../../services/location_service.dart';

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
  bool _showSuccessIndicator = false;

  @override
  void initState() {
    super.initState();
    // Use addPostFrameCallback to avoid modifying providers during build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fetchLocation();
    });
  }

  /// Main method to fetch location and convert to address
  Future<void> _fetchLocation({bool forceRefresh = true}) async {
    if (mounted) {
      setState(() {
        _hasError = false;
        _showSuccessIndicator = false;
        _statusMessage = 'Checking location services...';
      });
    }

    final LocationService service = ref.read(locationServiceProvider);

    final LocationFetchResult result = await service.fetchCurrentAddress(
      forceRefresh: forceRefresh,
      onStatus: (String message) {
        if (!mounted) return;
        setState(() {
          _statusMessage = message;
          _hasError = false;
          _showSuccessIndicator = false;
        });
      },
    );

    if (!mounted) {
      return;
    }

    if (result.success) {
      setState(() {
        _hasError = false;
        _showSuccessIndicator = true;
        _statusMessage = result.fromCache
            ? 'Using saved location'
            : 'Location found!';
      });

      final Duration delay = result.fromCache
          ? const Duration(milliseconds: 160)
          : const Duration(milliseconds: 240);
      await Future.delayed(delay);

      if (mounted) {
        Navigator.of(context).pushReplacementNamed('/home');
      }
    } else {
      setState(() {
        _hasError = true;
        _statusMessage = result.error ?? 'Failed to fetch location.';
        _showSuccessIndicator = false;
      });
      if (result.error != null) {
        debugPrint('❌ Location error: ${result.error}');
      }
    }
  }

  /// Retry button handler
  Future<void> _handleRetry() async {
    setState(() {
      _hasError = false;
      _statusMessage = 'Fetching your location...';
    });
    await _fetchLocation(forceRefresh: true);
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
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 200),
                    switchInCurve: Curves.easeOut,
                    switchOutCurve: Curves.easeIn,
                    child: _showSuccessIndicator
                        ? Icon(
                            Icons.check_circle_rounded,
                            key: const ValueKey('success-icon'),
                            size: 44,
                            color: theme.colorScheme.primary,
                          )
                        : SizedBox(
                            key: const ValueKey('progress-indicator'),
                            width: 40,
                            height: 40,
                            child: CircularProgressIndicator(
                              strokeWidth: 3,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                theme.colorScheme.primary,
                              ),
                            ),
                          ),
                  ),
                  if (_showSuccessIndicator)
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: Text(
                        'Personalizing nearby services...'.toUpperCase(),
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.primary,
                          letterSpacing: 0.8,
                          fontWeight: FontWeight.w600,
                        ),
                        textAlign: TextAlign.center,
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
