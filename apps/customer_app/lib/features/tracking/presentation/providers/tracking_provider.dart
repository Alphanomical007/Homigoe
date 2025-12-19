import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/tracking_repository.dart';

final providerLocationStreamProvider =
    StreamProvider.family<ProviderLocation?, String>((ref, providerId) {
  final repository = ref.watch(trackingRepositoryProvider);
  return repository.streamProviderLocation(providerId);
});
