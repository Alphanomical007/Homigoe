import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../../main.dart' show kDemoMode;
import '../domain/auth_repository.dart';
import '../domain/app_user.dart';

/// Firebase implementation of the AuthRepository
class FirebaseAuthRepository implements AuthRepository {
  final FirebaseAuth _firebaseAuth;
  final GoogleSignIn _googleSignIn;

  FirebaseAuthRepository({
    FirebaseAuth? firebaseAuth,
    GoogleSignIn? googleSignIn,
  })  : _firebaseAuth = firebaseAuth ?? FirebaseAuth.instance,
        _googleSignIn = googleSignIn ?? GoogleSignIn();

  @override
  Future<AuthResult> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _firebaseAuth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (credential.user != null) {
        final user = _mapFirebaseUserToAppUser(credential.user!);
        return AuthResult.success(user);
      } else {
        return const AuthResult.failure('Sign in failed');
      }
    } on FirebaseAuthException catch (e, stackTrace) {
      debugPrint(
        'FirebaseAuthRepository.signInWithEmailAndPassword failed: '
        '${e.code} -> ${e.message}',
      );
      debugPrint('$stackTrace');
      return AuthResult.failure(_mapFirebaseErrorToMessage(e.code));
    } catch (e) {
      return AuthResult.failure('An unexpected error occurred: ${e.toString()}');
    }
  }

  @override
  Future<AuthResult> registerWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _firebaseAuth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (credential.user != null) {
        // Send email verification
        await credential.user!.sendEmailVerification();
        
        final user = _mapFirebaseUserToAppUser(credential.user!);
        return AuthResult.success(user);
      } else {
        return const AuthResult.failure('Account creation failed');
      }
    } on FirebaseAuthException catch (e, stackTrace) {
      debugPrint(
        'FirebaseAuthRepository.registerWithEmailAndPassword failed: '
        '${e.code} -> ${e.message}',
      );
      debugPrint('$stackTrace');
      return AuthResult.failure(_mapFirebaseErrorToMessage(e.code));
    } catch (e) {
      return AuthResult.failure('An unexpected error occurred: ${e.toString()}');
    }
  }

  @override
  Future<AuthResult> signInWithGoogle() async {
    try {
      // Trigger the authentication flow
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();

      if (googleUser == null) {
        // User canceled the sign-in
        return const AuthResult.failure('Google sign in was canceled');
      }

      // Obtain the auth details from the request
      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;

      // Create a new credential
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      // Sign in to Firebase with the Google credentials
      final userCredential = await _firebaseAuth.signInWithCredential(credential);

      if (userCredential.user != null) {
        final user = _mapFirebaseUserToAppUser(userCredential.user!);
        return AuthResult.success(user);
      } else {
        return const AuthResult.failure('Google sign in failed');
      }
    } on FirebaseAuthException catch (e, stackTrace) {
      debugPrint(
        'FirebaseAuthRepository.signInWithGoogle failed: '
        '${e.code} -> ${e.message}',
      );
      debugPrint('$stackTrace');
      return AuthResult.failure(_mapFirebaseErrorToMessage(e.code));
    } catch (e) {
      return AuthResult.failure('Google sign in failed: ${e.toString()}');
    }
  }

  @override
  Future<void> signOut() async {
    await Future.wait([
      _firebaseAuth.signOut(),
      _googleSignIn.signOut(),
    ]);
  }

  @override
  AppUser? getCurrentUser() {
    // DEMO MODE: Return a mock demo user
    if (kDemoMode) {
      debugPrint('🔐 Auth Repository: Demo mode detected, returning demo user');
      return const AppUser(
        uid: 'demo-user-123',
        email: 'demo@homigo.com',
        displayName: 'Demo User',
        phoneNumber: '+1234567890',
        isEmailVerified: true,
      );
    }

    final user = _firebaseAuth.currentUser;
    if (user != null) {
      return _mapFirebaseUserToAppUser(user);
    }
    return null;
  }

  @override
  Stream<AppUser?> authStateChanges() {
    // DEMO MODE: Return a stream with the demo user
    if (kDemoMode) {
      debugPrint('🔐 Auth Repository: Demo mode authStateChanges returning demo user stream');
      return Stream.value(const AppUser(
        uid: 'demo-user-123',
        email: 'demo@homigo.com',
        displayName: 'Demo User',
        phoneNumber: '+1234567890',
        isEmailVerified: true,
      ));
    }

    return _firebaseAuth.authStateChanges().map((user) {
      if (user != null) {
        return _mapFirebaseUserToAppUser(user);
      }
      return null;
    });
  }

  @override
  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _firebaseAuth.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (e, stackTrace) {
      debugPrint(
        'FirebaseAuthRepository.sendPasswordResetEmail failed: '
        '${e.code} -> ${e.message}',
      );
      debugPrint('$stackTrace');
      throw Exception(_mapFirebaseErrorToMessage(e.code));
    }
  }

  @override
  bool get isSignedIn {
    // DEMO MODE: Always return true (user is signed in as demo user)
    if (kDemoMode) {
      return true;
    }
    return _firebaseAuth.currentUser != null;
  }

  /// Maps Firebase User to AppUser
  AppUser _mapFirebaseUserToAppUser(User firebaseUser) {
    return AppUser(
      uid: firebaseUser.uid,
      email: firebaseUser.email ?? '',
      displayName: firebaseUser.displayName,
      photoUrl: firebaseUser.photoURL,
      phoneNumber: firebaseUser.phoneNumber,
      isEmailVerified: firebaseUser.emailVerified,
      createdAt: firebaseUser.metadata.creationTime,
      lastSignInAt: firebaseUser.metadata.lastSignInTime,
    );
  }

  /// Maps Firebase error codes to user-friendly messages
  String _mapFirebaseErrorToMessage(String errorCode) {
    switch (errorCode) {
      case 'user-not-found':
        return 'No account found with this email address.';
      case 'wrong-password':
        return 'The password you entered is incorrect.';
      case 'email-already-in-use':
        return 'An account already exists with this email address.';
      case 'weak-password':
        return 'Please choose a stronger password with at least 6 characters.';
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'user-disabled':
        return 'This account has been disabled. Please contact support.';
      case 'too-many-requests':
        return 'Too many failed attempts. Please try again later.';
      case 'operation-not-allowed':
        return 'This sign-in method is not enabled. Please contact support.';
      case 'invalid-credential':
        return 'The credentials provided are invalid or expired.';
      case 'account-exists-with-different-credential':
        return 'An account already exists with a different sign-in method.';
      case 'requires-recent-login':
        return 'Please sign in again to complete this action.';
      case 'network-request-failed':
        return 'Network error. Please check your connection and try again.';
      default:
        return 'An error occurred during authentication. Please try again.';
    }
  }
}