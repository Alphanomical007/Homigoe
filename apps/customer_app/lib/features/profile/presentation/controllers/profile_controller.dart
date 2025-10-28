import 'dart:async';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/domain/app_user.dart';
import '../../../auth/presentation/auth_providers.dart';
import '../../data/user_profile_repository.dart';
import '../../domain/models/customer_profile.dart';
import '../../domain/models/saved_address.dart';

/// State notifier responsible for managing the customer profile lifecycle.
class ProfileController extends StateNotifier<AsyncValue<CustomerProfile?>> {
  ProfileController(this._ref) : super(const AsyncValue.loading()) {
    final AppUser? user = _ref.read(currentUserProvider);
    if (user == null) {
      state = const AsyncValue.data(null);
    } else {
      _loadProfile(user, keepPrevious: false);
    }
  }

  final Ref _ref;
  String? _currentUid;
  bool _isLoadingProfile = false;

  void handleAuthState(AsyncValue<AppUser?> authValue) {
    authValue.when(
      data: (AppUser? user) {
        if (user == null) {
          _currentUid = null;
          state = const AsyncValue.data(null);
        } else {
          if (user.uid != _currentUid || state.hasError) {
            _loadProfile(user, keepPrevious: true);
          }
        }
      },
      loading: () {
        state = const AsyncValue<CustomerProfile?>.loading();
      },
      error: (Object error, StackTrace stackTrace) {
        state = AsyncValue.error(error, stackTrace);
      },
    );
  }

  Future<void> refresh() async {
    final String? uid = _currentUid;
    if (uid == null) {
      state = const AsyncValue.data(null);
      return;
    }
    final AppUser? user = _ref.read(currentUserProvider);
    if (user == null) {
      state = const AsyncValue.data(null);
      return;
    }
    await _loadProfile(user, keepPrevious: true);
  }

  Future<void> updatePersonalInfo({
    String? displayName,
    String? phoneNumber,
    String? photoUrl,
  }) async {
    final String? uid = _currentUid;
    if (uid == null) {
      return;
    }
    state = const AsyncValue<CustomerProfile?>.loading();
    state = await AsyncValue.guard<CustomerProfile?>(() async {
      final UserProfileRepository repository = _ref.read(
        userProfileRepositoryProvider,
      );
      final CustomerProfile updated = await repository.updateProfile(
        uid,
        displayName: displayName,
        phoneNumber: phoneNumber,
        photoUrl: photoUrl,
      );
      return updated;
    });
  }

  Future<void> saveAddress({
    String? addressId,
    required String label,
    required String line1,
    String? line2,
    required String city,
    required String stateName,
    required String postalCode,
    required String country,
    required bool setAsDefault,
    double? latitude,
    double? longitude,
    String? geohash,
    String? formattedAddress,
  }) async {
    final String? uid = _currentUid;
    final CustomerProfile? current = state.valueOrNull;
    if (uid == null) {
      return;
    }

    final String id = addressId ?? _generateId();
    final bool makeDefault =
        setAsDefault || (current?.addresses.isEmpty ?? true);

    final SavedAddress address = SavedAddress(
      id: id,
      label: label,
      line1: line1,
      line2: line2,
      city: city,
      state: stateName,
      postalCode: postalCode,
      country: country,
      isDefault: makeDefault,
      latitude: latitude,
      longitude: longitude,
      geohash: geohash,
      formattedAddress: formattedAddress,
    );

    state = const AsyncValue<CustomerProfile?>.loading();
    state = await AsyncValue.guard<CustomerProfile?>(() async {
      final UserProfileRepository repository = _ref.read(
        userProfileRepositoryProvider,
      );
      final CustomerProfile updated = await repository.upsertAddress(
        uid,
        address,
      );
      return updated;
    });
  }

  Future<void> removeAddress(String addressId) async {
    final String? uid = _currentUid;
    if (uid == null) {
      return;
    }
    state = const AsyncValue<CustomerProfile?>.loading();
    state = await AsyncValue.guard<CustomerProfile?>(() async {
      final UserProfileRepository repository = _ref.read(
        userProfileRepositoryProvider,
      );
      final CustomerProfile updated = await repository.deleteAddress(
        uid,
        addressId,
      );
      return updated;
    });
  }

  Future<void> markAddressAsDefault(String addressId) async {
    final String? uid = _currentUid;
    if (uid == null) {
      return;
    }
    state = const AsyncValue<CustomerProfile?>.loading();
    state = await AsyncValue.guard<CustomerProfile?>(() async {
      final UserProfileRepository repository = _ref.read(
        userProfileRepositoryProvider,
      );
      final CustomerProfile updated = await repository.setDefaultAddress(
        uid,
        addressId,
      );
      return updated;
    });
  }

  Future<void> _loadProfile(AppUser user, {required bool keepPrevious}) async {
    if (_isLoadingProfile) {
      return;
    }
    _isLoadingProfile = true;
    _currentUid = user.uid;
    state = const AsyncValue<CustomerProfile?>.loading();

    try {
      state = await AsyncValue.guard<CustomerProfile?>(() async {
        final UserProfileRepository repository = _ref.read(
          userProfileRepositoryProvider,
        );
        // Add timeout to prevent infinite loading
        final CustomerProfile profile = await repository
            .ensureUserProfile(user)
            .timeout(
              const Duration(seconds: 10),
              onTimeout: () {
                throw TimeoutException('Profile loading timed out');
              },
            );
        return profile;
      });
    } finally {
      // Always reset the loading flag, even on error
      _isLoadingProfile = false;
    }
  }

  String _generateId() {
    const String chars = 'abcdefghijklmnopqrstuvwxyz0123456789';
    final Random random = Random();
    return List<String>.generate(
      20,
      (int _) => chars[random.nextInt(chars.length)],
    ).join();
  }
}

final profileControllerProvider =
    StateNotifierProvider<ProfileController, AsyncValue<CustomerProfile?>>((
      Ref ref,
    ) {
      final ProfileController controller = ProfileController(ref);
      ref.listen<AsyncValue<AppUser?>>(authStateChangesProvider, (
        AsyncValue<AppUser?>? previous,
        AsyncValue<AppUser?> next,
      ) {
        controller.handleAuthState(next);
      });
      return controller;
    });
