import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../authentication/domain/providers/auth_providers.dart';
import '../../../jobs/data/services/job_firestore_service.dart';
import '../../../profile/data/services/provider_profile_service.dart';
import '../../../profile/domain/models/provider_profile.dart';
import '../../data/services/provider_notification_service.dart';
import '../../domain/models/notification_inbox_summary.dart';
import '../../domain/models/provider_notification.dart';

const String _fallbackProviderId = 'provider_001';

final providerNotificationServiceProvider =
    Provider<ProviderNotificationService>((ref) {
      return ProviderNotificationService();
    });

final jobFirestoreServiceProvider = Provider<JobFirestoreService>((ref) {
  return JobFirestoreService();
});

final providerProfileFutureProvider = FutureProvider<ProviderProfile?>((ref) async {
  final String authProviderId = ref.watch(currentProviderIdProvider);
  final ProviderProfileService profileService = ProviderProfileService();
  return profileService.getProfileByUserId(authProviderId);
});

final providerIdProvider = FutureProvider<String>((ref) async {
  final String authProviderId = ref.watch(currentProviderIdProvider);
  final ProviderProfile? profile = await ref.watch(
    providerProfileFutureProvider.future,
  );
  if (profile != null && profile.id.isNotEmpty) {
    return profile.id;
  }
  if (authProviderId.isNotEmpty) {
    return authProviderId;
  }
  return _fallbackProviderId;
});

final providerNotificationsProvider =
    StreamProvider.autoDispose<List<ProviderNotification>>((ref) async* {
      final ProviderNotificationService service = ref.watch(
        providerNotificationServiceProvider,
      );
      final String providerId = await ref.watch(providerIdProvider.future);
      yield* service.watchNotificationFeed(providerId);
    });

final providerNotificationInboxProvider =
    StreamProvider.autoDispose<NotificationInboxSummary?>((ref) async* {
      final ProviderNotificationService service = ref.watch(
        providerNotificationServiceProvider,
      );
      final String providerId = await ref.watch(providerIdProvider.future);
      yield* service.watchInboxSummary(providerId);
    });
