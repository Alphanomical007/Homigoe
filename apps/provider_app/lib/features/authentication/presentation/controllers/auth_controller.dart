import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';


import '../../../../shared/notifications/push_notification_service.dart';
import '../../domain/auth_repository.dart';
import '../../domain/provider_user.dart';
import '../../domain/providers/auth_providers.dart';

class AuthController extends StateNotifier<AuthState> {
  AuthController(Ref ref)
      : _repository = ref.read(authRepositoryProvider),
        _firestore = FirebaseFirestore.instance,
        super(const AuthState.initial()) {


    final ProviderUser? current = _repository.getCurrentUser();
    if (current != null) {
      unawaited(_handleAuthenticated(current));
    } else {
      state = const AuthState.unauthenticated();
    }

    _authChangesSubscription = _repository.authStateChanges().listen((ProviderUser? user) {
      if (user != null) {
        unawaited(_handleAuthenticated(user));
      } else {
        _handleSignedOut();
      }
    });
  }

  final AuthRepository _repository;
  final FirebaseFirestore _firestore;
  StreamSubscription<ProviderUser?>? _authChangesSubscription;
  final Set<String> _verifiedProviderIds = <String>{};

  Future<void> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {


    state = const AuthState.loading();
    final AuthResult result = await _repository.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    await result.when(
      success: (user) => _handleAuthenticated(user),
      failure: (message) {
        state = AuthState.error(message);
        return Future<void>.value();
      },
    );
  }

  Future<void> registerWithEmailAndPassword({
    required String email,
    required String password,
  }) async {


    state = const AuthState.loading();
    final AuthResult result = await _repository.registerWithEmailAndPassword(
      email: email,
      password: password,
    );
    await result.when(
      success: (user) => _handleAuthenticated(user),
      failure: (message) {
        state = AuthState.error(message);
        return Future<void>.value();
      },
    );
  }

  Future<void> sendPasswordResetEmail(String email) async {

    try {
      await _repository.sendPasswordResetEmail(email);
    } catch (error) {
      state = AuthState.error(error.toString());
      rethrow;
    }
  }

  Future<void> signOut() async {

    await _repository.signOut();
    _handleSignedOut();
  }

  void clearError() {

    final ProviderUser? current = _repository.getCurrentUser();
    if (current != null) {
      unawaited(_handleAuthenticated(current));
    } else {
      state = const AuthState.unauthenticated();
    }
  }

  Future<void> _handleAuthenticated(ProviderUser user) async {
    final String? guardError = await _verifyProviderAccess(user);
    if (guardError != null) {
      await _repository.signOut();
      PushNotificationService.instance.updateActiveProvider('');
      state = AuthState.error(guardError);
      return;
    }
    PushNotificationService.instance.updateActiveProvider(user.uid);
    state = AuthState.authenticated(user);
  }

  void _handleSignedOut() {
    PushNotificationService.instance.updateActiveProvider('');
    state = const AuthState.unauthenticated();
  }

  @override
  void dispose() {
    _authChangesSubscription?.cancel();
    super.dispose();
  }



  Future<String?> _verifyProviderAccess(ProviderUser user) async {
    final String uid = user.uid;
    if (_verifiedProviderIds.contains(uid)) {
      return null;
    }

    try {
      final DocumentReference<Map<String, dynamic>> userRef =
          _firestore.collection('users').doc(uid);
      final DocumentSnapshot<Map<String, dynamic>> userDoc = await userRef.get();

      // Current provider app data model stores provider profiles in `users/{uid}`.
      // For a brand-new signup, create a minimal doc so onboarding can proceed.
      if (!userDoc.exists) {
        await userRef.set(
          <String, dynamic>{
            'id': uid,
            'uid': uid,
            'email': user.email,
            if (user.displayName != null && user.displayName!.trim().isNotEmpty)
              'name': user.displayName!.trim(),
            if (user.phoneNumber != null && user.phoneNumber!.trim().isNotEmpty)
              'phone': user.phoneNumber!.trim(),
            'role': 'provider',
            'onboardingCompleted': false,
            'createdAt': FieldValue.serverTimestamp(),
            'updatedAt': FieldValue.serverTimestamp(),
          },
          SetOptions(merge: true),
        );

        _verifiedProviderIds.add(uid);
        return null;
      }

      final Map<String, dynamic>? data = userDoc.data();
      final String? role = (data?['role'] as String?)?.toLowerCase();

      // If there's already a user doc with a non-provider role, block access.
      if (role != null && role.isNotEmpty && role != 'provider' && role != 'provider_admin') {
        return 'This account does not have provider access.';
      }

      // If role is missing (legacy docs), upgrade it for provider app usage.
      if (role == null || role.isEmpty) {
        await userRef.set(
          <String, dynamic>{
            'role': 'provider',
            'updatedAt': FieldValue.serverTimestamp(),
          },
          SetOptions(merge: true),
        );
      }

      _verifiedProviderIds.add(uid);
      return null;
    } on FirebaseException catch (error) {
      debugPrint(
        'AuthController._verifyProviderAccess FirebaseException: ${error.code} -> ${error.message}',
      );
      return error.code == 'permission-denied'
          ? 'Provider profile permissions denied. Please check Firestore rules.'
          : 'Unable to verify provider access. Please try again.';
    } catch (error) {
      return 'Unable to verify provider access. Please try again.';
    }
  }
}
