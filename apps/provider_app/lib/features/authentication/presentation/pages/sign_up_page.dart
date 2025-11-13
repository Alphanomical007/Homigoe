import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../main.dart' show kUseMockAuth;
import '../../../../shared/theme/theme.dart';
import '../../../../shared/widgets/widgets.dart';
import '../../domain/provider_user.dart';
import '../../domain/providers/auth_providers.dart';

class SignUpPage extends ConsumerStatefulWidget {
  const SignUpPage({super.key});

  static const String routeName = '/provider/signup';

  @override
  ConsumerState<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends ConsumerState<SignUpPage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();
  bool _acceptTerms = false;
  ProviderSubscription<AuthState>? _authSubscription;

  @override
  void initState() {
    super.initState();
    if (kUseMockAuth) {
      _emailController.text = 'kolkata.provider@homigo.in';
      _passwordController.text = 'demo123';
      _confirmPasswordController.text = 'demo123';
      _acceptTerms = true;
    }
    _authSubscription = ref.listenManual<AuthState>(authControllerProvider, (previous, next) {
      next.whenOrNull(
        error: (message) {
          _showSnackBar(message, isError: true);
          ref.read(authControllerProvider.notifier).clearError();
        },
        authenticated: (user) {
          if (mounted) {
            Navigator.of(context).pop();
          }
        },
      );
    });
  }

  @override
  void dispose() {
    _authSubscription?.close();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AuthState state = ref.watch(authControllerProvider);
    final bool isLoading = state.mapOrNull(loading: (_) => true) ?? false;

    return Scaffold(
      backgroundColor: CupertinoDynamicColor.resolve(HomigoColors.background, context),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(CupertinoIcons.back),
          color: context.homigoPrimaryText,
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  _buildHeader(context),
                  const SizedBox(height: 32),
                  CustomTextField(
                    controller: _emailController,
                    hintText: 'name@homigo.com',
                    labelText: 'Work email',
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    leadingIcon: CupertinoIcons.mail,
                    validator: _validateEmail,
                  ),
                  const SizedBox(height: 16),
                  CustomTextField(
                    controller: _passwordController,
                    hintText: 'Create a password',
                    labelText: 'Password',
                    leadingIcon: CupertinoIcons.lock,
                    isPassword: true,
                    textInputAction: TextInputAction.next,
                    validator: _validatePassword,
                  ),
                  const SizedBox(height: 16),
                  CustomTextField(
                    controller: _confirmPasswordController,
                    hintText: 'Confirm password',
                    labelText: 'Confirm password',
                    leadingIcon: CupertinoIcons.lock_shield,
                    isPassword: true,
                    textInputAction: TextInputAction.done,
                    validator: _validateConfirmation,
                    onSubmitted: (_) => _handleSignUp(isLoading),
                  ),
                  const SizedBox(height: 20),
                  _buildTermsToggle(context),
                  const SizedBox(height: 24),
                  HomigoPrimaryButton(
                    label: isLoading ? 'Creating account…' : 'Create account',
                    onPressed: () => _handleSignUp(isLoading),
                  ),
                  const SizedBox(height: 24),
                  if (kUseMockAuth) _buildMockModeCard(context),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text('Join Homigo Providers', style: HomigoTypography.title2),
        const SizedBox(height: 8),
        Text(
          'Set up your account to receive job assignments and manage your team.',
          style: HomigoTypography.body.copyWith(color: context.homigoSecondaryText),
        ),
      ],
    );
  }

  Widget _buildTermsToggle(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: context.homigoFill,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            CupertinoSwitch(
              value: _acceptTerms,
              onChanged: (bool value) {
                setState(() {
                  _acceptTerms = value;
                });
              },
              activeTrackColor: CupertinoDynamicColor.resolve(
                HomigoColors.primaryAccent,
                context,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'I agree to the Homigo Provider Terms of Service and Privacy Policy.',
                style: HomigoTypography.callout.copyWith(color: context.homigoSecondaryText),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMockModeCard(BuildContext context) {
    final Color accent = CupertinoDynamicColor.resolve(HomigoColors.primaryAccent, context);
    return HomigoFrostedSurface(
      borderRadius: BorderRadius.circular(18),
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            'Demo mode enabled',
            style: HomigoTypography.callout.copyWith(
              fontWeight: FontWeight.w600,
              color: accent,
            ),
          ),
          const SizedBox(height: 8),
          Text('Email: kolkata.provider@homigo.in', style: HomigoTypography.body),
          Text('Password: demo123', style: HomigoTypography.body),
          const SizedBox(height: 8),
          Text(
            'We pre-filled the form with demo credentials and will cache your next successful login so you can skip this screen later. Update the values to create a new mock provider profile.',
            style: HomigoTypography.footnote.copyWith(color: context.homigoSecondaryText),
          ),
        ],
      ),
    );
  }

  Future<void> _handleSignUp(bool isLoading) async {
    if (isLoading) {
      return;
    }
    if (!_formKey.currentState!.validate()) {
      return;
    }
    if (!_acceptTerms) {
      _showSnackBar('Please agree to the terms to continue.', isError: true);
      return;
    }

    FocusScope.of(context).unfocus();

    await ref.read(authControllerProvider.notifier).registerWithEmailAndPassword(
          email: _emailController.text.trim(),
          password: _passwordController.text,
        );
  }

  String? _validateEmail(String? value) {
    final String trimmed = value?.trim() ?? '';
    if (!_isValidEmail(trimmed)) {
      return 'Enter a valid email address';
    }
    return null;
  }

  bool _isValidEmail(String value) {
    if (value.isEmpty) {
      return false;
    }
    final RegExp emailRegex = RegExp(r'^[\w-.]+@[\w-]+\.[A-Za-z]{2,}$');
    return emailRegex.hasMatch(value);
  }

  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password is required';
    }
    if (value.length < 6) {
      return 'Password must be at least 6 characters';
    }
    if (!RegExp(r'^(?=.*[A-Za-z])(?=.*\d).+$').hasMatch(value)) {
      return 'Use at least one letter and one number.';
    }
    return null;
  }

  String? _validateConfirmation(String? value) {
    if (value == null || value.isEmpty) {
      return 'Confirm your password';
    }
    if (value != _passwordController.text) {
      return 'Passwords do not match';
    }
    return null;
  }

  void _showSnackBar(String message, {bool isError = false}) {
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError
            ? CupertinoColors.systemRed
            : CupertinoDynamicColor.resolve(HomigoColors.primaryAccent, context),
      ),
    );
  }
}
