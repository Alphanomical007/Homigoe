import 'dart:convert';
import 'dart:io';

Future<void> main() async {
  stdout.writeln('[check_firebase_init] Starting Firebase config smoke check...');

  final configFile = File('firebase/unified_project_config.json');
  if (!await configFile.exists()) {
    stderr.writeln('[check_firebase_init] FAIL: firebase/unified_project_config.json not found.');
    exitCode = 1;
    return;
  }

  try {
    final raw = await configFile.readAsString();
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    stdout.writeln('[check_firebase_init] useEmulator=${decoded['useEmulator']}');
    final emulator = decoded['emulator'] as Map<String, dynamic>? ?? const {};
    if (emulator.isEmpty) {
      stdout.writeln('[check_firebase_init] No emulator endpoints configured.');
    } else {
      emulator.forEach((key, value) {
        stdout.writeln('[check_firebase_init] emulator[$key]=$value');
      });
    }
    stdout.writeln('[check_firebase_init] NOTE: Firebase.initializeApp() not invoked (CLI stub).');
    stdout.writeln('[check_firebase_init] PASS: configuration file parsed successfully.');
  } catch (error, stackTrace) {
    stderr.writeln('[check_firebase_init] FAIL: $error');
    stderr.writeln(stackTrace);
    exitCode = 1;
  }
}
