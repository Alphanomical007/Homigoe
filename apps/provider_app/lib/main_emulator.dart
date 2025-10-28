import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/theme/app_theme.dart';
import 'features/analytics/presentation/pages/analytics_page.dart';
import 'features/schedule/presentation/pages/schedule_page.dart';
import 'features/services/presentation/pages/services_management_page.dart';
import 'features/settings/presentation/pages/settings_page.dart';
import 'features/shell/presentation/pages/provider_app_shell.dart';
import 'shared/navigation/app_navigator.dart';
import 'shared/notifications/push_notification_service.dart';
import 'shared/theme/homigo_scroll_behavior.dart';

// Demo mode configuration - keeps UI accessible without authentication flow
const bool kDemoMode = true;  // Skip login screen, go straight to app

// Emulator configuration - ALWAYS use Firebase emulators for full functionality
const bool kUseEmulator = true;  // 🔥 Firebase Emulator = Full features unlocked!

/// Main entry point for Provider App with Firebase Emulator support
Future<void> main() async {
  // Step 1: Ensure Flutter binding is initialized
  WidgetsFlutterBinding.ensureInitialized();
  
  // Step 2: Set system UI overlay style
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
    statusBarBrightness: Brightness.light,
  ));

  // Step 3: Initialize Firebase with Emulator - Full functionality enabled!
  try {
    debugPrint('🔥 Initializing Firebase with Emulator support...');
    
    // Use demo project ID for emulator
    const options = FirebaseOptions(
      apiKey: "demo-api-key",  // Emulator doesn't validate this
      appId: "1:123456789:web:abcdef",  // Emulator doesn't validate this
      messagingSenderId: "123456789",
      projectId: "demo-homigo",  // Must match emulator project
      storageBucket: "demo-homigo.appspot.com",
    );
    
    // CRITICAL: Await Firebase initialization to complete before any Firebase operations
    await Firebase.initializeApp(options: options);
    debugPrint('  ✓ Firebase initialized');
    
    // 🔥 ALWAYS connect to Firebase Emulator for full features
    if (kUseEmulator) {
      await _connectToFirebaseEmulator();
      debugPrint('  ✓ Connected to Firebase Emulator - ALL FEATURES UNLOCKED!');
    }
    
    // Note: Push notifications are disabled in emulator mode
    if (!kUseEmulator) {
      await PushNotificationService.instance.initialize(
        navigatorKey: AppNavigator.navigatorKey,
      );
    }
  } catch (e) {
    debugPrint('❌ Firebase initialization error: $e');
    debugPrint('   Make sure Firebase Emulator is running!');
    debugPrint('   Run: firebase emulators:start --project demo-homigo');
  }
  
  // Step 4: Run the app
  runApp(const ProviderScope(child: MyApp()));
}

/// Connect to Firebase Emulator services
Future<void> _connectToFirebaseEmulator() async {
  try {
    final host = _getEmulatorHost();
    debugPrint('🔧 Connecting to Firebase Emulator at $host...');
    
    // Connect Auth Emulator
    try {
      await FirebaseAuth.instance.useAuthEmulator(host, 9099);
      debugPrint('  ✓ Auth Emulator connected: $host:9099');
    } catch (e) {
      debugPrint('  ⚠️  Auth Emulator already connected or unavailable');
    }
    
    // Connect Firestore Emulator
    try {
      FirebaseFirestore.instance.useFirestoreEmulator(host, 8080);
      debugPrint('  ✓ Firestore Emulator connected: $host:8080');
    } catch (e) {
      debugPrint('  ⚠️  Firestore Emulator already connected or unavailable');
    }
    
    // Connect Storage Emulator
    try {
      await FirebaseStorage.instance.useStorageEmulator(host, 9199);
      debugPrint('  ✓ Storage Emulator connected: $host:9199');
    } catch (e) {
      debugPrint('  ⚠️  Storage Emulator already connected or unavailable');
    }
    
    debugPrint('✅ All Firebase Emulator services connected!');
  } catch (e) {
    debugPrint('❌ Failed to connect to Firebase Emulator: $e');
    debugPrint('   Make sure emulator is running: firebase emulators:start');
  }
}

/// Get the appropriate emulator host based on platform
String _getEmulatorHost() {
  if (kIsWeb) {
    // Web uses localhost
    return 'localhost';
  } else if (Platform.isAndroid) {
    // Android emulator uses special IP to access host machine
    return '10.0.2.2';
  } else {
    // iOS simulator and other platforms use localhost
    return 'localhost';
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Homigo Provider (Emulator)',
      theme: AppTheme.getAppTheme(),
      scrollBehavior: const HomigoScrollBehavior(),
      navigatorKey: AppNavigator.navigatorKey,
      home: kUseEmulator
          ? const _EmulatorWrapper(child: ProviderAppShell())
          : const ProviderAppShell(),
      routes: {
        ServicesManagementPage.routeName: (context) => const ServicesManagementPage(),
        SchedulePage.routeName: (context) => const SchedulePage(),
        AnalyticsPage.routeName: (context) => const AnalyticsPage(),
        SettingsPage.routeName: (context) => const SettingsPage(),
        '/provider-shell': (context) => const ProviderAppShell(),
      },
      themeMode: ThemeMode.light,
      debugShowCheckedModeBanner: false,
    );
  }
}

/// Wrapper widget that shows an emulator indicator
class _EmulatorWrapper extends StatelessWidget {
  final Widget child;
  
  const _EmulatorWrapper({required this.child});
  
  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        child,
        // Emulator indicator badge
        Positioned(
          top: kIsWeb ? 10 : 50,
          right: 10,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.deepOrange,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.2),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.developer_mode,
                  color: Colors.white,
                  size: 16,
                ),
                const SizedBox(width: 6),
                const Text(
                  'EMULATOR',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
