/// API endpoints and configuration for the Provider App
class ApiConstants {
  // Base URLs
  static const String baseUrl = 'https://api.homigoe.com';
  static const String apiVersion = 'v1';
  static const String apiBaseUrl = '$baseUrl/api/$apiVersion';
  
  // Authentication Endpoints
  static const String loginEndpoint = '$apiBaseUrl/auth/provider/login';
  static const String registerEndpoint = '$apiBaseUrl/auth/provider/register';
  static const String logoutEndpoint = '$apiBaseUrl/auth/logout';
  static const String refreshTokenEndpoint = '$apiBaseUrl/auth/refresh';
  static const String forgotPasswordEndpoint = '$apiBaseUrl/auth/forgot-password';
  
  // Provider Endpoints
  static const String profileEndpoint = '$apiBaseUrl/provider/profile';
  static const String updateProfileEndpoint = '$apiBaseUrl/provider/update';
  static const String verificationEndpoint = '$apiBaseUrl/provider/verify';
  
  // Service Management Endpoints
  static const String servicesEndpoint = '$apiBaseUrl/provider/services';
  static const String createServiceEndpoint = '$apiBaseUrl/provider/services/create';
  static const String updateServiceEndpoint = '$apiBaseUrl/provider/services/update';
  static const String deleteServiceEndpoint = '$apiBaseUrl/provider/services/delete';
  
  // Booking Management Endpoints
  static const String bookingsEndpoint = '$apiBaseUrl/provider/bookings';
  static const String acceptBookingEndpoint = '$apiBaseUrl/provider/bookings/accept';
  static const String rejectBookingEndpoint = '$apiBaseUrl/provider/bookings/reject';
  static const String completeBookingEndpoint = '$apiBaseUrl/provider/bookings/complete';
  
  // Schedule Management Endpoints
  static const String scheduleEndpoint = '$apiBaseUrl/provider/schedule';
  static const String availabilityEndpoint = '$apiBaseUrl/provider/availability';
  
  // Earnings Endpoints
  static const String earningsEndpoint = '$apiBaseUrl/provider/earnings';
  static const String payoutEndpoint = '$apiBaseUrl/provider/payout';
  static const String earningsHistoryEndpoint = '$apiBaseUrl/provider/earnings/history';
  
  // Headers
  static const String contentType = 'application/json';
  static const String authorizationHeader = 'Authorization';
  static const String bearerPrefix = 'Bearer ';
  
  // Timeouts
  static const Duration connectTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);
  static const Duration sendTimeout = Duration(seconds: 30);
}
