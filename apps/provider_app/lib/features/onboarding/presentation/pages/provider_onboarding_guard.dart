import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/models/provider_onboarding.dart';
import '../controllers/provider_onboarding_controller.dart';
import '../widgets/loading/onboarding_error_view.dart';
import '../widgets/loading/onboarding_loading_view.dart';
import 'provider_onboarding_page.dart';
import '../../../shell/presentation/pages/provider_app_shell.dart';

/// Root gate for the provider experience. Ensures onboarding is completed
/// and approved before the provider can enter the main dashboard shell.
class ProviderOnboardingGuard extends ConsumerWidget {
  const ProviderOnboardingGuard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<ProviderOnboardingUiState> onboardingState =
        ref.watch(providerOnboardingControllerProvider);

    return onboardingState.when(
      loading: () => const Scaffold(body: OnboardingLoadingView()),
      error: (Object error, StackTrace stack) => Scaffold(
        body: OnboardingErrorView(
          message: 'We couldn\'t verify your onboarding status. Pull to retry.',
          onRetry: () => ref.invalidate(providerOnboardingControllerProvider),
        ),
      ),
      data: (ProviderOnboardingUiState state) {
        final ProviderReviewState currentState = state.status.state;

        if (currentState == ProviderReviewState.approved) {
          return const ProviderAppShell();
        }

        return const ProviderOnboardingPage();
      },
    );
  }
}

