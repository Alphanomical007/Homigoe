import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';

/// Firebase Emulator configuration for development.
class FirebaseEmulatorConfig {
  static const bool useEmulator = true;
  static const String _dartDefineHost =
      String.fromEnvironment('EMULATOR_HOST', defaultValue: '');

  /// Check if emulator is enabled.
  static bool get isEmulatorEnabled => useEmulator;

  /// Connect all Firebase services to the local emulator suite.
  static Future<void> configureEmulators() async {
    if (!useEmulator) {
      debugPrint('🔥 Customer app: Emulator mode DISABLED, using production Firebase');
      return;
    }

    final String host = _getEmulatorHost();
    debugPrint('🔥 Customer app: CONNECTING to Firebase emulator');
    debugPrint('   Host: $host');
    debugPrint('   Platform: ${defaultTargetPlatform.name}');
    debugPrint('   Auth Port: 9099');
    debugPrint('   Firestore Port: 8085');
    debugPrint('   Storage Port: 9199');

    try {
      await FirebaseAuth.instance.useAuthEmulator(host, 9099);
      debugPrint('  ✅ Auth emulator connected: $host:9099');
    } catch (e) {
      debugPrint('  ❌ Auth emulator connection failed: $e');
    }

    try {
      FirebaseFirestore.instance.useFirestoreEmulator(host, 8085);
      debugPrint('  ✅ Firestore emulator connected: $host:8085');
    } catch (e) {
      debugPrint('  ❌ Firestore emulator connection failed: $e');
    }

    try {
      await FirebaseStorage.instance.useStorageEmulator(host, 9199);
      debugPrint('  ✅ Storage emulator connected: $host:9199');
    } catch (e) {
      debugPrint('  ❌ Storage emulator connection failed: $e');
    }

    debugPrint('🔥 Customer app: Emulator configuration complete');
  }

  /// Get the appropriate emulator host for the current platform
  static String _getEmulatorHost() {
    if (_dartDefineHost.isNotEmpty) {
      return _dartDefineHost;
    }

    if (kIsWeb) {
      return 'localhost';
    }

    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        // Android emulator maps localhost to 10.0.2.2
        return '10.0.2.2';
      case TargetPlatform.iOS:
      case TargetPlatform.macOS:
      case TargetPlatform.windows:
      case TargetPlatform.linux:
        return '127.0.0.1';
      default:
        return '127.0.0.1';
    }
  }
}
