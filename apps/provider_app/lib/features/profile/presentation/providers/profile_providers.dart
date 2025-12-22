import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/services/provider_profile_service.dart';
import '../../domain/models/provider_profile.dart';
import '../../../authentication/domain/providers/auth_providers.dart';

final providerProfileServiceProvider = Provider<ProviderProfileService>((ref) {
  return ProviderProfileService();
});

final providerProfileStreamProvider = StreamProvider<ProviderProfile?>((ref) {
  final service = ref.watch(providerProfileServiceProvider);
  final providerId = ref.watch(currentProviderIdProvider);
  if (providerId.isEmpty) {
    return Stream<ProviderProfile?>.value(null);
  }
  return service.watchProfile(providerId: providerId);
});
