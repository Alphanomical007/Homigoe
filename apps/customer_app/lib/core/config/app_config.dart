/// Environment configuration for API keys and secrets
/// 
/// IMPORTANT: Never commit actual API keys to version control
/// Use environment variables or secure key management in production
class AppConfig {
  // Environment type
  static const String environment = String.fromEnvironment(
    'ENVIRONMENT',
    defaultValue: 'development',
  );

  static bool get isDevelopment => environment == 'development';
  static bool get isProduction => environment == 'production';
  static bool get isStaging => environment == 'staging';

  // Razorpay API Keys
  // TODO: Replace with actual keys from environment variables in production
  // Run: flutter run --dart-define=RAZORPAY_KEY_ID=your_key_id
  static const String razorpayKeyId = String.fromEnvironment(
    'RAZORPAY_KEY_ID',
    defaultValue: 'rzp_test_XXXXXXXXXXXXXXXX', // Test key for development
  );

  static const String razorpayKeySecret = String.fromEnvironment(
    'RAZORPAY_KEY_SECRET',
    defaultValue: '', // Never set default for secrets
  );

  // Google Maps API Key
  static const String googleMapsApiKey = String.fromEnvironment(
    'GOOGLE_MAPS_API_KEY',
    defaultValue: '', // Set in android/app/src/main/AndroidManifest.xml
  );

  // API Base URLs
  static String get apiBaseUrl {
    switch (environment) {
      case 'production':
        return 'https://api.homigoe.com';
      case 'staging':
        return 'https://staging-api.homigoe.com';
      default:
        return 'http://localhost:5001'; // Local emulator
    }
  }

  // Firebase configuration
  static bool get useFirebaseEmulator => isDevelopment;

  // Feature flags
  static bool get enableCrashlytics => isProduction || isStaging;
  static bool get enablePerformanceMonitoring => isProduction || isStaging;
  static bool get enableAnalytics => isProduction || isStaging;

  // App configuration
  static const String appName = 'Homigoe';
  static const String appVersion = '1.0.0';
  static const String supportEmail = 'support@homigoe.com';
  static const String privacyPolicyUrl = 'https://homigoe.com/privacy';
  static const String termsOfServiceUrl = 'https://homigoe.com/terms';

  // Payment configuration
  static const int minWalletBalance = 0;
  static const int maxWalletBalance = 50000; // 50,000 INR
  static const int minRechargeAmount = 100;
  static const int maxRechargeAmount = 10000;

  // Booking configuration
  static const int maxAdvanceBookingDays = 30;
  static const int minBookingLeadTimeMinutes = 60;
  static const int cancellationWindowHours = 24;

  // Image upload limits
  static const int maxImageSizeKB = 5120; // 5MB
  static const int compressedImageQuality = 85;
  static const int maxImageWidth = 1920;
  static const int maxImageHeight = 1920;

  // Validation
  static void validateConfiguration() {
    if (isProduction) {
      assert(
        razorpayKeyId.startsWith('rzp_live_'),
        'Production must use live Razorpay key',
      );
      assert(
        razorpayKeySecret.isNotEmpty,
        'Razorpay secret must be set in production',
      );
    }
  }
}
