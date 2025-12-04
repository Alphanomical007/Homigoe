import 'package:flutter/material.dart';

/// Theme extension that centralises premium-feeling shadow presets so
/// surfaces remain consistent across the experience.
class HomigoeShadows extends ThemeExtension<HomigoeShadows> {
  const HomigoeShadows({
    required this.soft,
    required this.strong,
  });

  final List<BoxShadow> soft;
  final List<BoxShadow> strong;

  static const HomigoeShadows light = HomigoeShadows(
  soft: [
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
  strong: [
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
  HomigoeShadows copyWith({
    List<BoxShadow>? soft,
    List<BoxShadow>? strong,
  }) {
    return HomigoeShadows(
      soft: soft ?? this.soft,
      strong: strong ?? this.strong,
    );
  }

  @override
  HomigoeShadows lerp(ThemeExtension<HomigoeShadows>? other, double t) {
    if (other is! HomigoeShadows) return this;
    return HomigoeShadows(
      soft: BoxShadow.lerpList(soft, other.soft, t) ?? soft,
      strong: BoxShadow.lerpList(strong, other.strong, t) ?? strong,
    );
  }
}
