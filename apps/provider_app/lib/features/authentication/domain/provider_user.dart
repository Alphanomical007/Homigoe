import 'package:freezed_annotation/freezed_annotation.dart';

part 'provider_user.freezed.dart';
part 'provider_user.g.dart';

/// Lightweight auth user model for the provider app.
@freezed
class ProviderUser with _$ProviderUser {
  const factory ProviderUser({
    required String uid,
    required String email,
    String? displayName,
    String? photoUrl,
    String? phoneNumber,
    @Default(false) bool isEmailVerified,
    DateTime? createdAt,
    DateTime? lastSignInAt,
  }) = _ProviderUser;

  factory ProviderUser.fromJson(Map<String, dynamic> json) => _$ProviderUserFromJson(json);
}

/// Finite auth states surfaced by the controller.
@freezed
class AuthState with _$AuthState {
  const factory AuthState.initial() = _Initial;
  const factory AuthState.loading() = _Loading;
  const factory AuthState.authenticated(ProviderUser user) = _Authenticated;
  const factory AuthState.unauthenticated() = _Unauthenticated;
  const factory AuthState.error(String message) = _Error;
}

/// Result wrapper for repository operations.
@freezed
class AuthResult with _$AuthResult {
  const factory AuthResult.success(ProviderUser user) = _Success;
  const factory AuthResult.failure(String message) = _Failure;
}
