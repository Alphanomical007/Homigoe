import 'dart:ui';

import 'package:flutter/material.dart';

/// Custom scroll behavior that feels closer to native mobile experiences.
///
/// Removes the glowing overscroll indicator on Android / desktop and
/// ensures all common input devices (mouse, touch, trackpad, stylus)
/// can drive scrollables without additional boilerplate.
class HomigoeScrollBehavior extends MaterialScrollBehavior {
  const HomigoeScrollBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => const {
        PointerDeviceKind.touch,
        PointerDeviceKind.mouse,
        PointerDeviceKind.trackpad,
        PointerDeviceKind.stylus,
        PointerDeviceKind.unknown,
      };

  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) {
    // Remove default overscroll glow for a cleaner, more native feel.
    return child;
  }
}
