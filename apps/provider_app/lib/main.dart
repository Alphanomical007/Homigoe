import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/theme/app_theme.dart';
import 'core/config/firebase_emulator_config.dart';
import 'features/analytics/presentation/pages/analytics_page.dart';
import 'features/onboarding_v2/presentation/pages/partner_onboarding_gate.dart';
import 'features/schedule/presentation/pages/schedule_page.dart';
import 'features/services/presentation/pages/services_management_page.dart';
import 'features/settings/presentation/pages/settings_page.dart';
import 'features/shell/presentation/pages/provider_app_shell.dart';
import 'shared/navigation/app_navigator.dart';
import 'shared/notifications/push_notification_service.dart';
import 'shared/theme/homigo_scroll_behavior.dart';

// Demo mode configuration - set to true to skip onboarding
const bool kDemoMode = true;

const FirebaseOptions _demoFirebaseOptions = FirebaseOptions(
  apiKey: 'your-api-key',
  appId: 'your-app-id',
  messagingSenderId: 'your-messaging-sender-id',
  projectId: 'homigo-demo',
);

Future<void> main() async {
  // Ensure Flutter binding is initialized before any async operations
  WidgetsFlutterBinding.ensureInitialized();
  
  // Set system UI overlay style
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
    statusBarBrightness: Brightness.light,
  ));

  final bool emulatorEnabled = FirebaseEmulatorConfig.isEmulatorEnabled;
  bool demoMode = false;
  try {
    // Initialize Firebase first before any Firebase-related operations
    if (kIsWeb) {
      await Firebase.initializeApp(options: _demoFirebaseOptions);
    } else {
      await Firebase.initializeApp(options: _demoFirebaseOptions);
    }
    
    // Configure Firebase Emulator (if enabled in debug mode)
    await FirebaseEmulatorConfig.configureEmulators();
    
    // Check if using placeholder credentials
    final usingPlaceholder = _demoFirebaseOptions.apiKey == 'your-api-key' ||
        _demoFirebaseOptions.appId == 'your-app-id';
    demoMode = usingPlaceholder && !emulatorEnabled;
  } catch (error, stackTrace) {
    debugPrint('Firebase initialization failed: $error');
    debugPrintStack(stackTrace: stackTrace);
    demoMode = !emulatorEnabled;
  }

  // Configure Firebase based on mode
  if (demoMode && !emulatorEnabled) {
    try {
      await FirebaseFirestore.instance.disableNetwork();
      debugPrint('Demo mode: Firestore network disabled (offline).');
    } catch (error) {
      debugPrint('Failed to disable Firestore network: $error');
    }
    debugPrint('Push notifications disabled in demo mode.');
  } else {
    // Initialize push notifications only in production mode
    try {
      await PushNotificationService.instance.initialize(
        navigatorKey: AppNavigator.navigatorKey,
      );
    } catch (error) {
      debugPrint('Failed to initialize push notifications: $error');
    }
  }

  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Homigo Provider',
      theme: AppTheme.getAppTheme(),
      scrollBehavior: const HomigoScrollBehavior(),
      navigatorKey: AppNavigator.navigatorKey,
  home: kDemoMode ? const ProviderAppShell() : const PartnerOnboardingGate(),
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


