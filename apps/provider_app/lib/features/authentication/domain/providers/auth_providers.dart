import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/firebase_auth_repository.dart';
import '../../data/mock_session_manager.dart';
import '../auth_repository.dart';
import '../provider_user.dart';
import '../../presentation/controllers/auth_controller.dart';

/// Firebase-backed auth repository singleton.
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return FirebaseAuthRepository();
});

/// Stream of Firebase auth state updates.
final authStateChangesProvider = StreamProvider<ProviderUser?>((ref) {
  final AuthRepository repository = ref.watch(authRepositoryProvider);
  return repository.authStateChanges();
});

/// StateNotifier powering the app-wide auth state machine.
final authControllerProvider =
    StateNotifierProvider<AuthController, AuthState>((ref) {
  return AuthController(ref);
});

/// Local session manager used when the app runs with mock authentication.
final providerMockSessionManagerProvider =
    Provider<ProviderMockSessionManager>((ref) {
  return ProviderMockSessionManager();
});

/// Currently authenticated provider user, if any.
final currentUserProvider = Provider<ProviderUser?>((ref) {
  final AuthState state = ref.watch(authControllerProvider);
  return state.maybeWhen(authenticated: (user) => user, orElse: () => null);
});

/// Convenience wrapper exposing just the provider UID for downstream features.
final currentProviderIdProvider = Provider<String>((ref) {
  return ref.watch(currentUserProvider)?.uid ?? '';
});
