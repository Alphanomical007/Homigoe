import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'shared/theme/theme.dart';
import 'shared/theme/homigo_scroll_behavior.dart';
import 'features/shell/presentation/pages/provider_app_shell.dart';
import 'features/services/presentation/pages/services_management_page.dart';
import 'features/schedule/presentation/pages/schedule_page.dart';
import 'features/analytics/presentation/pages/analytics_page.dart';
import 'features/settings/presentation/pages/settings_page.dart';

void main() {
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
    statusBarBrightness: Brightness.light,
  ));
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Homigo Provider',
      theme: HomigoTheme.lightTheme,
      scrollBehavior: const HomigoScrollBehavior(),
      home: const ProviderAppShell(),
      routes: {
        ServicesManagementPage.routeName: (context) => const ServicesManagementPage(),
        SchedulePage.routeName: (context) => const SchedulePage(),
        AnalyticsPage.routeName: (context) => const AnalyticsPage(),
        SettingsPage.routeName: (context) => const SettingsPage(),
      },
      themeMode: ThemeMode.light,
      debugShowCheckedModeBanner: false,
    );
  }
}


