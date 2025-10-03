import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../auth/domain/app_user.dart';
import 'saved_address.dart';

/// Customer profile persisted inside Firestore at `/users/{uid}`.
class CustomerProfile {
  CustomerProfile({
    required this.uid,
    required this.email,
    this.displayName,
    this.phoneNumber,
    this.photoUrl,
    required this.createdAt,
    required this.updatedAt,
    List<SavedAddress>? addresses,
  }) : addresses = List<SavedAddress>.unmodifiable(addresses ?? const <SavedAddress>[]);

  final String uid;
  final String email;
  final String? displayName;
  final String? phoneNumber;
  final String? photoUrl;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<SavedAddress> addresses;

  bool get hasDefaultAddress => addresses.any((SavedAddress a) => a.isDefault);

  SavedAddress? get defaultAddress {
    for (final SavedAddress address in addresses) {
      if (address.isDefault) {
        return address;
      }
    }
    if (addresses.isNotEmpty) {
      return addresses.first;
    }
    return null;
  }

  CustomerProfile copyWith({
    String? uid,
    String? email,
    String? displayName,
    String? phoneNumber,
    String? photoUrl,
    DateTime? createdAt,
    DateTime? updatedAt,
    List<SavedAddress>? addresses,
  }) {
    return CustomerProfile(
      uid: uid ?? this.uid,
      email: email ?? this.email,
      displayName: displayName ?? this.displayName,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      photoUrl: photoUrl ?? this.photoUrl,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      addresses: addresses ?? this.addresses,
    );
  }

  Map<String, dynamic> toFirestore() {
    return <String, dynamic>{
      'email': email,
      'displayName': displayName,
      'phoneNumber': phoneNumber,
      'photoUrl': photoUrl,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
      'savedAddresses': SavedAddress.listToRaw(addresses),
    };
  }

  factory CustomerProfile.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? <String, dynamic>{};
    return CustomerProfile(
      uid: doc.id,
      email: data['email'] as String? ?? '',
      displayName: data['displayName'] as String?,
      phoneNumber: data['phoneNumber'] as String?,
      photoUrl: data['photoUrl'] as String?,
      createdAt: _parseTimestamp(data['createdAt']) ?? DateTime.now(),
      updatedAt: _parseTimestamp(data['updatedAt']) ?? DateTime.now(),
      addresses: SavedAddress.listFromRaw(data['savedAddresses']),
    );
  }

  static DateTime? _parseTimestamp(dynamic value) {
    if (value is Timestamp) {
      return value.toDate();
    }
    if (value is DateTime) {
      return value;
    }
    if (value is num) {
      return DateTime.fromMillisecondsSinceEpoch(value.toInt());
    }
    if (value is String) {
      return DateTime.tryParse(value);
    }
    return null;
  }

  /// Creates a new profile instance from an authenticated user.
  factory CustomerProfile.fromAuthUser(AppUser user) {
    final now = DateTime.now();
    return CustomerProfile(
      uid: user.uid,
      email: user.email,
      displayName: user.displayName,
      phoneNumber: user.phoneNumber,
      photoUrl: user.photoUrl,
      createdAt: now,
      updatedAt: now,
      addresses: const <SavedAddress>[],
    );
  }
}
