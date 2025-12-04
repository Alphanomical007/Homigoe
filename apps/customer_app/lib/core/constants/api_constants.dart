/// API endpoints and configuration for the Customer App
class ApiConstants {
  // Base URLs
  static const String baseUrl = 'https://api.homigoe.com';
  static const String apiVersion = 'v1';
  static const String apiBaseUrl = '$baseUrl/api/$apiVersion';
  
  // Authentication Endpoints
  static const String loginEndpoint = '$apiBaseUrl/auth/login';
  static const String registerEndpoint = '$apiBaseUrl/auth/register';
  static const String logoutEndpoint = '$apiBaseUrl/auth/logout';
  static const String refreshTokenEndpoint = '$apiBaseUrl/auth/refresh';
  static const String forgotPasswordEndpoint = '$apiBaseUrl/auth/forgot-password';
  
  // User Endpoints
  static const String profileEndpoint = '$apiBaseUrl/user/profile';
  static const String updateProfileEndpoint = '$apiBaseUrl/user/update';
  
  // Service Endpoints
  static const String servicesEndpoint = '$apiBaseUrl/services';
  static const String searchServicesEndpoint = '$apiBaseUrl/services/search';
  static const String serviceDetailsEndpoint = '$apiBaseUrl/services/details';
  
  // Booking Endpoints
  static const String bookingsEndpoint = '$apiBaseUrl/bookings';
  static const String createBookingEndpoint = '$apiBaseUrl/bookings/create';
  static const String cancelBookingEndpoint = '$apiBaseUrl/bookings/cancel';
  static const String bookingHistoryEndpoint = '$apiBaseUrl/bookings/history';
  
  // Headers
  static const String contentType = 'application/json';
  static const String authorizationHeader = 'Authorization';
  static const String bearerPrefix = 'Bearer ';
  
  // Timeouts
  static const Duration connectTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);
  static const Duration sendTimeout = Duration(seconds: 30);
}