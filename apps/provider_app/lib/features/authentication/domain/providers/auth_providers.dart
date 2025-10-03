import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Temporary provider for the current authenticated provider ID.
///
/// In production, this should be sourced from Firebase Auth or the chosen
/// authentication mechanism. For now we rely on a demo identifier so the rest
/// of the app can be wired with clean architecture patterns.
final currentProviderIdProvider = Provider<String>((ref) {
  // TODO: Replace with Firebase Auth user UID once authentication is implemented.
  return const String.fromEnvironment('HOMIGO_PROVIDER_ID', defaultValue: 'demo-provider-001');
});
