import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../domain/auth_repository.dart';
import '../domain/provider_user.dart';

class FirebaseAuthRepository implements AuthRepository {
  FirebaseAuthRepository({FirebaseAuth? auth}) : _auth = auth ?? FirebaseAuth.instance;

  final FirebaseAuth _auth;

  @override
  Stream<ProviderUser?> authStateChanges() {
    return _auth.authStateChanges().map((User? user) {
      if (user == null) {
        return null;
      }
      return _mapUser(user);
    });
  }

  @override
  ProviderUser? getCurrentUser() {
    final User? user = _auth.currentUser;
    return user == null ? null : _mapUser(user);
  }

  @override
  Future<void> signOut() async {
    await _auth.signOut();
  }

  @override
  Future<AuthResult> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    try {
      final UserCredential credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      final User? user = credential.user;
      if (user == null) {
        return const AuthResult.failure('Sign in failed. Please try again.');
      }
      return AuthResult.success(_mapUser(user));
    } on FirebaseAuthException catch (error, stackTrace) {
      debugPrint(
        'Provider FirebaseAuthRepository.signInWithEmailAndPassword failed: '
        '${error.code} -> ${error.message}',
      );
      debugPrint('$stackTrace');
      return AuthResult.failure(_mapAuthError(error.code));
    } catch (error) {
      return AuthResult.failure('An unexpected error occurred: $error');
    }
  }

  @override
  Future<AuthResult> registerWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    try {
      final UserCredential credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      final User? user = credential.user;
      if (user == null) {
        return const AuthResult.failure('Account creation failed.');
      }
      await user.sendEmailVerification();
      return AuthResult.success(_mapUser(user));
    } on FirebaseAuthException catch (error, stackTrace) {
      debugPrint(
        'Provider FirebaseAuthRepository.registerWithEmailAndPassword failed: '
        '${error.code} -> ${error.message}',
      );
      debugPrint('$stackTrace');
      return AuthResult.failure(_mapAuthError(error.code));
    } catch (error) {
      return AuthResult.failure('An unexpected error occurred: $error');
    }
  }

  @override
  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (error, stackTrace) {
      debugPrint(
        'Provider FirebaseAuthRepository.sendPasswordResetEmail failed: '
        '${error.code} -> ${error.message}',
      );
      debugPrint('$stackTrace');
      throw Exception(_mapAuthError(error.code));
    }
  }

  ProviderUser _mapUser(User user) {
    return ProviderUser(
      uid: user.uid,
      email: user.email ?? '',
      displayName: user.displayName,
      photoUrl: user.photoURL,
      phoneNumber: user.phoneNumber,
      isEmailVerified: user.emailVerified,
      createdAt: user.metadata.creationTime,
      lastSignInAt: user.metadata.lastSignInTime,
    );
  }

  String _mapAuthError(String code) {
    switch (code) {
      case 'user-not-found':
        return 'No account found for that email.';
      case 'wrong-password':
        return 'Incorrect password. Please try again.';
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'user-disabled':
        return 'This account has been disabled. Contact support.';
      case 'email-already-in-use':
        return 'An account already exists with that email address.';
      case 'weak-password':
        return 'Choose a stronger password with at least 6 characters.';
      case 'operation-not-allowed':
        return 'Email/password sign in is not enabled.';
      case 'too-many-requests':
        return 'Too many attempts. Please try again later.';
      default:
        return 'Authentication failed. Please try again.';
    }
  }
}
