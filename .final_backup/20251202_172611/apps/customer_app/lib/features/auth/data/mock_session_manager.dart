import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

import '../domain/app_user.dart';
import '../domain/demo_credentials.dart';

/// Lightweight cached account representation used by the demo auth flow.
class _MockAccount {
  const _MockAccount({
    required this.uid,
    required this.email,
    required this.password,
    required this.displayName,
  });

  final String uid;
  final String email;
  final String password;
  final String displayName;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'uid': uid,
        'email': email,
        'password': password,
        'displayName': displayName,
      };

  factory _MockAccount.fromJson(Map<String, dynamic> json) {
    return _MockAccount(
      uid: json['uid'] as String,
      email: json['email'] as String,
      password: json['password'] as String,
      displayName: json['displayName'] as String? ?? 'Homigo User',
    );
  }

  AppUser asAppUser() {
    return AppUser(
      uid: uid,
      email: email,
      displayName: displayName,
      isEmailVerified: true,
      createdAt: DateTime.now(),
      lastSignInAt: DateTime.now(),
    );
  }
}

/// Simple session manager that persists mock auth data locally.
class MockSessionManager {
  MockSessionManager();

  static const String _accountsStorageKey = 'customer_mock_accounts';
  static const String _currentEmailStorageKey = 'customer_mock_current_email';

  final Map<String, _MockAccount> _accounts = <String, _MockAccount>{};
  _MockAccount? _currentAccount;
  SharedPreferences? _prefs;
  bool _initialized = false;

  Future<void> ensureInitialized() async {
    if (_initialized) {
      return;
    }
    _prefs = await SharedPreferences.getInstance();

    final String? storedAccounts = _prefs!.getString(_accountsStorageKey);
    if (storedAccounts != null && storedAccounts.isNotEmpty) {
      final List<dynamic> decoded = jsonDecode(storedAccounts) as List<dynamic>;
      for (final dynamic entry in decoded) {
        final Map<String, dynamic> map = Map<String, dynamic>.from(entry as Map);
        final _MockAccount account = _MockAccount.fromJson(map);
        _accounts[account.email.toLowerCase()] = account;
      }
    }

    if (_accounts.isEmpty) {
      final _MockAccount defaultAccount = _MockAccount(
        uid: 'customer-demo-001',
        email: demoCustomerEmail,
        password: demoCustomerPassword,
  displayName: 'Amit Sen',
      );
      _accounts[defaultAccount.email.toLowerCase()] = defaultAccount;
      await _persistAccounts();
    }

    final String? currentEmail = _prefs!.getString(_currentEmailStorageKey);
    if (currentEmail != null && currentEmail.isNotEmpty) {
      _currentAccount = _accounts[currentEmail.toLowerCase()];
    }

    _initialized = true;
  }

  AppUser? get currentUser => _currentAccount?.asAppUser();

  bool get isAuthenticated => _currentAccount != null;

  Future<AuthResult> signIn({
    required String email,
    required String password,
  }) async {
    await ensureInitialized();
    final String key = email.trim().toLowerCase();
    final _MockAccount? account = _accounts[key];
    if (account == null) {
      return const AuthResult.failure('No account found for that email. Try signing up.');
    }
    if (account.password != password) {
      return const AuthResult.failure('Incorrect password.');
    }
    _currentAccount = account;
    await _persistCurrentAccount();
    return AuthResult.success(account.asAppUser());
  }

  Future<AuthResult> register({
    required String email,
    required String password,
  }) async {
    await ensureInitialized();
    final String key = email.trim().toLowerCase();
    if (_accounts.containsKey(key)) {
      return const AuthResult.failure('An account already exists for this email.');
    }
    final _MockAccount account = _MockAccount(
      uid: 'customer-${DateTime.now().millisecondsSinceEpoch}',
      email: email.trim(),
      password: password,
      displayName: email.split('@').first,
    );
    _accounts[key] = account;
    await _persistAccounts();
    _currentAccount = account;
    await _persistCurrentAccount();
    return AuthResult.success(account.asAppUser());
  }

  Future<void> signOut() async {
    await ensureInitialized();
    _currentAccount = null;
    await _persistCurrentAccount();
  }

  Future<void> _persistAccounts() async {
    await ensureInitialized();
    final List<Map<String, dynamic>> records = _accounts.values
        .map((account) => account.toJson())
        .toList(growable: false);
    await _prefs!.setString(_accountsStorageKey, jsonEncode(records));
  }

  Future<void> _persistCurrentAccount() async {
    await ensureInitialized();
    if (_currentAccount == null) {
      await _prefs!.remove(_currentEmailStorageKey);
    } else {
      await _prefs!.setString(
        _currentEmailStorageKey,
        _currentAccount!.email.toLowerCase(),
      );
    }
  }
}
