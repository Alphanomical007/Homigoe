import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../data/firebase_auth_repository.dart';
import '../data/mock_session_manager.dart';
import '../domain/auth_repository.dart';
import '../domain/app_user.dart';

part 'auth_providers.g.dart';

/// Provider for Firebase Auth instance
@riverpod
FirebaseAuth firebaseAuth(Ref ref) {
  return FirebaseAuth.instance;
}

/// Provider for Google Sign In instance
@riverpod
GoogleSignIn googleSignIn(Ref ref) {
  return GoogleSignIn();
}

/// Provider for the authentication repository
@riverpod
AuthRepository authRepository(Ref ref) {
  // Use Firebase repository for production
  return FirebaseAuthRepository(
    firebaseAuth: ref.watch(firebaseAuthProvider),
    googleSignIn: ref.watch(googleSignInProvider),
  );
}

/// Provider for the local mock session manager (used in demo mode)
final mockSessionManagerProvider = Provider<MockSessionManager>((ref) {
  return MockSessionManager();
});

/// Provider for the current authentication state
@riverpod
Stream<AppUser?> authStateChanges(Ref ref) {
  final authRepository = ref.watch(authRepositoryProvider);
  return authRepository.authStateChanges();
}

/// Provider for the current user
@riverpod
AppUser? currentUser(Ref ref) {
  final authRepository = ref.watch(authRepositoryProvider);
  return authRepository.getCurrentUser();
}

/// Provider for checking if user is signed in
@riverpod
bool isSignedIn(Ref ref) {
  final authRepository = ref.watch(authRepositoryProvider);
  return authRepository.isSignedIn;
}