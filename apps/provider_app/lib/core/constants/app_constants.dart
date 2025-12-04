/// App-wide constants for the Provider App
class AppConstants {
  // App Information
  static const String appName = 'Homigoe Provider';
  static const String appVersion = '1.0.0';
  
  // UI Constants
  static const double defaultPadding = 16.0;
  static const double borderRadius = 8.0;
  static const double iconSize = 24.0;
  
  // Animation Durations
  static const Duration defaultAnimationDuration = Duration(milliseconds: 300);
  static const Duration splashDuration = Duration(seconds: 2);
  
  // Validation Constants
  static const int minPasswordLength = 8;
  static const int maxNameLength = 50;
  
  // Pagination
  static const int defaultPageSize = 20;
  
  // Storage Keys
  static const String userTokenKey = 'user_token';
  static const String userDataKey = 'user_data';
  static const String settingsKey = 'app_settings';
  
  // Service Constants
  static const int maxServicesPerProvider = 10;
  static const int maxServiceImages = 5;
  static const double maxServiceRadius = 50.0; // km
}
