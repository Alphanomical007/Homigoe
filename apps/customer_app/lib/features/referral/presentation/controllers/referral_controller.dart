
import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../auth/presentation/auth_providers.dart';
import '../../data/referral_repository.dart';
import '../../domain/models/referral.dart';

final referralControllerProvider = StateNotifierProvider.autoDispose<ReferralController, AsyncValue<List<Referral>>>((ref) {
  final user = ref.watch(currentUserProvider);
  final repository = ref.watch(referralRepositoryProvider);
  return ReferralController(repository, user?.uid);
});

class ReferralController extends StateNotifier<AsyncValue<List<Referral>>> {
  final ReferralRepository _repository;
  final String? _userId;
  StreamSubscription? _subscription;

  ReferralController(this._repository, this._userId) : super(const AsyncValue.loading()) {
    _init();
  }

  void _init() {
    if (_userId == null) {
      state = const AsyncValue.data([]);
      return;
    }

    _subscription = _repository.watchReferrals(_userId).listen(
      (referrals) {
        state = AsyncValue.data(referrals);
      },
      onError: (error, stackTrace) {
        state = AsyncValue.error(error, stackTrace);
      },
    );
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
