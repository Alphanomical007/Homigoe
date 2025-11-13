import 'provider_user.dart';

/// Contract for provider authentication data sources.
abstract class AuthRepository {
  Future<AuthResult> signInWithEmailAndPassword({
    required String email,
    required String password,
  });

  Future<AuthResult> registerWithEmailAndPassword({
    required String email,
    required String password,
  });

  Future<void> sendPasswordResetEmail(String email);

  Future<void> signOut();

  ProviderUser? getCurrentUser();

  Stream<ProviderUser?> authStateChanges();
}
