import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../shared/theme/design_tokens.dart';
import '../../../authentication/domain/providers/auth_providers.dart';
import '../../data/services/provider_profile_service.dart';
import '../../domain/models/provider_profile.dart';
import 'provider_profile_page.dart';

/// Adapter tab that fetches the current provider profile and renders the rich profile page
class ProviderProfileTab extends ConsumerWidget {
  const ProviderProfileTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final providerId = ref.watch(currentProviderIdProvider);
    final service = ProviderProfileService();
    
    // If we don't have a provider ID yet, show loading
    if (providerId.isEmpty) {
      return const Scaffold(
        backgroundColor: DesignTokens.background,
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return StreamBuilder<ProviderProfile?>(
      stream: service.watchProfile(providerId: providerId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting && !snapshot.hasData) {
          return Scaffold(
            backgroundColor: DesignTokens.background,
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: 16),
                  Text(
                    'Loading your profile...',
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Provider ID: $providerId',
                    style: TextStyle(
                      color: Colors.grey[400],
                      fontSize: 12,
                      fontFamily: 'monospace',
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        if (snapshot.hasError) {
          return Scaffold(
            backgroundColor: DesignTokens.background,
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 48, color: Colors.red),
                  const SizedBox(height: 16),
                  Text('Error loading profile: ${snapshot.error}'),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      // Force rebuild to retry
                      (context as Element).markNeedsBuild();
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),
          );
        }

        final ProviderProfile? profile = snapshot.data;

        if (profile == null) {
          return Scaffold(
            backgroundColor: DesignTokens.background,
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.person_off, size: 48, color: Colors.grey),
                  const SizedBox(height: 16),
                  const Text('No profile found'),
                  const SizedBox(height: 8),
                  Text('Provider ID: $providerId', 
                    style: const TextStyle(fontSize: 12, color: Colors.grey)),
                ],
              ),
            ),
          );
        }

        return ProviderProfilePage(
          profile: profile,
          service: service,
          isOwnProfile: true,
        );
      },
    );
  }
}
