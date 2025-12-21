import '../domain/app_user.dart';

/// Abstract repository interface for authentication operations
abstract class AuthRepository {
  /// Sign in with email and password
  Future<AuthResult> signInWithEmailAndPassword({
    required String email,
    required String password,
  });

  /// Register with email and password
  Future<AuthResult> registerWithEmailAndPassword({
    required String email,
    required String password,
  });

  /// Sign in with Google
  Future<AuthResult> signInWithGoogle();

  /// Sign out
  Future<void> signOut();

  /// Get current user
  AppUser? getCurrentUser();

  /// Stream of authentication state changes
  Stream<AppUser?> authStateChanges();

  /// Send password reset email
  Future<void> sendPasswordResetEmail(String email);

  /// Update email with password re-authentication
  Future<void> updateEmailWithPassword({
    required String newEmail,
    required String password,
  });

  /// Check if user is signed in
  bool get isSignedIn;
}