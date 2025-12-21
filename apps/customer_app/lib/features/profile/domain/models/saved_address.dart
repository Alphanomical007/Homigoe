/// Value object describing a saved address for the customer profile.
class SavedAddress {
  const SavedAddress({
    required this.id,
    this.receiverName,
    required this.label,
    required this.line1,
    this.line2,
    required this.city,
    required this.state,
    required this.postalCode,
    required this.country,
    this.isDefault = false,
    this.latitude,
    this.longitude,
    this.geohash,
    this.formattedAddress,
  });

  final String id;
  final String? receiverName;
  final String label;
  final String line1;
  final String? line2;
  final String city;
  final String state;
  final String postalCode;
  final String country;
  final bool isDefault;
  final double? latitude;
  final double? longitude;
  final String? geohash;
  final String? formattedAddress;

  SavedAddress copyWith({
    String? id,
    String? receiverName,
    String? label,
    String? line1,
    String? line2,
    String? city,
    String? state,
    String? postalCode,
    String? country,
    bool? isDefault,
    double? latitude,
    double? longitude,
    String? geohash,
    String? formattedAddress,
  }) {
    return SavedAddress(
      id: id ?? this.id,
      receiverName: receiverName ?? this.receiverName,
      label: label ?? this.label,
      line1: line1 ?? this.line1,
      line2: line2 ?? this.line2,
      city: city ?? this.city,
      state: state ?? this.state,
      postalCode: postalCode ?? this.postalCode,
      country: country ?? this.country,
      isDefault: isDefault ?? this.isDefault,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      geohash: geohash ?? this.geohash,
      formattedAddress: formattedAddress ?? this.formattedAddress,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'receiverName': receiverName,
      'label': label,
      'line1': line1,
      'line2': line2,
      'city': city,
      'state': state,
      'postalCode': postalCode,
      'country': country,
      'isDefault': isDefault,
      'latitude': latitude,
      'longitude': longitude,
      'geohash': geohash,
      'formattedAddress': formattedAddress,
    };
  }

  factory SavedAddress.fromMap(Map<String, dynamic> map) {
    return SavedAddress(
      id: map['id'] as String? ?? '',
      receiverName: map['receiverName'] as String?,
      label: map['label'] as String? ?? 'Home',
      line1: map['line1'] as String? ?? '',
      line2: map['line2'] as String?,
      city: map['city'] as String? ?? '',
      state: map['state'] as String? ?? '',
      postalCode: map['postalCode'] as String? ?? '',
      country: map['country'] as String? ?? 'India',
      isDefault: map['isDefault'] as bool? ?? false,
      latitude: (map['latitude'] as num?)?.toDouble(),
      longitude: (map['longitude'] as num?)?.toDouble(),
      geohash: map['geohash'] as String?,
      formattedAddress: map['formattedAddress'] as String?,
    );
  }

  static List<SavedAddress> listFromRaw(dynamic raw) {
    if (raw is Iterable) {
      return raw
          .map((dynamic item) => SavedAddress.fromMap(Map<String, dynamic>.from(item as Map)))
          .toList();
    }
    return const <SavedAddress>[];
  }

  static List<Map<String, dynamic>> listToRaw(List<SavedAddress> addresses) {
    return addresses.map((SavedAddress a) => a.toMap()).toList();
  }

  @override
  String toString() {
    return 'SavedAddress(id: $id, receiverName: $receiverName, label: $label, line1: $line1, city: $city, state: $state, postalCode: $postalCode, country: $country, isDefault: $isDefault, latitude: $latitude, longitude: $longitude)';
  }

  @override
  int get hashCode => Object.hash(
        id,
      receiverName,
        label,
        line1,
        line2,
        city,
        state,
        postalCode,
        country,
        isDefault,
        latitude,
        longitude,
        geohash,
        formattedAddress,
      );

  @override
  bool operator ==(Object other) {
    return other is SavedAddress &&
        other.id == id &&
        other.receiverName == receiverName &&
        other.label == label &&
        other.line1 == line1 &&
        other.line2 == line2 &&
        other.city == city &&
        other.state == state &&
        other.postalCode == postalCode &&
        other.country == country &&
        other.isDefault == isDefault &&
        other.latitude == latitude &&
        other.longitude == longitude &&
        other.geohash == geohash &&
        other.formattedAddress == formattedAddress;
  }
}
