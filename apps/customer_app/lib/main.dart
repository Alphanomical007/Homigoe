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
import 'features/auth/presentation/pages/login_page.dart';
import 'features/auth/presentation/auth_controller.dart';
import 'screens/decrypt_splash.dart';
import 'core/config/firebase_emulator_config.dart';
import 'features/location/presentation/pages/location_loading_screen.dart';
import 'shared/providers/location_provider.dart';
import 'config/firebase_options.dart';

// Demo mode configuration - disable to use real backend data
const bool kDemoMode = false;

/// When true, the app uses the local mock auth pipeline with cached sessions.
const bool kUseMockAuth = false;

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
  
  final bool emulatorEnabled = FirebaseEmulatorConfig.isEmulatorEnabled;
  bool disableNetwork = false;
  try {
    await Firebase.initializeApp(options: homigoFirebaseOptions);
    await FirebaseEmulatorConfig.configureEmulators();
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
      home: Consumer(
        builder: (context, ref, _) => DecryptSplash(
          text: 'HOMIGO',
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
      themeMode: ThemeMode.light,
      debugShowCheckedModeBanner: false,
    );
  }
}
