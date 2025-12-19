import 'dart:async';
import 'package:universal_io/io.dart';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/domain/app_user.dart';
import '../../../auth/presentation/auth_providers.dart';
import '../../data/user_profile_repository.dart';
import '../../domain/models/customer_profile.dart';
import '../../domain/models/saved_address.dart';
import '../../../../core/services/image_upload_service.dart';

/// State notifier responsible for managing the customer profile lifecycle.
class ProfileController extends StateNotifier<AsyncValue<CustomerProfile?>> {
  ProfileController(this._ref) : super(const AsyncValue.loading()) {
    final AppUser? user = _ref.read(currentUserProvider);
    if (user == null) {
      state = const AsyncValue.data(null);
    } else {
      _attachProfileStream(user);
    }
  }

  final Ref _ref;
  String? _currentUid;
  StreamSubscription<CustomerProfile?>? _profileSubscription;

  void handleAuthState(AsyncValue<AppUser?> authValue) {
    authValue.when(
      data: (AppUser? user) {
        if (user == null) {
          _clearProfileState();
        } else {
          if (user.uid != _currentUid || state.hasError) {
            _attachProfileStream(user);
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
    final AppUser? user = _ref.read(currentUserProvider);
    if (user == null) {
      state = const AsyncValue.data(null);
      return;
    }
    state = const AsyncValue<CustomerProfile?>.loading();
    try {
      await _ref
          .read(userProfileRepositoryProvider)
          .ensureUserProfile(user);
    } on Object catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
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

  Future<void> uploadProfilePhoto(File imageFile) async {
    final String? uid = _currentUid;
    if (uid == null) {
      return;
    }

    state = const AsyncValue<CustomerProfile?>.loading();
    state = await AsyncValue.guard<CustomerProfile?>(() async {
      // 1. Upload image
      final imageUploadService = _ref.read(imageUploadServiceProvider);
      final String photoUrl = await imageUploadService.uploadImage(
        file: imageFile,
        pathPrefix: 'user_profiles/$uid',
        fileName: 'profile_photo.jpg', // Overwrite existing photo
      );

      // 2. Update profile with new URL
      final UserProfileRepository repository = _ref.read(
        userProfileRepositoryProvider,
      );
      final CustomerProfile updated = await repository.updateProfile(
        uid,
        photoUrl: photoUrl,
      );
      return updated;
    });
  }

  /// Updates the entire profile with new data
  Future<void> updateProfile(CustomerProfile updatedProfile) async {
    final String? uid = _currentUid;
    if (uid == null) {
      return;
    }
    state = const AsyncValue<CustomerProfile?>.loading();
    state = await AsyncValue.guard<CustomerProfile?>(() async {
      final UserProfileRepository repository = _ref.read(
        userProfileRepositoryProvider,
      );
      final CustomerProfile updated = await repository.updateFullProfile(
        uid,
        updatedProfile,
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

  Future<void> _attachProfileStream(AppUser user) async {
    _currentUid = user.uid;
    state = const AsyncValue<CustomerProfile?>.loading();

    await _profileSubscription?.cancel();

    final UserProfileRepository repository =
        _ref.read(userProfileRepositoryProvider);

    try {
      await repository.ensureUserProfile(user);
    } on Object catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
      return;
    }

    _profileSubscription = repository.watchProfile(user).listen(
      (CustomerProfile? profile) {
        if (!mounted) {
          return;
        }
        state = AsyncValue.data(profile);
      },
      onError: (Object error, StackTrace stackTrace) {
        if (!mounted) {
          return;
        }
        state = AsyncValue.error(error, stackTrace);
      },
    );
  }

  void _clearProfileState() {
    _currentUid = null;
    state = const AsyncValue.data(null);
    _profileSubscription?.cancel();
    _profileSubscription = null;
  }

  String _generateId() {
    const String chars = 'abcdefghijklmnopqrstuvwxyz0123456789';
    final Random random = Random();
    return List<String>.generate(
      20,
      (int _) => chars[random.nextInt(chars.length)],
    ).join();
  }

  @override
  void dispose() {
    _profileSubscription?.cancel();
    super.dispose();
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
