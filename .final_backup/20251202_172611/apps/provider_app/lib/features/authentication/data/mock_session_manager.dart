import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../domain/provider_user.dart';

class _MockProviderAccount {
  const _MockProviderAccount({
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

  factory _MockProviderAccount.fromJson(Map<String, dynamic> json) {
    return _MockProviderAccount(
      uid: json['uid'] as String,
      email: json['email'] as String,
      password: json['password'] as String,
      displayName: json['displayName'] as String? ?? 'Homigo Provider',
    );
  }

  ProviderUser toProviderUser() {
    final DateTime now = DateTime.now();
    return ProviderUser(
      uid: uid,
      email: email,
      displayName: displayName,
      isEmailVerified: true,
      createdAt: now,
      lastSignInAt: now,
    );
  }
}

/// Simple persistence layer for offline provider authentication.
class ProviderMockSessionManager {
  ProviderMockSessionManager();

  static const String _accountsKey = 'provider_mock_accounts';
  static const String _currentKey = 'provider_mock_current_email';

  final Map<String, _MockProviderAccount> _accounts = <String, _MockProviderAccount>{};
  _MockProviderAccount? _currentAccount;
  SharedPreferences? _prefs;
  bool _initialized = false;

  Future<void> ensureInitialized() async {
    if (_initialized) {
      return;
    }
    _prefs = await SharedPreferences.getInstance();

    final String? storedAccounts = _prefs!.getString(_accountsKey);
    if (storedAccounts != null && storedAccounts.isNotEmpty) {
      final List<dynamic> decoded = jsonDecode(storedAccounts) as List<dynamic>;
      for (final dynamic entry in decoded) {
        final Map<String, dynamic> map = Map<String, dynamic>.from(entry as Map);
        final _MockProviderAccount account = _MockProviderAccount.fromJson(map);
        _accounts[account.email.toLowerCase()] = account;
      }
    }

    if (_accounts.isEmpty) {
      final _MockProviderAccount defaultAccount = _MockProviderAccount(
        uid: 'provider-demo-001',
        email: 'kolkata.provider@homigo.in',
        password: 'demo123',
        displayName: 'Kolkata Demo Provider',
      );
      _accounts[defaultAccount.email.toLowerCase()] = defaultAccount;
      await _persistAccounts();
    }

    final String? currentEmail = _prefs!.getString(_currentKey);
    if (currentEmail != null && currentEmail.isNotEmpty) {
      _currentAccount = _accounts[currentEmail.toLowerCase()];
    }

    _initialized = true;
  }

  ProviderUser? get currentUser => _currentAccount?.toProviderUser();

  bool get isAuthenticated => _currentAccount != null;

  Future<AuthResult> signIn({
    required String email,
    required String password,
  }) async {
    await ensureInitialized();
    final String key = email.trim().toLowerCase();
    final _MockProviderAccount? account = _accounts[key];
    if (account == null) {
      return const AuthResult.failure('No provider account found for that email.');
    }
    if (account.password != password) {
      return const AuthResult.failure('Incorrect password.');
    }
    _currentAccount = account;
    await _persistCurrentAccount();
    return AuthResult.success(account.toProviderUser());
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
    final _MockProviderAccount account = _MockProviderAccount(
      uid: 'provider-${DateTime.now().millisecondsSinceEpoch}',
      email: email.trim(),
      password: password,
      displayName: email.split('@').first,
    );
    _accounts[key] = account;
    await _persistAccounts();
    _currentAccount = account;
    await _persistCurrentAccount();
    return AuthResult.success(account.toProviderUser());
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
    await _prefs!.setString(_accountsKey, jsonEncode(records));
  }

  Future<void> _persistCurrentAccount() async {
    await ensureInitialized();
    if (_currentAccount == null) {
      await _prefs!.remove(_currentKey);
    } else {
      await _prefs!.setString(_currentKey, _currentAccount!.email.toLowerCase());
    }
  }
}
