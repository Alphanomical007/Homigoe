import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/theme/theme.dart';
import '../../../../shared/widgets/widgets.dart';
import '../../domain/provider_user.dart';
import '../../domain/providers/auth_providers.dart';
import 'sign_up_page.dart';
import '../../../onboarding/presentation/pages/provider_entry_gate.dart';
import '../../../../shared/navigation/app_routes.dart';

class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});

  static const String routeName = '/provider/login';

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  ProviderSubscription<AuthState>? _authSubscription;
  @override
  void initState() {
    super.initState();
    _authSubscription = ref.listenManual<AuthState>(authControllerProvider, (
      previous,
      next,
    ) {
      next.whenOrNull(
        authenticated: (user) {
          if (!mounted) {
            return;
          }
          Navigator.of(context).pushReplacement(
            AppRoutes.slide<void>(const ProviderEntryGate()),
          );
        },
        error: (message) {
          _showSnackBar(message, isError: true);
          ref.read(authControllerProvider.notifier).clearError();
        },
      );
    });
  }

  @override
  void dispose() {
    _authSubscription?.close();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AuthState state = ref.watch(authControllerProvider);
    final bool isLoading = state.mapOrNull(loading: (_) => true) ?? false;

    return Scaffold(
      backgroundColor: CupertinoDynamicColor.resolve(
        HomigoeColors.background,
        context,
      ),
      body: SafeArea(
        child: GestureDetector(
          onTap: () => FocusScope.of(context).unfocus(),
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  _buildHeader(context),
                  const SizedBox(height: 32),
                  _buildWelcomeText(context),
                  const SizedBox(height: 32),
                  CustomTextField(
                    controller: _emailController,
                    hintText: 'name@homigoe.com',
                    labelText: 'Email address',
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    leadingIcon: CupertinoIcons.mail,
                    validator: _validateEmail,
                  ),
                  const SizedBox(height: 16),
                  CustomTextField(
                    controller: _passwordController,
                    hintText: 'Enter your password',
                    labelText: 'Password',
                    leadingIcon: CupertinoIcons.lock,
                    isPassword: true,
                    textInputAction: TextInputAction.done,
                    validator: _validatePassword,
                    onSubmitted: (_) => _handleLogin(isLoading),
                  ),
                  const SizedBox(height: 12),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: isLoading ? null : _handleForgotPassword,
                      child: Text(
                        'Forgot password?',
                        style: HomigoeTypography.callout.copyWith(
                          color: CupertinoDynamicColor.resolve(
                            HomigoeColors.primaryAccent,
                            context,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  HomigoePrimaryButton(
                    label: isLoading ? 'Signing in…' : 'Sign in',
                    onPressed: () => _handleLogin(isLoading),
                  ),
                  const SizedBox(height: 24),
                  // Demo credentials removed for production
                  _buildFooter(context, isLoading),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final Color accent = CupertinoDynamicColor.resolve(
      HomigoeColors.primaryAccent,
      context,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: <Widget>[
        HomigoeFrostedSurface(
          borderRadius: BorderRadius.circular(24),
          padding: const EdgeInsets.all(20),
          child: Icon(CupertinoIcons.briefcase_fill, size: 42, color: accent),
        ),
        const SizedBox(height: 16),
        Text('HOMIGOE Provider', style: HomigoeTypography.title2),
        const SizedBox(height: 4),
        Text(
          'Sign in to manage jobs and schedules',
          style: HomigoeTypography.subHeadline.copyWith(
            color: context.homigoeSecondaryText,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildWelcomeText(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text('Welcome back', style: HomigoeTypography.title3),
        const SizedBox(height: 8),
        Text(
          'Enter your credentials to access the provider dashboard.',
          style: HomigoeTypography.body.copyWith(
            color: context.homigoeSecondaryText,
          ),
        ),
      ],
    );
  }

  Widget _buildFooter(BuildContext context, bool isLoading) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        Text(
          'Need an account?',
          style: HomigoeTypography.callout.copyWith(
            color: context.homigoeSecondaryText,
          ),
        ),
        TextButton(
          onPressed: isLoading
              ? null
              : () => Navigator.of(context).push(
                  CupertinoPageRoute<void>(builder: (_) => const SignUpPage()),
                ),
          child: Text(
            'Create one',
            style: HomigoeTypography.callout.copyWith(
              color: CupertinoDynamicColor.resolve(
                HomigoeColors.primaryAccent,
                context,
              ),
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }



  Future<void> _handleLogin(bool isLoading) async {
    if (isLoading) {
      return;
    }
    if (!_formKey.currentState!.validate()) {
      return;
    }

    FocusScope.of(context).unfocus();

    await ref
        .read(authControllerProvider.notifier)
        .signInWithEmailAndPassword(
          email: _emailController.text.trim(),
          password: _passwordController.text,
        );
  }

  Future<void> _handleForgotPassword() async {
    final String email = _emailController.text.trim();
    if (!_isValidEmail(email)) {
      _showSnackBar(
        'Enter a valid email address to reset your password.',
        isError: true,
      );
      return;
    }

    try {
      await ref
          .read(authControllerProvider.notifier)
          .sendPasswordResetEmail(email);
      if (mounted) {
        _showSnackBar('Password reset email sent to $email');
      }
    } catch (_) {
      // Error state already handled via listener.
    }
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
            : CupertinoDynamicColor.resolve(
                HomigoeColors.primaryAccent,
                context,
              ),
      ),
    );
  }
}
