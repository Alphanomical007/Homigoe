import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'config/firebase_options.dart';
import 'core/config/firebase_emulator_config.dart';
import 'core/theme/app_theme.dart';
import 'features/analytics/presentation/pages/analytics_page.dart';
import 'features/authentication/domain/providers/auth_providers.dart';
import 'features/authentication/presentation/pages/login_page.dart';
import 'features/notifications/presentation/pages/provider_notifications_page.dart';
import 'features/schedule/presentation/pages/schedule_page.dart';
import 'features/services/presentation/pages/services_management_page.dart';
import 'features/settings/presentation/pages/settings_page.dart';
import 'features/shell/presentation/pages/provider_app_shell.dart';
import 'shared/navigation/app_navigator.dart';
import 'shared/notifications/push_notification_service.dart';
import 'shared/theme/homigo_scroll_behavior.dart';
import 'screens/decrypt_splash.dart';

// Demo mode configuration - set to true to skip onboarding
const bool kDemoMode = false;

/// Enables the local mock authentication flow with cached credentials.
const bool kUseMockAuth = false;

Future<void> main() async {
  // Ensure Flutter binding is initialized before any async operations
  WidgetsFlutterBinding.ensureInitialized();

  // Set system UI overlay style
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness: Brightness.light,
    ),
  );

  bool fallbackDemoMode = false;
  try {
    // Initialize Firebase before any other SDK usage.
    await Firebase.initializeApp(options: homigoFirebaseOptions);

    // Wire up the local Firebase emulator if enabled.
    await FirebaseEmulatorConfig.configureEmulators();

    // If placeholder values slip through and emulator is disabled, fall back to demo mode.
    fallbackDemoMode = false;
  } catch (error, stackTrace) {
    debugPrint('Firebase initialization failed: $error');
    debugPrintStack(stackTrace: stackTrace);
    fallbackDemoMode = !FirebaseEmulatorConfig.isEmulatorEnabled;
  }

  // Configure Firebase based on mode
  if (fallbackDemoMode) {
    try {
      await FirebaseFirestore.instance.disableNetwork();
      debugPrint('Demo mode: Firestore network disabled (offline).');
    } catch (error) {
      debugPrint('Failed to disable Firestore network: $error');
    }
    debugPrint('Push notifications disabled in demo mode.');
  } else {
    if (!FirebaseEmulatorConfig.isEmulatorEnabled) {
      try {
        await PushNotificationService.instance.initialize(
          navigatorKey: AppNavigator.navigatorKey,
        );
      } catch (error) {
        debugPrint('Failed to initialize push notifications: $error');
      }
    } else {
      debugPrint(
        'Push notifications skipped while running against the emulator.',
      );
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
      builder: (context, child) {
        if (!FirebaseEmulatorConfig.isEmulatorEnabled) {
          return child ?? const SizedBox.shrink();
        }
        final Widget base = child ?? const SizedBox.expand();
        return Stack(children: <Widget>[base, const _EmulatorBanner()]);
      },
      home: Consumer(
        builder: (context, ref, _) => DecryptSplash(
          text: 'HOMIGOE',
          onComplete: () {
            final authState = ref.read(authControllerProvider);
            final bool isAuthenticated = authState.maybeWhen(
              authenticated: (_) => true,
              orElse: () => false,
            );

            final navigator = Navigator.of(context);
            if (!navigator.mounted) {
              return;
            }

            if (!isAuthenticated) {
              navigator.pushReplacement(
                MaterialPageRoute<void>(builder: (_) => const LoginPage()),
              );
              return;
            }

            navigator.pushReplacementNamed('/provider-shell');
          },
        ),
      ),
      routes: {
        ServicesManagementPage.routeName: (context) =>
            const ServicesManagementPage(),
        SchedulePage.routeName: (context) => const SchedulePage(),
        AnalyticsPage.routeName: (context) => const AnalyticsPage(),
        SettingsPage.routeName: (context) => const SettingsPage(),
        ProviderNotificationsPage.routeName: (context) =>
            const ProviderNotificationsPage(),
        '/provider-shell': (context) => const ProviderAppShell(),
      },
      themeMode: ThemeMode.light,
      debugShowCheckedModeBanner: false,
    );
  }
}

class _EmulatorBanner extends StatelessWidget {
  const _EmulatorBanner();

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: 8,
      right: 8,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: Colors.orange.shade700,
          borderRadius: BorderRadius.circular(4),
        ),
        child: const Padding(
          padding: EdgeInsets.symmetric(horizontal: 6, vertical: 3),
          child: Text(
            'EMU',
            style: TextStyle(
              color: Colors.white,
              fontSize: 9,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}
