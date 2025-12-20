import 'package:flutter/material.dart';
import 'dart:math';

class SantaSleighAnimation extends StatefulWidget {
  const SantaSleighAnimation({super.key});

  @override
  State<SantaSleighAnimation> createState() => _SantaSleighAnimationState();
}

class _SantaSleighAnimationState extends State<SantaSleighAnimation>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    // 15 seconds loop for a slow, majestic flyover
    _controller = AnimationController(
       duration: const Duration(seconds: 15),
       vsync: this,
    )..repeat();

    _animation = Tween<double>(begin: 1.2, end: -0.2).animate(
      CurvedAnimation(parent: _controller, curve: Curves.linear)
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        // Calculate horizontal position based on screen width
        final screenWidth = MediaQuery.of(context).size.width;
        // Start from right (1.2 * width) to left (-0.2 * width)
        final dx = _animation.value * screenWidth;
        
        // Add a slight bobbing motion
        final dy = 10.0 * (0.5 - (0.5 *  sin(dx / screenWidth * 10))); 

        return Transform.translate(
          offset: Offset(dx, dy),
          child: child,
        );
      },
      child: const Text(
        '🦌🦌🦌🛷🎅',
        style: TextStyle(fontSize: 24),
      ),
    );
  }
}
