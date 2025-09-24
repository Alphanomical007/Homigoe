import '../domain/app_user.dart';
import '../domain/auth_repository.dart';

/// Mock implementation of AuthRepository for testing
class MockAuthRepository implements AuthRepository {
  AppUser? _currentUser;
  
  @override
  Stream<AppUser?> authStateChanges() async* {
    yield _currentUser;
  }
  
  @override
  AppUser? getCurrentUser() => _currentUser;
  
  @override
  bool get isSignedIn => _currentUser != null;
  
  @override
  Future<AuthResult> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    // Simulate network delay
    await Future.delayed(const Duration(seconds: 1));
    
    // Mock successful login
    if (email.isNotEmpty && password.isNotEmpty) {
      _currentUser = AppUser(
        uid: 'mock_uid_123',
        email: email,
        displayName: 'Test User',
        isEmailVerified: true,
        createdAt: DateTime.now(),
        lastSignInAt: DateTime.now(),
      );
      return AuthResult.success(_currentUser!);
    } else {
      return const AuthResult.failure('Invalid email or password');
    }
  }
  
  @override
  Future<AuthResult> registerWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    // Simulate network delay
    await Future.delayed(const Duration(seconds: 1));
    
    // Mock successful registration
    if (email.isNotEmpty && password.isNotEmpty) {
      _currentUser = AppUser(
        uid: 'mock_uid_456',
        email: email,
        displayName: 'New User',
        isEmailVerified: false,
        createdAt: DateTime.now(),
        lastSignInAt: DateTime.now(),
      );
      return AuthResult.success(_currentUser!);
    } else {
      return const AuthResult.failure('Registration failed');
    }
  }
  
  @override
  Future<AuthResult> signInWithGoogle() async {
    // Simulate network delay
    await Future.delayed(const Duration(seconds: 1));
    
    // Mock successful Google sign in
    _currentUser = AppUser(
      uid: 'google_uid_789',
      email: 'user@gmail.com',
      displayName: 'Google User',
      photoUrl: 'https://example.com/avatar.jpg',
      isEmailVerified: true,
      createdAt: DateTime.now(),
      lastSignInAt: DateTime.now(),
    );
    return AuthResult.success(_currentUser!);
  }
  
  @override
  Future<void> signOut() async {
    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 500));
    _currentUser = null;
  }
  
  @override
  Future<void> sendPasswordResetEmail(String email) async {
    // Simulate network delay
    await Future.delayed(const Duration(seconds: 1));
    // Mock password reset - in real implementation this would send an email
  }
}