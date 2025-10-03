import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Global state provider for storing the user's current address
/// 
/// This provider holds the formatted address string obtained from
/// geolocation and geocoding services. It can be accessed and updated
/// from anywhere in the app.
/// 
/// Default value is an empty string until location is fetched.
final currentAddressProvider = StateProvider<String>((ref) => '');

/// Optional: Provider for location error state
/// 
/// Stores any error message that occurs during location fetching.
/// Can be used to display error messages to the user.
final locationErrorProvider = StateProvider<String?>((ref) => null);

/// Optional: Provider for location loading state
/// 
/// Tracks whether location fetching is in progress.
final locationLoadingProvider = StateProvider<bool>((ref) => false);
