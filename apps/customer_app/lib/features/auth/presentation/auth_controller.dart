import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../domain/app_user.dart';
import 'auth_providers.dart';

part 'auth_controller.g.dart';

/// Controller for authentication operations
@riverpod
class AuthController extends _$AuthController {
  @override
  AuthState build() {
    // Listen to auth state changes
    ref.listen(authStateChangesProvider, (previous, next) {
      if (next.hasValue) {
        final user = next.value;
        if (user != null) {
          state = AuthState.authenticated(user);
        } else {
          state = const AuthState.unauthenticated();
        }
      }
    });

    // Initialize with current user state
    final currentUser = ref.read(currentUserProvider);
    if (currentUser != null) {
      return AuthState.authenticated(currentUser);
    } else {
      return const AuthState.unauthenticated();
    }
  }

  /// Sign in with email and password
  Future<void> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    state = const AuthState.loading();
    
    final authRepository = ref.read(authRepositoryProvider);
    final result = await authRepository.signInWithEmailAndPassword(
      email: email,
      password: password,
    );

    result.when(
      success: (user) => state = AuthState.authenticated(user),
      failure: (message) => state = AuthState.error(message),
    );
  }

  /// Register with email and password
  Future<void> registerWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    state = const AuthState.loading();
    
    final authRepository = ref.read(authRepositoryProvider);
    final result = await authRepository.registerWithEmailAndPassword(
      email: email,
      password: password,
    );

    result.when(
      success: (user) => state = AuthState.authenticated(user),
      failure: (message) => state = AuthState.error(message),
    );
  }

  /// Sign in with Google
  Future<void> signInWithGoogle() async {
    state = const AuthState.loading();
    
    final authRepository = ref.read(authRepositoryProvider);
    final result = await authRepository.signInWithGoogle();

    result.when(
      success: (user) => state = AuthState.authenticated(user),
      failure: (message) => state = AuthState.error(message),
    );
  }

  /// Sign out
  Future<void> signOut() async {
    final authRepository = ref.read(authRepositoryProvider);
    await authRepository.signOut();
    state = const AuthState.unauthenticated();
  }

  /// Send password reset email
  Future<void> sendPasswordResetEmail(String email) async {
    try {
      final authRepository = ref.read(authRepositoryProvider);
      await authRepository.sendPasswordResetEmail(email);
    } catch (e) {
      state = AuthState.error(e.toString());
    }
  }

  /// Clear error state
  void clearError() {
    state.whenOrNull(
      error: (message) {
        final currentUser = ref.read(currentUserProvider);
        if (currentUser != null) {
          state = AuthState.authenticated(currentUser);
        } else {
          state = const AuthState.unauthenticated();
        }
      },
    );
  }
}