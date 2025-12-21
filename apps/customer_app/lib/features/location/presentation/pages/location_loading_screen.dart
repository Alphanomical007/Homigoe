import 'dart:math' as math;

import 'package:app_settings/app_settings.dart';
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
  late AnimationController _burstController;
  String _statusMessage = 'Fetching your location...';
  bool _hasError = false;
  bool _showSuccessIndicator = false;
  late final List<_ConfettiParticle> _confetti;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();

    _burstController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );

    _confetti = _buildConfettiPalette();

    // Use addPostFrameCallback to avoid modifying providers during build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fetchLocation();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _burstController.dispose();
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
      backgroundColor: colorScheme.surface,
      body: SafeArea(
        child: Stack(
          children: [
            // Soft gradient and blurred orbs to make the wait screen feel alive
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      colorScheme.primary.withValues(alpha: 0.08),
                      colorScheme.surface,
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              top: -40,
              right: -40,
              child: _AmbientGlow(color: colorScheme.primary.withValues(alpha: 0.14)),
            ),
            Positioned(
              bottom: -60,
              left: -30,
              child: _AmbientGlow(color: colorScheme.secondary.withValues(alpha: 0.1)),
            ),
            // Parallax ornaments for seasonal feel
            _ParallaxOrnament(
              controller: _controller,
              alignment: const Alignment(-0.9, -0.8),
              depth: 12,
              phase: 0.1,
              size: 34,
              color: colorScheme.secondary,
              icon: Icons.ac_unit_rounded,
            ),
            _ParallaxOrnament(
              controller: _controller,
              alignment: const Alignment(0.92, -0.6),
              depth: 16,
              phase: 0.55,
              size: 38,
              color: colorScheme.tertiary,
              icon: Icons.snowing,
            ),
            _ParallaxOrnament(
              controller: _controller,
              alignment: const Alignment(-0.6, 0.78),
              depth: 10,
              phase: 0.85,
              size: 30,
              color: colorScheme.primary,
              icon: Icons.star_rounded,
            ),
            _ParallaxOrnament(
              controller: _controller,
              alignment: const Alignment(0.75, 0.82),
              depth: 18,
              phase: 0.35,
              size: 44,
              color: colorScheme.error,
              icon: Icons.blur_circular_rounded,
            ),
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _playConfetti,
              child: Center(
                child: SingleChildScrollView(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 28.0, vertical: 24.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (!_hasError)
                          _PulseRadar(colorScheme: colorScheme, controller: _controller)
                        else
                          Icon(
                            Icons.error_outline_rounded,
                            size: 90,
                            color: theme.colorScheme.error,
                          ),

                        const SizedBox(height: 36),

                        // Dynamic status message
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 220),
                          child: Text(
                            _statusMessage,
                            key: ValueKey(_statusMessage),
                            style: theme.textTheme.titleLarge?.copyWith(
                              color: _hasError
                                  ? theme.colorScheme.error
                                  : theme.colorScheme.onSurface,
                              fontWeight: FontWeight.w700,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),

                        const SizedBox(height: 12),

                        if (!_hasError) ...[
                          _StatusPill(isSuccess: _showSuccessIndicator, colorScheme: colorScheme),
                          const SizedBox(height: 16),
                          _ProgressDots(controller: _controller, colorScheme: colorScheme),
                        ] else ...[
                          const SizedBox(height: 18),
                          ElevatedButton.icon(
                            onPressed: _handleRetry,
                            icon: const Icon(Icons.refresh_rounded),
                            label: const Text('Retry'),
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                            ),
                          ),
                          const SizedBox(height: 12),
                          OutlinedButton.icon(
                            onPressed: () {
                              AppSettings.openAppSettings(type: AppSettingsType.location);
                            },
                            icon: const Icon(Icons.settings_applications_outlined),
                            label: const Text('Open location settings'),
                          ),
                          const SizedBox(height: 12),
                          TextButton(
                            onPressed: () {
                              ref.read(currentAddressProvider.notifier).state = 'Location not available';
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

                        const SizedBox(height: 28),

                        if (!_hasError)
                          Text(
                            'We only use your location to personalize nearby services.',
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
            IgnorePointer(
              ignoring: true,
              child: _ConfettiBurst(
                controller: _burstController,
                particles: _confetti,
                colorScheme: colorScheme,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _playConfetti() {
    _burstController.forward(from: 0);
  }

  List<_ConfettiParticle> _buildConfettiPalette() {
    final rand = math.Random();
    return List<_ConfettiParticle>.generate(16, (int index) {
      final angle = rand.nextDouble() * 2 * math.pi;
      final speed = 90 + rand.nextDouble() * 120;
      final size = 6 + rand.nextDouble() * 6;
      final phase = rand.nextDouble();
      return _ConfettiParticle(
        angle: angle,
        speed: speed,
        size: size,
        phase: phase,
      );
    });
  }
}

/// Decorative glow used in the background.
class _AmbientGlow extends StatelessWidget {
  const _AmbientGlow({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 200,
      height: 200,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
        boxShadow: [
          BoxShadow(
            color: color,
            blurRadius: 80,
            spreadRadius: 60,
          ),
        ],
      ),
    );
  }
}

/// Central pulse/radar animation with layered rings.
class _PulseRadar extends StatelessWidget {
  const _PulseRadar({required this.colorScheme, required this.controller});

  final ColorScheme colorScheme;
  final AnimationController controller;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 220,
      height: 220,
      child: Stack(
        alignment: Alignment.center,
        children: [
          _buildRing(colorScheme.primary.withValues(alpha: 0.12)),
          _buildRing(colorScheme.secondary.withValues(alpha: 0.12), inset: 18),
          _buildPulse(controller, colorScheme),
          Container(
            width: 70,
            height: 70,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  colorScheme.primary,
                  colorScheme.primary.withValues(alpha: 0.75),
                ],
              ),
              boxShadow: [
                BoxShadow(
                  color: colorScheme.primary.withValues(alpha: 0.3),
                  blurRadius: 24,
                  spreadRadius: 8,
                ),
              ],
            ),
            child: const Icon(
              Icons.navigation_rounded,
              color: Colors.white,
              size: 34,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRing(Color color, {double inset = 0}) {
    return Positioned.fill(
      child: Padding(
        padding: EdgeInsets.all(inset),
        child: DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: color, width: 1.5),
          ),
        ),
      ),
    );
  }

  Widget _buildPulse(AnimationController controller, ColorScheme colorScheme) {
    return SizedBox(
      width: 200,
      height: 200,
      child: Stack(
        alignment: Alignment.center,
        children: [
          _buildCircle(controller, 0, colorScheme),
          _buildCircle(controller, 0.3, colorScheme),
          _buildCircle(controller, 0.6, colorScheme),
        ],
      ),
    );
  }

  Widget _buildCircle(AnimationController controller, double delay, ColorScheme colorScheme) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, child) {
        final value = (controller.value + delay) % 1.0;
        final size = 70 + (value * 130);
        final opacity = 1 - value;
        return Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: colorScheme.primary.withValues(alpha: opacity * 0.15),
            border: Border.all(
              color: colorScheme.primary.withValues(alpha: opacity * 0.45),
              width: 2,
            ),
          ),
        );
      },
    );
  }
}

