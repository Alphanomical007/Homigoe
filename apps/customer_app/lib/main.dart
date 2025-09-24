import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'shared/theme/theme.dart';
import 'features/shell/presentation/pages/app_shell.dart';
import 'core/services/app_initialization_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Firebase (in production, use proper firebase_options.dart)
  try {
    await Firebase.initializeApp(
      options: const FirebaseOptions(
        apiKey: "your-api-key",
        appId: "your-app-id", 
        messagingSenderId: "your-messaging-sender-id",
        projectId: "homigo-demo",
      ),
    );
  } catch (e) {
    // Firebase initialization failed - continue with demo mode
    debugPrint('Firebase initialization failed: $e. Running in demo mode.');
  }
  
  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends ConsumerStatefulWidget {
  const MyApp({super.key});

  @override
  ConsumerState<MyApp> createState() => _MyAppState();
}

class _MyAppState extends ConsumerState<MyApp> {
  @override
  void initState() {
    super.initState();
    _initializeApp();
  }

  Future<void> _initializeApp() async {
    try {
      final initService = ref.read(appInitializationServiceProvider);
      await initService.initializeApp();
    } catch (e) {
      debugPrint('App initialization failed: $e');
      // Continue with demo mode
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Homigo Customer',
      theme: HomigoTheme.lightTheme,
      home: const AppShell(),
      debugShowCheckedModeBanner: false,
    );
  }
}
