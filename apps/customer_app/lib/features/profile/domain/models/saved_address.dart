/// Value object describing a saved address for the customer profile.
class SavedAddress {
  const SavedAddress({
    required this.id,
    required this.label,
    required this.line1,
    this.line2,
    required this.city,
    required this.state,
    required this.postalCode,
    required this.country,
    this.isDefault = false,
  });

  final String id;
  final String label;
  final String line1;
  final String? line2;
  final String city;
  final String state;
  final String postalCode;
  final String country;
  final bool isDefault;

  SavedAddress copyWith({
    String? id,
    String? label,
    String? line1,
    String? line2,
    String? city,
    String? state,
    String? postalCode,
    String? country,
    bool? isDefault,
  }) {
    return SavedAddress(
      id: id ?? this.id,
      label: label ?? this.label,
      line1: line1 ?? this.line1,
      line2: line2 ?? this.line2,
      city: city ?? this.city,
      state: state ?? this.state,
      postalCode: postalCode ?? this.postalCode,
      country: country ?? this.country,
      isDefault: isDefault ?? this.isDefault,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'label': label,
      'line1': line1,
      'line2': line2,
      'city': city,
      'state': state,
      'postalCode': postalCode,
      'country': country,
      'isDefault': isDefault,
    };
  }

  factory SavedAddress.fromMap(Map<String, dynamic> map) {
    return SavedAddress(
      id: map['id'] as String? ?? '',
      label: map['label'] as String? ?? 'Home',
      line1: map['line1'] as String? ?? '',
      line2: map['line2'] as String?,
      city: map['city'] as String? ?? '',
      state: map['state'] as String? ?? '',
      postalCode: map['postalCode'] as String? ?? '',
      country: map['country'] as String? ?? 'India',
      isDefault: map['isDefault'] as bool? ?? false,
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
    return 'SavedAddress(id: $id, label: $label, line1: $line1, city: $city, state: $state, postalCode: $postalCode, country: $country, isDefault: $isDefault)';
  }

  @override
  int get hashCode => Object.hash(id, label, line1, line2, city, state, postalCode, country, isDefault);

  @override
  bool operator ==(Object other) {
    return other is SavedAddress &&
        other.id == id &&
        other.label == label &&
        other.line1 == line1 &&
        other.line2 == line2 &&
        other.city == city &&
        other.state == state &&
        other.postalCode == postalCode &&
        other.country == country &&
        other.isDefault == isDefault;
  }
}
