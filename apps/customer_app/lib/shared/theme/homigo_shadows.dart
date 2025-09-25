import 'package:flutter/material.dart';

/// Theme extension that centralises premium-feeling shadow presets so
/// surfaces remain consistent across the experience.
class HomigoShadows extends ThemeExtension<HomigoShadows> {
  const HomigoShadows({
    required this.soft,
    required this.strong,
  });

  final List<BoxShadow> soft;
  final List<BoxShadow> strong;

  static final HomigoShadows light = HomigoShadows(
    soft: const [
      BoxShadow(
        color: Color(0x14000000),
        blurRadius: 24,
        spreadRadius: 0,
        offset: Offset(0, 12),
      ),
      BoxShadow(
        color: Color(0x0A008080),
        blurRadius: 30,
        spreadRadius: -12,
        offset: Offset(0, 18),
      ),
    ],
    strong: const [
      BoxShadow(
        color: Color(0x1F000000),
        blurRadius: 36,
        spreadRadius: 4,
        offset: Offset(0, 24),
      ),
      BoxShadow(
        color: Color(0x14008080),
        blurRadius: 42,
        spreadRadius: -6,
        offset: Offset(0, 28),
      ),
    ],
  );

  @override
  HomigoShadows copyWith({
    List<BoxShadow>? soft,
    List<BoxShadow>? strong,
  }) {
    return HomigoShadows(
      soft: soft ?? this.soft,
      strong: strong ?? this.strong,
    );
  }

  @override
  HomigoShadows lerp(ThemeExtension<HomigoShadows>? other, double t) {
    if (other is! HomigoShadows) return this;
    return HomigoShadows(
      soft: BoxShadow.lerpList(soft, other.soft, t) ?? soft,
      strong: BoxShadow.lerpList(strong, other.strong, t) ?? strong,
    );
  }
}
