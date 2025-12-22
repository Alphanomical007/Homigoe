import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../authentication/domain/providers/auth_providers.dart';
import '../../../profile/data/services/provider_profile_service.dart';
import '../../../profile/domain/models/provider_profile.dart';
import '../../data/services/provider_payout_service.dart';
import '../../data/services/payout_account_service.dart';
import '../../domain/models/payout_account.dart';
import '../../domain/models/provider_payout_request.dart';

final providerPayoutServiceProvider = Provider<ProviderPayoutService>((ref) {
  return ProviderPayoutService();
});

final payoutAccountServiceProvider = Provider<PayoutAccountService>((ref) {
  return PayoutAccountService();
});

final providerProfileForPayoutsProvider = FutureProvider<ProviderProfile?>((ref) async {
  final String authProviderId = ref.watch(currentProviderIdProvider);
  final ProviderProfileService profileService = ProviderProfileService();
  return profileService.getProfileByUserId(authProviderId);
});

final providerPayoutProviderIdProvider = FutureProvider<String>((ref) async {
  final String authProviderId = ref.watch(currentProviderIdProvider);
  final ProviderProfile? profile =
  await ref.watch(providerProfileForPayoutsProvider.future);

  if (profile != null && profile.id.isNotEmpty) {
    return profile.id;
  }
  if (authProviderId.isNotEmpty) {
    return authProviderId;
  }
  return '';
});

final providerPayoutRequestsProvider =
    StreamProvider.autoDispose<List<ProviderPayoutRequest>>((ref) async* {
  final ProviderPayoutService service = ref.watch(providerPayoutServiceProvider);
  final String providerId = await ref.watch(providerPayoutProviderIdProvider.future);

  if (providerId.isEmpty) {
    yield const <ProviderPayoutRequest>[];
    return;
  }

  yield* service.watchPayoutRequests(providerId);
});

final payoutAccountsProvider =
    StreamProvider.autoDispose<List<PayoutAccount>>((ref) {
  final userId = ref.watch(currentProviderIdProvider);
  if (userId.isEmpty) {
    return Stream.value(const <PayoutAccount>[]);
  }
  final service = ref.watch(payoutAccountServiceProvider);
  return service.watchAccounts(userId);
});

final defaultPayoutAccountProvider = Provider.autoDispose<PayoutAccount?>((ref) {
  final accounts = ref.watch(payoutAccountsProvider).valueOrNull;
  if (accounts == null || accounts.isEmpty) {
    return null;
  }
  return accounts.first;
});
