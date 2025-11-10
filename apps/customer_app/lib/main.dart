import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/services.dart';
import 'core/theme/app_theme.dart';
import 'shared/theme/homigo_scroll_behavior.dart';
import 'core/services/app_initialization_service.dart';
import 'core/services/push_notification_service.dart';
import 'features/shell/presentation/pages/app_shell.dart';
import 'screens/decrypt_splash.dart';
import 'core/config/firebase_emulator_config.dart';

// Demo mode configuration - set to true to skip login
const bool kDemoMode = true;

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // Firebase should already be initialized by main()
  // Background message received
}

/// Main entry point - async to ensure Firebase initialization completes before running app
Future<void> main() async {
  // Step 1: Ensure Flutter binding is initialized before any async operations
  WidgetsFlutterBinding.ensureInitialized();
  
  // Step 2: Set system UI overlay style
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
    statusBarBrightness: Brightness.light,
  ));
  
  // Step 3: Initialize Firebase and wait for completion before proceeding
  // Step 3: Initialize Firebase and wait for completion before proceeding
  final bool emulatorEnabled = FirebaseEmulatorConfig.isEmulatorEnabled;
  bool demoMode = false;
  try {
    // Initializing Firebase...
    
    const options = FirebaseOptions(
      apiKey: "your-api-key",
      appId: "your-app-id",
      messagingSenderId: "your-messaging-sender-id",
      projectId: "homigo-demo",
    );
    
    // CRITICAL: Await Firebase initialization to complete before any Firebase operations
    await Firebase.initializeApp(options: options);
    
    // Configure Firebase Emulator (if enabled in debug mode)
    await FirebaseEmulatorConfig.configureEmulators();
    
    // Register background message handler after Firebase is initialized
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
    
    // If placeholder options are in use, treat as demo mode and avoid network calls
    final usingPlaceholder = options.apiKey == 'your-api-key' || options.appId == 'your-app-id';
    demoMode = usingPlaceholder && !emulatorEnabled;
  } catch (e) {
    // Firebase initialization failed - fall back to demo mode only when emulator is disabled
    demoMode = !emulatorEnabled;
  }
  // Step 4: In demo mode, disable Firestore network to suppress backend errors
  if (demoMode && !emulatorEnabled) {
    try {
      await FirebaseFirestore.instance.disableNetwork();
    } catch (e) {
      // Could not disable network
    }
  }
  
  // Step 5: Run the app ONLY after all initialization is complete
  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends ConsumerStatefulWidget {
  const MyApp({super.key});

  @override
  ConsumerState<MyApp> createState() => _MyAppState();
}

class _MyAppState extends ConsumerState<MyApp> {
  @override
  void initState() {
    super.initState();
    _initializeApp();
  }

  Future<void> _initializeApp() async {
    try {
      final initService = ref.read(appInitializationServiceProvider);
      await initService.initializeApp();
      await ref.read(pushNotificationServiceProvider).initialize();
    } catch (e) {
      debugPrint('App initialization failed: $e');
      // Continue with demo mode
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Homigo Customer',
      theme: AppTheme.getAppTheme(),
      scrollBehavior: const HomigoScrollBehavior(),
      home: Builder(
        builder: (context) => DecryptSplash(
          text: 'HOMIGOE',
          onComplete: () =>
              Navigator.of(context).pushReplacementNamed('/home'),
        ),
      ),
      routes: {
        '/home': (context) => const AppShell(), // Home route after location fetch
      },
      themeMode: ThemeMode.light,
      debugShowCheckedModeBanner: false,
    );
  }
}
