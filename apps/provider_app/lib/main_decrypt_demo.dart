import 'package:flutter/material.dart';

import 'screens/decrypt_splash.dart';

void main() {
  runApp(const _DecryptDemoApp());
}

class _DecryptDemoApp extends StatelessWidget {
  const _DecryptDemoApp();

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'HOMIGOE',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.light(useMaterial3: true),
      home: const SplashExample(),
    );
  }
}

class SplashExample extends StatelessWidget {
  const SplashExample({super.key});

  @override
  Widget build(BuildContext context) {
    return DecryptSplash(
      text: 'HOMIGOE',
      onComplete: () {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute<void>(
            builder: (_) => const HomeScreen(),
          ),
        );
      },
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Text(
          'Welcome to HOMIGOE ',
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: Color(0xFF0E1632),
          ),
        ),
      ),
    );
  }
}