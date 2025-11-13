import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/services/push_notification_service.dart';
import '../../../main.dart' show kUseMockAuth;
import '../domain/app_user.dart';
import '../data/mock_session_manager.dart';
import 'auth_providers.dart';
import '../../profile/data/user_profile_repository.dart';

part 'auth_controller.g.dart';

/// Controller for authentication operations
@riverpod
class AuthController extends _$AuthController {
  MockSessionManager? _mockSession;

  @override
  AuthState build() {
    if (kUseMockAuth) {
      _mockSession = ref.read(mockSessionManagerProvider);
      _initializeMockSession();
      return const AuthState.unauthenticated();
    }

    // Listen to auth state changes
    ref.listen(authStateChangesProvider, (previous, next) {
      if (next.hasValue) {
        final user = next.value;
        if (user != null) {
          ref.read(pushNotificationServiceProvider).syncUserToken(user.uid);
          state = AuthState.authenticated(user);
        } else {
          final previousUser = previous?.value;
          if (previousUser != null) {
            ref
                .read(pushNotificationServiceProvider)
                .removeUserToken(previousUser.uid);
          }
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
    if (kUseMockAuth) {
      state = const AuthState.loading();
      final result = await _mockSession!.signIn(email: email, password: password);
      await result.when(
        success: (user) async {
          state = AuthState.authenticated(user);
        },
        failure: (message) async {
          state = AuthState.error(message);
        },
      );
      return;
    }

    state = const AuthState.loading();
    
    final authRepository = ref.read(authRepositoryProvider);
    final profileRepository = ref.read(userProfileRepositoryProvider);

    final result = await authRepository.signInWithEmailAndPassword(
      email: email,
      password: password,
    );

    await result.when(
      success: (user) async {
        await profileRepository.ensureUserProfile(user);
        await ref.read(pushNotificationServiceProvider).syncUserToken(user.uid);
        state = AuthState.authenticated(user);
      },
      failure: (message) async {
        state = AuthState.error(message);
      },
    );
  }

  /// Register with email and password
  Future<void> registerWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    if (kUseMockAuth) {
      state = const AuthState.loading();
      final result = await _mockSession!.register(email: email, password: password);
      await result.when(
        success: (user) async {
          state = AuthState.authenticated(user);
        },
        failure: (message) async {
          state = AuthState.error(message);
        },
      );
      return;
    }

    state = const AuthState.loading();
    
    final authRepository = ref.read(authRepositoryProvider);
    final profileRepository = ref.read(userProfileRepositoryProvider);

    final result = await authRepository.registerWithEmailAndPassword(
      email: email,
      password: password,
    );

    await result.when(
      success: (user) async {
        await profileRepository.ensureUserProfile(user);
        await ref.read(pushNotificationServiceProvider).syncUserToken(user.uid);
        state = AuthState.authenticated(user);
      },
      failure: (message) async {
        state = AuthState.error(message);
      },
    );
  }

  /// Sign in with Google
  Future<void> signInWithGoogle() async {
    if (kUseMockAuth) {
      state = const AuthState.error('Google sign in is unavailable in mock mode.');
      return;
    }

    state = const AuthState.loading();
    
    final authRepository = ref.read(authRepositoryProvider);
    final profileRepository = ref.read(userProfileRepositoryProvider);

    final result = await authRepository.signInWithGoogle();

    await result.when(
      success: (user) async {
        await profileRepository.ensureUserProfile(user);
        await ref.read(pushNotificationServiceProvider).syncUserToken(user.uid);
        state = AuthState.authenticated(user);
      },
      failure: (message) async {
        state = AuthState.error(message);
      },
    );
  }

  /// Sign out
  Future<void> signOut() async {
    if (kUseMockAuth) {
      await _mockSession!.signOut();
      state = const AuthState.unauthenticated();
      return;
    }

    final authRepository = ref.read(authRepositoryProvider);
    final current = ref.read(currentUserProvider);
    if (current != null) {
      await ref.read(pushNotificationServiceProvider).removeUserToken(current.uid);
    }
    await authRepository.signOut();
    state = const AuthState.unauthenticated();
  }

  /// Send password reset email
  Future<void> sendPasswordResetEmail(String email) async {
    if (kUseMockAuth) {
      state = const AuthState.error('Password reset is disabled in mock mode.');
      return;
    }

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
        if (kUseMockAuth) {
          if (_mockSession?.isAuthenticated ?? false) {
            state = AuthState.authenticated(_mockSession!.currentUser!);
          } else {
            state = const AuthState.unauthenticated();
          }
          return;
        }
        final currentUser = ref.read(currentUserProvider);
        if (currentUser != null) {
          state = AuthState.authenticated(currentUser);
        } else {
          state = const AuthState.unauthenticated();
        }
      },
    );
  }

  Future<void> _initializeMockSession() async {
    await _mockSession!.ensureInitialized();
    final AppUser? cachedUser = _mockSession!.currentUser;
    if (cachedUser != null) {
      state = AuthState.authenticated(cachedUser);
    } else {
      state = const AuthState.unauthenticated();
    }
  }
}