import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';

/// Firebase Emulator configuration for development
class FirebaseEmulatorConfig {
  static const bool useEmulator = true;
  
  /// Check if emulator is enabled
  static bool get isEmulatorEnabled => useEmulator;
  
  /// Initialize Firebase with emulator settings
  static Future<void> initialize() async {
    if (!useEmulator) return;
    
    await Firebase.initializeApp(
      options: const FirebaseOptions(
        apiKey: 'demo-api-key',
        appId: 'demo-app-id',
        messagingSenderId: 'demo-sender-id',
        projectId: 'demo-homigo',
        storageBucket: 'demo-homigo.appspot.com',
      ),
    );

    await _connectToEmulators();
  }

  /// Configure emulators (alias for _connectToEmulators)
  static Future<void> configureEmulators() async {
    await _connectToEmulators();
  }

  /// Connect all Firebase services to emulator
  static Future<void> _connectToEmulators() async {
    final String host = _getEmulatorHost();

    debugPrint('🔥 Connecting to Firebase Emulator at $host');

    try {
      // Connect Auth Emulator
      await FirebaseAuth.instance.useAuthEmulator(host, 9099);
      debugPrint('✅ Connected to Auth Emulator');

      // Connect Firestore Emulator
      FirebaseFirestore.instance.useFirestoreEmulator(host, 8080);
      debugPrint('✅ Connected to Firestore Emulator');

      // Connect Storage Emulator
      await FirebaseStorage.instance.useStorageEmulator(host, 9199);
      debugPrint('✅ Connected to Storage Emulator');

      debugPrint('🎉 All Firebase services connected to emulator!');
    } catch (e) {
      debugPrint('❌ Error connecting to emulator: $e');
    }
  }

  /// Get the appropriate emulator host for the current platform
  static String _getEmulatorHost() {
    if (kIsWeb) {
      return 'localhost';
    } else if (defaultTargetPlatform == TargetPlatform.android) {
      return '10.0.2.2'; // Android emulator's localhost
    } else {
      return 'localhost'; // iOS simulator and other platforms
    }
  }
}
