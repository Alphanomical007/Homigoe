import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../main.dart' show kDemoMode;
import '../../auth/domain/app_user.dart';
import '../domain/models/customer_profile.dart';
import '../domain/models/saved_address.dart';

/// Repository responsible for persisting customer profiles inside Firestore.
class UserProfileRepository {
  UserProfileRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _collection =>
      _firestore.collection('users');

  /// Ensures that a profile document exists for this user and returns it.
  Future<CustomerProfile> ensureUserProfile(AppUser user) async {
    // DEMO MODE: Return a mock profile immediately
    if (kDemoMode) {
      debugPrint('🔧 UserProfileRepository: Demo mode detected, returning mock profile');
      final profile = CustomerProfile(
        uid: user.uid,
        email: user.email,
        displayName: user.displayName ?? 'Demo User',
        phoneNumber: user.phoneNumber ?? '+1234567890',
        photoUrl: user.photoUrl,
        addresses: [
          SavedAddress(
            id: 'demo-address-1',
            label: 'Home',
            line1: '123 Main Street',
            line2: 'Apt 4B',
            city: 'Mountain View',
            state: 'California',
            postalCode: '94043',
            country: 'United States',
            isDefault: true,
          ),
        ],
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
      debugPrint('🔧 Returning profile: uid=${profile.uid}, name=${profile.displayName}');
      return profile;
    }

    debugPrint('🔧 UserProfileRepository: Real mode, connecting to Firestore');
    debugPrint('🔍 UserProfileRepository: Fetching profile for user: ${user.uid}');
    final DocumentReference<Map<String, dynamic>> docRef = _collection.doc(user.uid);
    final DocumentSnapshot<Map<String, dynamic>> snapshot = await docRef.get();
    if (snapshot.exists) {
      debugPrint('✅ UserProfileRepository: Found existing profile in users collection');
      final profile = CustomerProfile.fromFirestore(snapshot);
      debugPrint('📦 Customer: ${profile.displayName} (${profile.email})');
      return profile;
    }

    debugPrint('⚠️ UserProfileRepository: No profile found, creating new one');
    final CustomerProfile profile = CustomerProfile.fromAuthUser(user);
    await docRef.set(profile.toFirestore());
    return profile;
  }

  /// Listens for real-time updates to the customer's profile document.
  Stream<CustomerProfile?> watchProfile(AppUser user) {
    if (kDemoMode) {
      return Stream<CustomerProfile?>.value(
        CustomerProfile(
          uid: user.uid,
          email: user.email,
          displayName: user.displayName ?? 'Demo User',
          phoneNumber: user.phoneNumber ?? '+1234567890',
          photoUrl: user.photoUrl,
          addresses: const <SavedAddress>[],
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        ),
      );
    }

    final DocumentReference<Map<String, dynamic>> docRef = _collection.doc(user.uid);

    return docRef.snapshots().map((DocumentSnapshot<Map<String, dynamic>> snapshot) {
      if (!snapshot.exists) {
        return CustomerProfile.fromAuthUser(user);
      }
      return CustomerProfile.fromFirestore(snapshot);
    });
  }

  Future<CustomerProfile?> fetchProfile(String uid) async {
    // DEMO MODE: Return null, use ensureUserProfile instead
    if (kDemoMode) {
      return null;
    }

    final DocumentSnapshot<Map<String, dynamic>> snapshot = await _collection.doc(uid).get();
    if (!snapshot.exists) {
      return null;
    }
    return CustomerProfile.fromFirestore(snapshot);
  }

  Future<CustomerProfile> updateProfile(
    String uid, {
    String? displayName,
    String? phoneNumber,
    String? photoUrl,
  }) async {
    // DEMO MODE: Return mock profile with updates
    if (kDemoMode) {
      return CustomerProfile(
        uid: uid,
        email: 'demo@homigo.com',
        displayName: displayName ?? 'Demo User',
        phoneNumber: phoneNumber ?? '+1234567890',
        photoUrl: photoUrl,
        addresses: const [],
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
    }

    final Map<String, dynamic> updates = <String, dynamic>{
      if (displayName != null) 'displayName': displayName,
      if (phoneNumber != null) 'phoneNumber': phoneNumber,
      if (photoUrl != null) 'photoUrl': photoUrl,
      'updatedAt': FieldValue.serverTimestamp(),
    };

    await _collection.doc(uid).set(updates, SetOptions(merge: true));
    final DocumentSnapshot<Map<String, dynamic>> snapshot = await _collection.doc(uid).get();
    return CustomerProfile.fromFirestore(snapshot);
  }

  /// Updates the complete profile with all fields
  Future<CustomerProfile> updateFullProfile(
    String uid,
    CustomerProfile profile,
  ) async {
    // DEMO MODE: Return the provided profile
    if (kDemoMode) {
      return profile.copyWith(updatedAt: DateTime.now());
    }

    // Convert profile to Firestore map and merge
    final Map<String, dynamic> data = profile.toFirestore();
    data['updatedAt'] = FieldValue.serverTimestamp();

    await _collection.doc(uid).set(data, SetOptions(merge: true));
    final DocumentSnapshot<Map<String, dynamic>> snapshot = await _collection.doc(uid).get();
    return CustomerProfile.fromFirestore(snapshot);
  }

  Future<CustomerProfile> upsertAddress(
    String uid,
    SavedAddress address,
  ) async {
    // DEMO MODE: Return mock profile with the address
    if (kDemoMode) {
      return CustomerProfile(
        uid: uid,
        email: 'demo@homigo.com',
        displayName: 'Demo User',
        phoneNumber: '+1234567890',
        photoUrl: null,
        addresses: [address],
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
    }

    final CustomerProfile? profile = await fetchProfile(uid);
    if (profile == null) {
      throw Exception('Profile not found for uid $uid');
    }

    List<SavedAddress> updatedAddresses = List<SavedAddress>.from(profile.addresses);
    final int index = updatedAddresses.indexWhere((SavedAddress a) => a.id == address.id);

    if (index >= 0) {
      updatedAddresses[index] = address;
    } else {
      updatedAddresses.add(address);
    }

    final bool wantsDefault = address.isDefault || updatedAddresses.length == 1;
    updatedAddresses = _normalizeDefault(
      updatedAddresses,
      preferredDefaultId: wantsDefault ? address.id : null,
    );

    final Map<String, dynamic> updates = <String, dynamic>{
      'savedAddresses': SavedAddress.listToRaw(updatedAddresses),
      'updatedAt': FieldValue.serverTimestamp(),
    };

    await _collection.doc(uid).set(updates, SetOptions(merge: true));
    final DocumentSnapshot<Map<String, dynamic>> snapshot = await _collection.doc(uid).get();
    return CustomerProfile.fromFirestore(snapshot);
  }

  Future<CustomerProfile> deleteAddress(String uid, String addressId) async {
    // DEMO MODE: Return mock profile without the address
    if (kDemoMode) {
      return CustomerProfile(
        uid: uid,
        email: 'demo@homigo.com',
        displayName: 'Demo User',
        phoneNumber: '+1234567890',
        photoUrl: null,
        addresses: const [],
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
    }

    final CustomerProfile? profile = await fetchProfile(uid);
    if (profile == null) {
      throw Exception('Profile not found for uid $uid');
    }

  List<SavedAddress> updated = profile.addresses
    .where((SavedAddress address) => address.id != addressId)
    .toList();

  updated = _normalizeDefault(updated);

    await _collection.doc(uid).set(<String, dynamic>{
      'savedAddresses': SavedAddress.listToRaw(updated),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    final DocumentSnapshot<Map<String, dynamic>> snapshot = await _collection.doc(uid).get();
    return CustomerProfile.fromFirestore(snapshot);
  }

  Future<CustomerProfile> setDefaultAddress(String uid, String addressId) async {
    // DEMO MODE: Return mock profile with default address
    if (kDemoMode) {
      return CustomerProfile(
        uid: uid,
        email: 'demo@homigo.com',
        displayName: 'Demo User',
        phoneNumber: '+1234567890',
        photoUrl: null,
        addresses: [
          SavedAddress(
            id: addressId,
            label: 'Home',
            line1: '123 Main Street',
            line2: 'Apt 4B',
            city: 'Mountain View',
            state: 'California',
            postalCode: '94043',
            country: 'United States',
            isDefault: true,
          ),
        ],
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
    }

    final CustomerProfile? profile = await fetchProfile(uid);
    if (profile == null) {
      throw Exception('Profile not found for uid $uid');
    }

    final List<SavedAddress> updated = _normalizeDefault(
      profile.addresses,
      preferredDefaultId: addressId,
    );

    await _collection.doc(uid).set(<String, dynamic>{
      'savedAddresses': SavedAddress.listToRaw(updated),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    final DocumentSnapshot<Map<String, dynamic>> snapshot = await _collection.doc(uid).get();
    return CustomerProfile.fromFirestore(snapshot);
  }
}

List<SavedAddress> _normalizeDefault(
  List<SavedAddress> addresses, {
  String? preferredDefaultId,
}) {
  if (addresses.isEmpty) {
    return addresses;
  }

  String? defaultId = preferredDefaultId;
  if (defaultId == null) {
    for (final SavedAddress address in addresses) {
      if (address.isDefault) {
        defaultId = address.id;
        break;
      }
    }
  }

  defaultId ??= addresses.first.id;

  return addresses
      .map((SavedAddress address) => address.copyWith(isDefault: address.id == defaultId))
      .toList();
}

/// Provider for [UserProfileRepository].
final userProfileRepositoryProvider = Provider<UserProfileRepository>((Ref ref) {
  return UserProfileRepository();
});
