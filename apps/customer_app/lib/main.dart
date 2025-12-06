import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:firebase_performance/firebase_performance.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart'; // For PlatformDispatcher
import 'package:flutter/services.dart';
import 'core/theme/app_theme.dart';
import 'shared/theme/homigoe_scroll_behavior.dart';
import 'core/services/app_initialization_service.dart';
import 'core/services/push_notification_service.dart';
import 'features/shell/presentation/pages/app_shell.dart';
import 'features/auth/presentation/pages/login_page.dart';
import 'features/auth/presentation/auth_controller.dart';
import 'screens/decrypt_splash.dart';
import 'core/config/firebase_emulator_config.dart';
import 'features/location/presentation/pages/location_loading_screen.dart';
import 'shared/providers/location_provider.dart';
import 'config/firebase_options.dart';

import 'config/routes/route_generator.dart';

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: homigoeFirebaseOptions);
  debugPrint('Handling a background message: ${message.messageId}');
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
  
  final bool emulatorEnabled = FirebaseEmulatorConfig.isEmulatorEnabled;
  bool disableNetwork = false;
  try {
    await Firebase.initializeApp(options: homigoeFirebaseOptions);
    
    if (!emulatorEnabled) {
      // Pass all uncaught "fatal" errors from the framework to Crashlytics
      FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterFatalError;
      // Pass all uncaught asynchronous errors that aren't handled by the Flutter framework to Crashlytics
      PlatformDispatcher.instance.onError = (error, stack) {
        FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
        return true;
      };
    }

    // Initialize Performance Monitoring
    FirebasePerformance.instance.setPerformanceCollectionEnabled(true);

    await FirebaseEmulatorConfig.configureEmulators();

    // Force fresh auth session in emulator to avoid stale/invalid refresh tokens
    if (emulatorEnabled) {
      try {
        await FirebaseAuth.instance.signOut();
        debugPrint('🔄 Customer app: Signed out to clear stale emulator tokens');
      } catch (e) {
        debugPrint('⚠️ Customer app: Sign-out failed while clearing emulator tokens: $e');
      }
    }

    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
  } catch (error, stackTrace) {
    debugPrint('Firebase initialization failed: $error');
    debugPrint('$stackTrace');
    disableNetwork = !emulatorEnabled;
  }

  if (disableNetwork && !emulatorEnabled) {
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
  bool _initFailed = false;
  String? _initError;

  @override
  void initState() {
    super.initState();
    _initializeApp();
  }

  Future<void> _initializeApp() async {
    try {
      final initService = ref.read(appInitializationServiceProvider);
      await initService.initializeApp();
      if (!FirebaseEmulatorConfig.isEmulatorEnabled) {
        await ref.read(pushNotificationServiceProvider).initialize();
      } else {
        debugPrint('Push notifications skipped while using the emulator.');
      }
      if (mounted && _initFailed) {
        setState(() {
          _initFailed = false;
          _initError = null;
        });
      }
    } catch (e) {
      debugPrint('App initialization failed: $e');
      if (mounted) {
        setState(() {
          _initFailed = true;
          _initError = e.toString();
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_initFailed) {
      return MaterialApp(
        title: 'Homigoe Customer',
        theme: HomigoeTheme.customer(),
        home: Scaffold(
          body: SafeArea(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.cloud_off, size: 48),
                    const SizedBox(height: 12),
                    const Text(
                      'Unable to start Homigoe',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _initError ?? 'Initialization failed. Check configuration and retry.',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.black54),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: _initializeApp,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    return MaterialApp(
      title: 'Homigoe Customer',
      theme: HomigoeTheme.customer(),
      scrollBehavior: const HomigoeScrollBehavior(),
      home: Consumer(
        builder: (context, ref, _) => DecryptSplash(
          text: 'HOMIGOE',
          onComplete: () {
            final authState = ref.read(authControllerProvider);
            final bool isAuthenticated =
                authState.maybeWhen(authenticated: (_) => true, orElse: () => false);

            if (!mounted) return;

            final navigator = Navigator.of(context);

            if (!isAuthenticated) {
              navigator.pushReplacement(
                MaterialPageRoute<void>(
                  builder: (_) => const LoginPage(),
                ),
              );
              return;
            }

            final String address = ref.read(currentAddressProvider);
            final bool needsLocation =
                address.isEmpty || address == 'Location not available';

            if (needsLocation) {
              navigator.pushReplacement(
                MaterialPageRoute<void>(
                  builder: (_) => const LocationLoadingScreen(),
                ),
              );
            } else {
              navigator.pushReplacementNamed('/home');
            }
          },
        ),
      ),
      routes: {
        '/home': (context) => const AppShell(), // Home route after location fetch
      },
      onGenerateRoute: RouteGenerator.generateRoute,
      themeMode: ThemeMode.light,
      debugShowCheckedModeBanner: false,
    );
  }
}
