import 'package:flutter/material.dart';

class PulseMarker extends StatefulWidget {
  final Color color;
  final Widget child;

  const PulseMarker({
    super.key,
    this.color = Colors.blue,
    required this.child,
  });

  @override
  State<PulseMarker> createState() => _PulseMarkerState();
}

class _PulseMarkerState extends State<PulseMarker> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        // Ripple 1
        FadeTransition(
          opacity: Tween<double>(begin: 0.5, end: 0.0).animate(_controller),
          child: ScaleTransition(
            scale: Tween<double>(begin: 1.0, end: 3.0).animate(_controller),
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: widget.color.withValues(alpha: 0.3),
              ),
            ),
          ),
        ),
        // Ripple 2 (Delayed)
        FadeTransition(
          opacity: Tween<double>(begin: 0.5, end: 0.0).animate(
            CurvedAnimation(parent: _controller, curve: const Interval(0.5, 1.0)),
          ),
          child: ScaleTransition(
            scale: Tween<double>(begin: 1.0, end: 3.0).animate(
              CurvedAnimation(parent: _controller, curve: const Interval(0.5, 1.0)),
            ),
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: widget.color.withValues(alpha: 0.3),
              ),
            ),
          ),
        ),
        // Static Child
        widget.child,
      ],
    );
  }
}
