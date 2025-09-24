import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../auth_controller.dart';
import '../pages/login_page.dart';
import '../../../home/presentation/widgets/main_navigation.dart';

/// Widget that handles authentication routing
class AuthWrapper extends ConsumerWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authControllerProvider);
    
    return authState.when(
      initial: () => const LoginPage(),
      loading: () => const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      ),
      authenticated: (user) => const MainNavigation(),
      unauthenticated: () => const LoginPage(),
      error: (message) => const LoginPage(),
    );
  }
}