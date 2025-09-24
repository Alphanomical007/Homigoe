import 'package:flutter/material.dart';
import 'shared/theme/theme.dart';
import 'features/shell/presentation/pages/provider_app_shell.dart';
import 'features/services/presentation/pages/services_management_page.dart';
import 'features/schedule/presentation/pages/schedule_page.dart';
import 'features/analytics/presentation/pages/analytics_page.dart';
import 'features/settings/presentation/pages/settings_page.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Homigo Provider',
      theme: HomigoTheme.lightTheme,
      home: const ProviderAppShell(),
      routes: {
        ServicesManagementPage.routeName: (context) => const ServicesManagementPage(),
        SchedulePage.routeName: (context) => const SchedulePage(),
        AnalyticsPage.routeName: (context) => const AnalyticsPage(),
        SettingsPage.routeName: (context) => const SettingsPage(),
      },
      debugShowCheckedModeBanner: false,
    );
  }
}


