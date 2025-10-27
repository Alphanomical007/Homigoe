import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';

import 'main.dart';

// Configuration
const bool kDemoMode = true;
const bool kUseEmulator = true;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase with demo project
  await Firebase.initializeApp(
    options: const FirebaseOptions(
      apiKey: 'demo-api-key',
      appId: 'demo-app-id',
      messagingSenderId: 'demo-sender-id',
      projectId: 'demo-homigo',
      storageBucket: 'demo-homigo.appspot.com',
    ),
  );

  if (kUseEmulator) {
    await _connectToFirebaseEmulator();
  }

  runApp(const MyAppWithEmulatorIndicator());
}

Future<void> _connectToFirebaseEmulator() async {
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

String _getEmulatorHost() {
  if (kIsWeb) {
    return 'localhost';
  } else if (defaultTargetPlatform == TargetPlatform.android) {
    return '10.0.2.2'; // Android emulator's localhost
  } else {
    return 'localhost'; // iOS simulator and other platforms
  }
}

class MyAppWithEmulatorIndicator extends StatelessWidget {
  const MyAppWithEmulatorIndicator({super.key});

  @override
  Widget build(BuildContext context) {
    if (kUseEmulator) {
      return Stack(
        children: [
          const MyApp(),
          const Positioned(
            top: 50,
            left: 0,
            right: 0,
            child: _EmulatorBanner(),
          ),
        ],
      );
    }
    return const MyApp();
  }
}

class _EmulatorBanner extends StatelessWidget {
  const _EmulatorBanner();

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        margin: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: Colors.orange.withValues(alpha: 0.9),
          borderRadius: BorderRadius.circular(8),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.warning, color: Colors.white, size: 16),
            SizedBox(width: 8),
            Text(
              '🔥 EMULATOR MODE',
              style: TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
