import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../data/firebase_auth_repository.dart';

import '../domain/auth_repository.dart';
import '../domain/app_user.dart';

part 'auth_providers.g.dart';

const _webGoogleSignInClientId = String.fromEnvironment(
  'GOOGLE_SIGN_IN_WEB_CLIENT_ID',
);

/// Provider for Firebase Auth instance
@riverpod
FirebaseAuth firebaseAuth(Ref ref) {
  return FirebaseAuth.instance;
}

/// Provider for Google Sign In instance
@riverpod
GoogleSignIn googleSignIn(Ref ref) {
  if (kIsWeb) {
    final configuredClientId = _webGoogleSignInClientId.trim();
    return GoogleSignIn(
      clientId: configuredClientId.isNotEmpty
          ? configuredClientId
          // Avoid google_sign_in_web asserting during initialization.
          // If this value isn't configured, Google sign-in will fail when used,
          // but the app can still run (email/password auth, browsing, etc.).
          : '__MISSING_GOOGLE_SIGN_IN_WEB_CLIENT_ID__',
    );
  }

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

/// Stream of auth state changes
@riverpod
Stream<AppUser?> authStateChanges(Ref ref) {
  final authRepository = ref.watch(authRepositoryProvider);
  return authRepository.authStateChanges();
}