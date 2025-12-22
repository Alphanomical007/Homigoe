import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../authentication/domain/providers/auth_providers.dart';
import '../../../authentication/presentation/pages/login_page.dart';
import '../../../profile/domain/models/provider_profile.dart';
import '../../../profile/presentation/providers/profile_providers.dart';
import '../../../shell/presentation/pages/provider_app_shell.dart';
import 'provider_onboarding_flow_page.dart';

class ProviderEntryGate extends ConsumerWidget {
  const ProviderEntryGate({super.key});

  static bool _isProfileComplete(ProviderProfile? profile) {
    if (profile == null) return false;

    final hasBasics = profile.name.trim().isNotEmpty && profile.phone.trim().isNotEmpty;
    final hasServices = profile.services.isNotEmpty;

    // Bank details are important for weekly withdrawals/payouts.
    final hasBank = (profile.bankAccountNumber?.trim().isNotEmpty ?? false) &&
        (profile.ifscCode?.trim().isNotEmpty ?? false);

    return hasBasics && hasServices && hasBank;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    if (user == null) {
      return const LoginPage();
    }

    final profileAsync = ref.watch(providerProfileStreamProvider);

    return profileAsync.when(
      data: (profile) {
        if (_isProfileComplete(profile)) {
          return const ProviderAppShell();
        }
        return ProviderOnboardingFlowPage(
          providerId: user.uid,
          email: user.email,
          initialName: user.displayName,
          initialPhone: user.phoneNumber,
        );
      },
      loading: () => const _GateLoadingScreen(),
      error: (e, _) => _GateErrorScreen(
        error: e.toString(),
        onRetry: () => ref.invalidate(providerProfileStreamProvider),
      ),
    );
  }
}

class _GateLoadingScreen extends StatelessWidget {
  const _GateLoadingScreen();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: CircularProgressIndicator()),
    );
  }
}

class _GateErrorScreen extends StatelessWidget {
  const _GateErrorScreen({required this.error, required this.onRetry});

  final String error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.error_outline, size: 42),
                const SizedBox(height: 12),
                Text(
                  'Unable to load your profile',
                  style: Theme.of(context).textTheme.titleMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  error,
                  style: Theme.of(context).textTheme.bodyMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: onRetry,
                  child: const Text('Retry'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
