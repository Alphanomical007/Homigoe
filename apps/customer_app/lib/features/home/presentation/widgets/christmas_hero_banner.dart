import 'dart:math' as math;
import 'package:flutter/material.dart';

class ChristmasHeroBanner extends StatefulWidget {
  const ChristmasHeroBanner({super.key, required this.animation});

  final Animation<double> animation;

  @override
  State<ChristmasHeroBanner> createState() => _ChristmasHeroBannerState();
}

class _ChristmasHeroBannerState extends State<ChristmasHeroBanner>
    with SingleTickerProviderStateMixin {
  late final AnimationController _confettiController;
  late final List<_ConfettiParticle> _confetti;

  @override
  void initState() {
    super.initState();
    _confettiController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _confetti = _buildConfettiPalette();
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

  void _playConfetti() {
    _confettiController.forward(from: 0);
  }

  List<_ConfettiParticle> _buildConfettiPalette() {
    final rand = math.Random();
    return List<_ConfettiParticle>.generate(14, (_) {
      final angle = rand.nextDouble() * 2 * math.pi;
      final speed = 80 + rand.nextDouble() * 120;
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      child: AnimatedBuilder(
        animation: Listenable.merge([widget.animation, _confettiController]),
        builder: (context, _) {
          final double t = widget.animation.value;
          return ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _playConfetti,
              child: Stack(
                children: [
                  Container(
                    height: 260,
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Color(0xFF9B1B30),
                          Color(0xFFB71C1C),
                          Color(0xFFC62828),
                        ],
                      ),
                    ),
                  ),
                  Positioned.fill(
                    child: CustomPaint(
                      painter: _LightStringPainter(t),
                    ),
                  ),
                  _ParallaxOrnament(
                    t: t,
                    alignment: const Alignment(-0.9, -0.85),
                    depth: 10,
                    size: 30,
                    color: colorScheme.secondary,
                    icon: Icons.ac_unit_rounded,
                  ),
                  _ParallaxOrnament(
                    t: t + 0.12,
                    alignment: const Alignment(0.92, -0.6),
                    depth: 14,
                    size: 36,
                    color: colorScheme.tertiary,
                    icon: Icons.snowing,
                  ),
                  _ParallaxOrnament(
                    t: t + 0.25,
                    alignment: const Alignment(-0.7, 0.82),
                    depth: 9,
                    size: 28,
                    color: colorScheme.primary,
                    icon: Icons.star_rounded,
                  ),
                  _ParallaxOrnament(
                    t: t + 0.35,
                    alignment: const Alignment(0.75, 0.88),
                    depth: 16,
                    size: 42,
                    color: colorScheme.error,
                    icon: Icons.blur_circular_rounded,
                  ),
                  Positioned(
                    top: 12,
                    left: 12,
                    child: _badge('Merry Christmas', colorScheme.onPrimary),
                  ),
                  Positioned(
                    top: 12,
                    right: 12,
                    child: _glowIcon(Icons.ac_unit_rounded, t),
                  ),
                  Positioned.fill(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 56, 20, 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: SingleChildScrollView(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Get ready to celebrate',
                                    style: theme.textTheme.labelLarge?.copyWith(
                                      color: Colors.white70,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'Christmas',
                                    style: theme.textTheme.displaySmall?.copyWith(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'Secret Santa deals, festive bundles, and lightning deliveries.',
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      color: Colors.white70,
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  SingleChildScrollView(
                                    scrollDirection: Axis.horizontal,
                                    child: Row(
                                      children: const [
                                        _PerkChip(icon: Icons.cookie_outlined, label: 'Free cookie box'),
                                        SizedBox(width: 12),
                                        _PerkChip(icon: Icons.card_giftcard, label: 'Secret Santa picks'),
                                        SizedBox(width: 12),
                                        _PerkChip(icon: Icons.flash_on, label: '8 min delivery'),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              ElevatedButton(
                                onPressed: _playConfetti,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.white,
                                  foregroundColor: Colors.redAccent,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 18,
                                    vertical: 12,
                                  ),
                                ),
                                child: const Text('Play Secret Santa'),
                              ),
                              const SizedBox(width: 12),
                              const _FrostedPill(text: 'Festive mode ON'),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: -6,
                    right: -4,
                    child: Transform.rotate(
                      angle: math.sin(t * math.pi) * 0.04,
                      child: Opacity(
                        opacity: 0.9,
                        child: Image.network(
                          'https://cdn-icons-png.flaticon.com/512/3169/3169720.png',
                          height: 110,
                          errorBuilder: (_, __, ___) => const Icon(
                            Icons.celebration,
                            color: Colors.white,
                            size: 72,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Positioned.fill(
                    child: IgnorePointer(
                      child: _ConfettiBurst(
                        controller: _confettiController,
                        particles: _confetti,
                        colorScheme: colorScheme,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _ParallaxOrnament extends StatelessWidget {
  const _ParallaxOrnament({
    required this.t,
    required this.alignment,
    required this.depth,
    required this.size,
    required this.color,
    required this.icon,
  });

  final double t;
  final Alignment alignment;
  final double depth;
  final double size;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final oscillate = math.sin(t * 2 * math.pi) * depth;
    return Positioned.fill(
      child: Align(
        alignment: alignment,
        child: Transform.translate(
          offset: Offset(oscillate, oscillate * 0.45),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.14),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: color.withValues(alpha: 0.18),
                  blurRadius: 16,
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
      ),
    );
  }
}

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
    final origin = Offset(size.width / 2, size.height / 2.4);
    const gravity = 110.0;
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

class _PerkChip extends StatelessWidget {
  const _PerkChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white24),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white, size: 18),
          const SizedBox(width: 8),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _FrostedPill extends StatelessWidget {
  const _FrostedPill({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white24),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.snowing, color: Colors.white, size: 18),
          const SizedBox(width: 8),
          Text(
            text,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}

Widget _badge(String label, Color textColor) {
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: 0.18),
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: Colors.white24),
    ),
    child: Text(
      label,
      style: TextStyle(
        color: textColor,
        fontWeight: FontWeight.bold,
        letterSpacing: 0.6,
      ),
    ),
  );
}

Widget _glowIcon(IconData icon, double t) {
  final glow = 12 + 8 * math.sin(t * 2 * math.pi);
  return Container(
    padding: const EdgeInsets.all(10),
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: 0.2),
      shape: BoxShape.circle,
      boxShadow: [
        BoxShadow(
          color: Colors.white.withValues(alpha: 0.6),
          blurRadius: glow,
          spreadRadius: glow / 3,
        ),
      ],
    ),
    child: Icon(icon, color: Colors.white, size: 24),
  );
}

class _LightStringPainter extends CustomPainter {
  _LightStringPainter(this.t);

  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;

    for (double x = 12; x < size.width; x += 36) {
      final y = 40 + 6 * math.sin((x / size.width * math.pi * 2) + t * math.pi * 2);
      paint.color = Colors.white.withValues(
        alpha: 0.9 * (0.7 + 0.3 * math.sin(t * math.pi * 4 + x)),
      );
      canvas.drawCircle(Offset(x, y), 4.5, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _LightStringPainter oldDelegate) => oldDelegate.t != t;
}
