import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../shared/providers/location_provider.dart';
import '../../services/location_service.dart';


/// A stateful widget that displays a loading screen while fetching user's location.
/// 
/// Uses a custom "Pulse/Radar" animation for a premium feel.
class LocationLoadingScreen extends ConsumerStatefulWidget {
  const LocationLoadingScreen({super.key});

  @override
  ConsumerState<LocationLoadingScreen> createState() => _LocationLoadingScreenState();
}

class _LocationLoadingScreenState extends ConsumerState<LocationLoadingScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  String _statusMessage = 'Fetching your location...';
  bool _hasError = false;
  bool _showSuccessIndicator = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();

    // Use addPostFrameCallback to avoid modifying providers during build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fetchLocation();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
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
    final colorScheme = theme.colorScheme;
    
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
                  // Pulse/Radar Animation
                  if (!_hasError)
                    SizedBox(
                      width: 200,
                      height: 200,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          _buildPulseCircle(0),
                          _buildPulseCircle(0.3),
                          _buildPulseCircle(0.6),
                          Container(
                            width: 60,
                            height: 60,
                            decoration: BoxDecoration(
                              color: colorScheme.primary,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: colorScheme.primary.withValues(alpha: 0.3),
                                  blurRadius: 20,
                                  spreadRadius: 5,
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.location_on_rounded,
                              color: Colors.white,
                              size: 32,
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    Icon(
                      Icons.error_outline_rounded,
                      size: 80,
                      color: theme.colorScheme.error,
                    ),
                
                  const SizedBox(height: 48),
                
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

  Widget _buildPulseCircle(double delay) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final value = (_controller.value + delay) % 1.0;
        final size = 60 + (value * 140);
        final opacity = 1.0 - value;
        
        return Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: Theme.of(context).colorScheme.primary.withValues(alpha: opacity * 0.5),
              width: 2,
            ),
            color: Theme.of(context).colorScheme.primary.withValues(alpha: opacity * 0.1),
          ),
        );
      },
    );
  }
}
