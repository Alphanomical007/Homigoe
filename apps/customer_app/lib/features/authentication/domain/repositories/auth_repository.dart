import '../entities/user.dart';

/// Repository interface for authentication operations
abstract class AuthRepository {
  /// Login with email and password
  Future<User> login({
    required String email,
    required String password,
  });

  /// Register a new user
  Future<User> register({
    required String email,
    required String password,
    required String name,
    String? phoneNumber,
  });

  /// Logout current user
  Future<void> logout();

  /// Get current user
  Future<User?> getCurrentUser();

  /// Check if user is authenticated
  Future<bool> isAuthenticated();

  /// Refresh authentication token
  Future<void> refreshToken();

  /// Send password reset email
  Future<void> forgotPassword({required String email});

  /// Update user profile
  Future<User> updateProfile({
    required String userId,
    String? name,
    String? phoneNumber,
    String? profileImage,
  });

  /// Verify user account
  Future<void> verifyAccount({
    required String userId,
    required String verificationCode,
  });

  /// Resend verification code
  Future<void> resendVerificationCode({required String email});
}