/// Indicates current progress/state without requiring a spinner.
class _ProgressDots extends StatelessWidget {
  const _ProgressDots({required this.controller, required this.colorScheme});

  final AnimationController controller;
  final ColorScheme colorScheme;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 10,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(4, (index) {
          return AnimatedBuilder(
            animation: controller,
            builder: (context, child) {
              final value = (controller.value + index * 0.22) % 1;
              final active = value > 0.5;
              final size = active ? 10.0 : 8.0;
              final opacity = active ? 1.0 : 0.55;
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 5),
                child: Container(
                  width: size,
                  height: size,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: colorScheme.primary.withValues(alpha: opacity * 0.9),
                  ),
                ),
              );
            },
          );
        }),
      ),
    );
  }
}

/// Displays a pill for success / in-progress state.
class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.isSuccess, required this.colorScheme});

  final bool isSuccess;
  final ColorScheme colorScheme;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 260),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: isSuccess
            ? colorScheme.primary.withValues(alpha: 0.14)
            : colorScheme.primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: colorScheme.primary.withValues(alpha: 0.25),
          width: 1.1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            child: Icon(
              isSuccess ? Icons.check_circle_rounded : Icons.wifi_tethering,
              key: ValueKey(isSuccess),
              size: 18,
              color: colorScheme.primary,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            isSuccess ? 'Nearby services locked in' : 'Scanning your area',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: colorScheme.primary,
                  fontWeight: FontWeight.w600,
                ),
          ),
        ],
      ),
    );
  }
}

