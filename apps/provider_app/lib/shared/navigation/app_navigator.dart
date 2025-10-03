import 'package:flutter/widgets.dart';

/// Global navigator access for cross-layer navigation (e.g., notifications).
class AppNavigator {
  AppNavigator._();

  /// Navigator key wired into the root [MaterialApp].
  static final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  /// Read-only accessors for convenience.
  static NavigatorState? get state => navigatorKey.currentState;
  static BuildContext? get context => navigatorKey.currentContext;
}
