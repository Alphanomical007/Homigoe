import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';

/// Centralizes Firebase Emulator wiring for the provider app.
class FirebaseEmulatorConfig {
	// Toggle to false if you ever need to target hosted Firebase instead of the emulator.
	static const bool useEmulator = true;
	static const String _dartDefineHost =
			String.fromEnvironment('EMULATOR_HOST', defaultValue: '');

	/// Convenience getter so other modules can branch on emulator usage.
	static bool get isEmulatorEnabled => useEmulator;

	/// Connect all Firebase SDKs to the local emulator suite.
	static Future<void> configureEmulators() async {
		if (!useEmulator) {
			debugPrint('🔥 Provider app: Emulator mode DISABLED, using production Firebase');
			return;
		}

		final String host = _resolveHost();
		debugPrint('🔥 Provider app: CONNECTING to Firebase emulator');
		debugPrint('   Host: $host');
		debugPrint('   Platform: ${defaultTargetPlatform.name}');
		debugPrint('   Auth Port: 9099');
		debugPrint('   Firestore Port: 8085');
		debugPrint('   Storage Port: 9199');

		try {
			await FirebaseAuth.instance.useAuthEmulator(host, 9099);
			debugPrint('  ✅ Auth emulator connected: $host:9099');
		} catch (error) {
			debugPrint('  ❌ Auth emulator connection failed: $error');
		}

		try {
			FirebaseFirestore.instance.useFirestoreEmulator(host, 8085);
			debugPrint('  ✅ Firestore emulator connected: $host:8085');
		} catch (error) {
			debugPrint('  ❌ Firestore emulator connection failed: $error');
		}

		try {
			await FirebaseStorage.instance.useStorageEmulator(host, 9199);
			debugPrint('  ✅ Storage emulator connected: $host:9199');
		} catch (error) {
			debugPrint('  ❌ Storage emulator connection failed: $error');
		}

		debugPrint('🔥 Provider app: Emulator configuration complete');
	}

	static String _resolveHost() {
		if (_dartDefineHost.isNotEmpty) {
			return _dartDefineHost;
		}

		if (kIsWeb) {
			return 'localhost';
		}

		switch (defaultTargetPlatform) {
			case TargetPlatform.android:
				// Android emulator maps localhost to 10.0.2.2
				return '10.0.2.2';
			case TargetPlatform.iOS:
			case TargetPlatform.macOS:
			case TargetPlatform.windows:
			case TargetPlatform.linux:
				return '127.0.0.1';
			default:
				return '127.0.0.1';
		}
	}
}
