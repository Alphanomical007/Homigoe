import 'package:flutter/material.dart';
import 'shared/theme/theme.dart';
import 'features/home/presentation/pages/provider_dashboard_screen.dart';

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
      home: const ProviderDashboardScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}


