import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../main.dart' show kUseMockAuth;
import '../../../../shared/notifications/push_notification_service.dart';
import '../../data/mock_session_manager.dart';
import '../../domain/auth_repository.dart';
import '../../domain/provider_user.dart';
import '../../domain/providers/auth_providers.dart';

class AuthController extends StateNotifier<AuthState> {
  AuthController(Ref ref)
      : _repository = ref.read(authRepositoryProvider),
        _firestore = FirebaseFirestore.instance,
        _mockSessionManager = kUseMockAuth ? ref.read(providerMockSessionManagerProvider) : null,
        super(const AuthState.initial()) {
    if (kUseMockAuth) {
      state = const AuthState.unauthenticated();
      _initializeMockSession();
      return;
    }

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
  final ProviderMockSessionManager? _mockSessionManager;
  final Set<String> _verifiedProviderIds = <String>{};

  Future<void> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    if (kUseMockAuth) {
      state = const AuthState.loading();
      final AuthResult result =
          await _mockSessionManager!.signIn(email: email, password: password);
      await result.when(
        success: (user) => _handleAuthenticated(user),
        failure: (message) {
          state = AuthState.error(message);
          return Future<void>.value();
        },
      );
      return;
    }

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
    if (kUseMockAuth) {
      state = const AuthState.loading();
      final AuthResult result =
          await _mockSessionManager!.register(email: email, password: password);
      await result.when(
        success: (user) => _handleAuthenticated(user),
        failure: (message) {
          state = AuthState.error(message);
          return Future<void>.value();
        },
      );
      return;
    }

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
    if (kUseMockAuth) {
      state = const AuthState.error('Password reset is unavailable in mock mode.');
      return;
    }
    try {
      await _repository.sendPasswordResetEmail(email);
    } catch (error) {
      state = AuthState.error(error.toString());
      rethrow;
    }
  }

  Future<void> signOut() async {
    if (kUseMockAuth) {
      await _mockSessionManager!.signOut();
      _handleSignedOut();
      return;
    }
    await _repository.signOut();
    _handleSignedOut();
  }

  void clearError() {
    if (kUseMockAuth) {
      if (_mockSessionManager?.isAuthenticated ?? false) {
        unawaited(_handleAuthenticated(_mockSessionManager!.currentUser!));
      } else {
        state = const AuthState.unauthenticated();
      }
      return;
    }
    final ProviderUser? current = _repository.getCurrentUser();
    if (current != null) {
      unawaited(_handleAuthenticated(current));
    } else {
      state = const AuthState.unauthenticated();
    }
  }

  Future<void> _handleAuthenticated(ProviderUser user) async {
    if (!kUseMockAuth) {
      final String? guardError = await _verifyProviderAccess(user.uid);
      if (guardError != null) {
        await _repository.signOut();
        PushNotificationService.instance.updateActiveProvider('');
        state = AuthState.error(guardError);
        return;
      }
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

  Future<void> _initializeMockSession() async {
    final ProviderMockSessionManager session = _mockSessionManager!;
    await session.ensureInitialized();
    final ProviderUser? cached = session.currentUser;
    if (cached != null) {
      await _handleAuthenticated(cached);
    } else {
      state = const AuthState.unauthenticated();
    }
  }

  Future<String?> _verifyProviderAccess(String uid) async {
    if (_verifiedProviderIds.contains(uid)) {
      return null;
    }

    try {
      final DocumentSnapshot<Map<String, dynamic>> userDoc =
          await _firestore.collection('users').doc(uid).get();

      if (!userDoc.exists) {
        return 'No provider profile found for this account.';
      }

      final Map<String, dynamic>? data = userDoc.data();
      final String? role = (data?['role'] as String?)?.toLowerCase();

      if (role != 'provider' && role != 'provider_admin') {
        return 'This account does not have provider access.';
      }

      final Map<String, dynamic>? providerDetails =
          data?['providerDetails'] as Map<String, dynamic>?;
      final String? profileId = providerDetails?['profileId'] as String?;

      final DocumentSnapshot<Map<String, dynamic>> providerDoc =
          await _firestore.collection('providers').doc(uid).get();
      if (!providerDoc.exists) {
        return 'Provider profile is still being prepared. Please try again shortly.';
      }

      if (profileId != null && profileId.isNotEmpty) {
        final Map<String, dynamic>? providerData = providerDoc.data();
        final String? providerProfileId =
            (providerData?['profileId'] as String?) ?? providerData?['id'] as String?;
        if (providerProfileId != null && providerProfileId != profileId) {
          return 'Provider profile is out of sync. Please contact support.';
        }
      }

      _verifiedProviderIds.add(uid);
      return null;
    } catch (error) {
      return 'Unable to verify provider access. Please try again.';
    }
  }
}
