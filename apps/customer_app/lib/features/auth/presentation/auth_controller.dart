import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/services/push_notification_service.dart';
import '../../profile/data/credential_lock_service.dart';

import '../domain/app_user.dart';
import 'auth_providers.dart';
import '../../profile/data/user_profile_repository.dart';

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


    state = const AuthState.loading();
    
    final authRepository = ref.read(authRepositoryProvider);
    final profileRepository = ref.read(userProfileRepositoryProvider);
    final lockService = ref.read(credentialLockServiceProvider);

    await lockService.assertNotLocked(value: email, type: CredentialLockType.email);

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

  /// Update email with password reauthentication, then refresh state
  Future<void> updateEmailWithPassword({
    required String newEmail,
    required String password,
  }) async {
    final authRepository = ref.read(authRepositoryProvider);
    final profileRepository = ref.read(userProfileRepositoryProvider);

    final current = ref.read(currentUserProvider);
    if (current == null) {
      state = const AuthState.error('No authenticated user');
      return;
    }

    state = const AuthState.loading();
    try {
      await authRepository.updateEmailWithPassword(
        newEmail: newEmail,
        password: password,
      );

      // Reload current user to reflect new email
      final refreshed = authRepository.getCurrentUser();
      if (refreshed != null) {
        await profileRepository.updateProfile(refreshed.uid, email: newEmail);
        state = AuthState.authenticated(refreshed);
      } else {
        state = const AuthState.unauthenticated();
      }
    } catch (e) {
      state = AuthState.error(e.toString());
    }
  }


}