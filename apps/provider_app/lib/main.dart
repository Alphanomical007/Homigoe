import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'features/analytics/presentation/pages/analytics_page.dart';
import 'features/schedule/presentation/pages/schedule_page.dart';
import 'features/services/presentation/pages/services_management_page.dart';
import 'features/settings/presentation/pages/settings_page.dart';
import 'features/shell/presentation/pages/provider_app_shell.dart';
import 'shared/navigation/app_navigator.dart';
import 'shared/notifications/push_notification_service.dart';
import 'shared/theme/homigo_scroll_behavior.dart';
import 'shared/theme/theme.dart';

// Demo mode configuration - set to true to skip onboarding
const bool kDemoMode = true;

const FirebaseOptions _demoFirebaseOptions = FirebaseOptions(
  apiKey: 'your-api-key',
  appId: 'your-app-id',
  messagingSenderId: 'your-messaging-sender-id',
  projectId: 'homigo-demo',
);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
    statusBarBrightness: Brightness.light,
  ));

  bool demoMode = false;
  try {
    if (kIsWeb) {
      await Firebase.initializeApp(options: _demoFirebaseOptions);
    } else {
      await Firebase.initializeApp(options: _demoFirebaseOptions);
    }
    final usingPlaceholder = _demoFirebaseOptions.apiKey == 'your-api-key' ||
        _demoFirebaseOptions.appId == 'your-app-id';
    if (usingPlaceholder) {
      demoMode = true;
    }
  } catch (error, stackTrace) {
    debugPrint('Firebase initialization failed: $error');
    debugPrintStack(stackTrace: stackTrace);
    demoMode = true;
  }

  if (demoMode) {
    try {
      await FirebaseFirestore.instance.disableNetwork();
      debugPrint('Demo mode: Firestore network disabled (offline).');
    } catch (error) {
      debugPrint('Failed to disable Firestore network: $error');
    }
    debugPrint('Push notifications disabled in demo mode.');
  } else {
    await PushNotificationService.instance.initialize(
      navigatorKey: AppNavigator.navigatorKey,
    );
  }

  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Homigo Provider',
      theme: HomigoTheme.lightTheme,
      scrollBehavior: const HomigoScrollBehavior(),
      navigatorKey: AppNavigator.navigatorKey,
      home: const ProviderAppShell(), // Skip onboarding in demo mode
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


