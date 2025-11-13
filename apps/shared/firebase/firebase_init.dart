import 'dart:convert';
import 'dart:io';

class FirebaseInitConfig {
  FirebaseInitConfig({required this.options, required this.useEmulator, required this.emulator});

  final Map<String, dynamic> options;
  final bool useEmulator;
  final Map<String, dynamic> emulator;
}

class FirebaseInit {
  static Map<String, dynamic>? _cachedConfig;

  static Future<Map<String, dynamic>> _rawConfig() async {
    if (_cachedConfig != null) {
      return _cachedConfig!;
    }
    final configFile = File('firebase/unified_project_config.json');
    if (!await configFile.exists()) {
      throw StateError('Missing firebase/unified_project_config.json');
    }
    final raw = await configFile.readAsString();
    _cachedConfig = jsonDecode(raw) as Map<String, dynamic>;
    return _cachedConfig!;
  }

  static Future<FirebaseInitConfig> load({bool forceProd = false}) async {
    final raw = await _rawConfig();
    final options = <String, dynamic>{
      'apiKey': raw['apiKey'],
      'appId': raw['appId'],
      'messagingSenderId': raw['messagingSenderId'],
      'projectId': raw['projectId'],
      'authDomain': raw['authDomain'],
      'storageBucket': raw['storageBucket'],
      'databaseURL': raw['databaseURL'],
    };

    final emulator = forceProd
        ? const <String, dynamic>{}
        : (raw['emulator'] as Map<String, dynamic>? ?? const {});

    return FirebaseInitConfig(
      options: options,
      useEmulator: raw['useEmulator'] == true && !forceProd,
      emulator: emulator,
    );
  }
}