/// Seasonal ornament that drifts using a simple parallax offset.
class _ParallaxOrnament extends StatelessWidget {
  const _ParallaxOrnament({
    required this.controller,
    required this.alignment,
    required this.depth,
    required this.phase,
    required this.size,
    required this.color,
    required this.icon,
  });

  final AnimationController controller;
  final Alignment alignment;
  final double depth;
  final double phase;
  final double size;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: AnimatedBuilder(
        animation: controller,
        builder: (context, child) {
          final oscillate = math.sin((controller.value + phase) * 2 * math.pi) * depth;
          return Align(
            alignment: alignment,
            child: Transform.translate(
              offset: Offset(oscillate, oscillate * 0.5),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.14),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: color.withValues(alpha: 0.18),
                      blurRadius: 18,
                      spreadRadius: 6,
                    ),
                  ],
                ),
                child: Padding(
                  padding: const EdgeInsets.all(10.0),
                  child: Icon(icon, color: color, size: size),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Paints a quick celebratory burst on tap to keep the festive vibe.
class _ConfettiBurst extends StatelessWidget {
  const _ConfettiBurst({
    required this.controller,
    required this.particles,
    required this.colorScheme,
  });

  final AnimationController controller;
  final List<_ConfettiParticle> particles;
  final ColorScheme colorScheme;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, child) {
        return CustomPaint(
          painter: _ConfettiPainter(
            progress: Curves.easeOutQuad.transform(controller.value),
            particles: particles,
            colors: [
              colorScheme.primary,
              colorScheme.secondary,
              colorScheme.tertiary,
              colorScheme.error,
            ],
          ),
          child: const SizedBox.expand(),
        );
      },
    );
  }
}

class _ConfettiParticle {
  const _ConfettiParticle({
    required this.angle,
    required this.speed,
    required this.size,
    required this.phase,
  });

  final double angle;
  final double speed;
  final double size;
  final double phase;
}

class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter({
    required this.progress,
    required this.particles,
    required this.colors,
  });

  final double progress;
  final List<_ConfettiParticle> particles;
  final List<Color> colors;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress == 0) return;
    final origin = Offset(size.width / 2, size.height / 2.2);
    final gravity = 110.0;
    final paint = Paint()..style = PaintingStyle.fill;

    for (int i = 0; i < particles.length; i++) {
      final particle = particles[i];
      final localProgress = (progress + particle.phase) % 1.0;
      final distance = particle.speed * localProgress;
      final dx = math.cos(particle.angle) * distance;
      final dy = math.sin(particle.angle) * distance + gravity * localProgress * localProgress;
      final alpha = (1 - localProgress).clamp(0.0, 1.0);

      paint.color = colors[i % colors.length].withValues(alpha: 0.9 * alpha + 0.1);

      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: origin + Offset(dx, dy),
            width: particle.size,
            height: particle.size * 0.55,
          ),
          const Radius.circular(4),
        ),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.particles != particles;
  }
}
