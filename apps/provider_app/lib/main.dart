import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:firebase_crashlytics/firebase_crashlytics.dart';

import 'screens/decrypt_splash.dart';
import 'config/firebase_options.dart';
import 'shared/theme/theme.dart';
import 'features/analytics/presentation/pages/analytics_page.dart';
import 'features/authentication/domain/providers/auth_providers.dart';
import 'features/authentication/presentation/pages/login_page.dart';
import 'features/notifications/presentation/pages/provider_notifications_page.dart';
import 'features/services/presentation/pages/services_management_page.dart';
import 'features/settings/presentation/pages/settings_page.dart';
import 'features/shell/presentation/pages/provider_app_shell.dart';
import 'shared/navigation/app_navigator.dart';
import 'shared/notifications/push_notification_service.dart';
import 'shared/theme/homigoe_scroll_behavior.dart';
import 'core/constants/route_constants.dart';
import 'features/earnings/presentation/pages/earnings_page.dart';
import 'features/jobs/presentation/pages/active_job_details_screen.dart';
import 'features/profile/presentation/pages/provider_profile_page.dart';
import 'features/jobs/domain/models/provider_job.dart';
import 'features/profile/domain/models/provider_profile.dart';
import 'features/profile/data/services/provider_profile_service.dart';

void main() async {
  print('DEBUG: Provider App main() started');
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness: Brightness.light,
    ),
  );

  try {
    print('DEBUG: Initializing Firebase...');
    // Initialize Firebase before any other SDK usage.
    await Firebase.initializeApp(options: homigoeFirebaseOptions);
    print('DEBUG: Firebase initialized successfully');
  } catch (error, stackTrace) {
    debugPrint('Firebase initialization failed: $error');
    debugPrintStack(stackTrace: stackTrace);
  }

  try {
    print('DEBUG: Initializing Push Notifications...');
    await PushNotificationService.instance.initialize(
      navigatorKey: AppNavigator.navigatorKey,
    );
    print('DEBUG: Push Notifications initialized');
  } catch (error) {
    debugPrint('Failed to initialize push notifications: $error');
  }

  print('DEBUG: Running App');
  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'HOMIGOE Provider',
      theme: HomigoeTheme.provider,
      scrollBehavior: const HomigoeScrollBehavior(),
      navigatorKey: AppNavigator.navigatorKey,
      builder: (context, child) {
        return child ?? const SizedBox.shrink();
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
        RouteConstants.login: (context) => const LoginPage(),
        ServicesManagementPage.routeName: (context) =>
            const ServicesManagementPage(),
        AnalyticsPage.routeName: (context) => const AnalyticsPage(),
        SettingsPage.routeName: (context) => const SettingsPage(),
        ProviderNotificationsPage.routeName: (context) =>
            const ProviderNotificationsPage(),
        '/provider-shell': (context) => const ProviderAppShell(),
        // Added Routes
        RouteConstants.earnings: (context) => const EarningsPage(),
        RouteConstants.activeJobDetails: (context) {
          final args = ModalRoute.of(context)!.settings.arguments as ProviderJob;
          return ActiveJobDetailsScreen(job: args);
        },
        RouteConstants.profile: (context) {
          final args = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
          return ProviderProfilePage(
            profile: args['profile'] as ProviderProfile,
            service: args['service'] as ProviderProfileService,
            isOwnProfile: args['isOwnProfile'] as bool? ?? false,
          );
        },
      },
      themeMode: ThemeMode.light,
      debugShowCheckedModeBanner: false,
    );
  }
}

