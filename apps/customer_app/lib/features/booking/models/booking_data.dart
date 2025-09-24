/// Data model for the booking flow
class BookingData {
  final String serviceName;
  final String serviceDescription;
  final double servicePrice;
  
  DateTime? selectedDate;
  String? selectedTimeSlot;
  String? selectedAddress;
  String? addressDetails;
  double? latitude;
  double? longitude;
  String? instructions;

  BookingData({
    required this.serviceName,
    required this.serviceDescription,
    required this.servicePrice,
    this.selectedDate,
    this.selectedTimeSlot,
    this.selectedAddress,
    this.addressDetails,
    this.latitude,
    this.longitude,
    this.instructions,
  });

  /// Create a copy of this booking data with updated values
  BookingData copyWith({
    String? serviceName,
    String? serviceDescription,
    double? servicePrice,
    DateTime? selectedDate,
    String? selectedTimeSlot,
    String? selectedAddress,
    String? addressDetails,
    double? latitude,
    double? longitude,
    String? instructions,
  }) {
    return BookingData(
      serviceName: serviceName ?? this.serviceName,
      serviceDescription: serviceDescription ?? this.serviceDescription,
      servicePrice: servicePrice ?? this.servicePrice,
      selectedDate: selectedDate ?? this.selectedDate,
      selectedTimeSlot: selectedTimeSlot ?? this.selectedTimeSlot,
      selectedAddress: selectedAddress ?? this.selectedAddress,
      addressDetails: addressDetails ?? this.addressDetails,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      instructions: instructions ?? this.instructions,
    );
  }

  /// Check if the booking data is valid for submission
  bool get isValid {
    return selectedDate != null &&
           selectedTimeSlot != null &&
           selectedAddress != null &&
           selectedAddress!.isNotEmpty;
  }

  /// Get the total price including any additional fees
  double get totalPrice {
    // For now, just return the base service price
    // In future, you can add service fees, taxes, etc.
    return servicePrice;
  }

  /// Format the selected date for display
  String get formattedDate {
    if (selectedDate == null) return '';
    
    final months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    
    final day = selectedDate!.day;
    final month = months[selectedDate!.month - 1];
    final year = selectedDate!.year;
    
    return '$day $month $year';
  }

  /// Format the selected time slot for display
  String get formattedTimeSlot {
    return selectedTimeSlot ?? '';
  }

  @override
  String toString() {
    return 'BookingData{'
        'serviceName: $serviceName, '
        'selectedDate: $selectedDate, '
        'selectedTimeSlot: $selectedTimeSlot, '
        'selectedAddress: $selectedAddress, '
        'totalPrice: $totalPrice'
        '}';
  }
}