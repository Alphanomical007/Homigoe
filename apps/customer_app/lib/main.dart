import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/services.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'shared/theme/theme.dart';
import 'shared/theme/homigo_scroll_behavior.dart';
import 'core/services/app_initialization_service.dart';
import 'core/services/push_notification_service.dart';
import 'features/shell/presentation/pages/app_shell.dart';
import 'config/payment_config.dart';

// Demo mode configuration - set to true to skip login
const bool kDemoMode = true;

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  debugPrint('📬 Background message received (${message.messageId})');
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
    statusBarBrightness: Brightness.light,
  ));
  
  // Initialize Firebase (in production, use proper firebase_options.dart)
  bool demoMode = false;
  try {
    const options = FirebaseOptions(
      apiKey: "your-api-key",
      appId: "your-app-id",
      messagingSenderId: "your-messaging-sender-id",
      projectId: "homigo-demo",
    );
    await Firebase.initializeApp(options: options);
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
    if (PaymentConfig.isStripeConfigured) {
      Stripe.publishableKey = PaymentConfig.stripePublishableKey;
      Stripe.merchantIdentifier = PaymentConfig.merchantDisplayName;
      await Stripe.instance.applySettings();
    } else {
      debugPrint('Stripe publishable key not provided. Payment flow will stay disabled.');
    }
    // If placeholder options are in use, treat as demo mode and avoid network calls
    final usingPlaceholder = options.apiKey == 'your-api-key' || options.appId == 'your-app-id';
    if (usingPlaceholder) {
      demoMode = true;
    }
  } catch (e) {
    // Firebase initialization failed - continue with demo mode
    debugPrint('Firebase initialization failed: $e. Running in demo mode.');
    demoMode = true;
    // Try to continue even if Firebase isn't initialized
  }

  // In demo mode, force Firestore to offline to suppress backend permission/network errors
  if (demoMode) {
    try {
      await FirebaseFirestore.instance.disableNetwork();
      debugPrint('Demo mode: Firestore network disabled (offline).');
    } catch (e) {
      debugPrint('Could not disable Firestore network: $e');
    }
  }
  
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
      theme: HomigoTheme.lightTheme,
      scrollBehavior: const HomigoScrollBehavior(),
      home: const AppShell(), // Skip auth in demo mode
      themeMode: ThemeMode.light,
      debugShowCheckedModeBanner: false,
    );
  }
}
