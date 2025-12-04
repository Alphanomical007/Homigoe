import 'package:flutter/material.dart';
import '../../shared/widgets/widgets.dart';
import '../../shared/theme/app_text_styles.dart';

/// Demo page showcasing the custom shared widgets
class WidgetShowcasePage extends StatefulWidget {
  const WidgetShowcasePage({super.key});

  @override
  State<WidgetShowcasePage> createState() => _WidgetShowcasePageState();
}

class _WidgetShowcasePageState extends State<WidgetShowcasePage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _searchController = TextEditingController();
  final _messageController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _searchController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Widget Showcase'),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Page Header
            Text(
              'Shared UI Widgets',
              style: AppTextStyles.h2.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Demo of custom widgets used across both customer and provider apps',
              style: AppTextStyles.bodyMedium,
            ),
            const SizedBox(height: 32),

            // Primary Buttons Section
            _buildSection(
              title: 'Primary Buttons',
              children: [
                PrimaryButton(
                  title: 'Normal Button',
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Primary button pressed!')),
                    );
                  },
                ),
                const SizedBox(height: 16),
                PrimaryButton(
                  title: 'Loading Button',
                  isLoading: _isLoading,
                  onPressed: () => _simulateLoading(),
                ),
                const SizedBox(height: 16),
                PrimaryButton(
                  title: 'Disabled Button',
                  onPressed: null,
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: PrimaryButton(
                        title: 'Small',
                        height: 40,
                        onPressed: () {},
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: SecondaryButton(
                        title: 'Secondary',
                        onPressed: () {},
                      ),
                    ),
                  ],
                ),
              ],
            ),

            const SizedBox(height: 32),

            // Text Fields Section
            _buildSection(
              title: 'Text Fields',
              children: [
                CustomTextField(
                  controller: _emailController,
                  hintText: 'Enter your email',
                  labelText: 'Email Address',
                  leadingIcon: Icons.email,
                  keyboardType: TextInputType.emailAddress,
                  validator: (value) {
                    if (value?.isEmpty ?? true) {
                      return 'Email is required';
                    }
                    if (!value!.contains('@')) {
                      return 'Enter a valid email';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  controller: _passwordController,
                  hintText: 'Enter your password',
                  labelText: 'Password',
                  leadingIcon: Icons.lock,
                  isPassword: true,
                  validator: (value) {
                    if (value?.isEmpty ?? true) {
                      return 'Password is required';
                    }
                    if (value!.length < 6) {
                      return 'Password must be at least 6 characters';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                SearchTextField(
                  controller: _searchController,
                  hintText: 'Search services...',
                  onChanged: (value) {
                    setState(() {}); // Update to show/hide clear button
                  },
                  onClear: () {
                    setState(() {
                      _searchController.clear();
                    });
                  },
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  controller: _messageController,
                  hintText: 'Type your message here...',
                  labelText: 'Message',
                  maxLines: 4,
                  minLines: 3,
                  textInputAction: TextInputAction.newline,
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  controller: TextEditingController(),
                  hintText: 'This field is disabled',
                  labelText: 'Disabled Field',
                  enabled: false,
                ),
              ],
            ),

            const SizedBox(height: 32),

            // Form Example Section
            _buildSection(
              title: 'Form Example',
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Theme.of(context).primaryColor.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: Theme.of(context).primaryColor.withValues(alpha: 0.2),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Login Form Demo',
                        style: AppTextStyles.h5.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),
                      CustomTextField(
                        controller: TextEditingController(),
                        hintText: 'john@example.com',
                        labelText: 'Email',
                        leadingIcon: Icons.person,
                        keyboardType: TextInputType.emailAddress,
                      ),
                      const SizedBox(height: 16),
                      CustomTextField(
                        controller: TextEditingController(),
                        hintText: 'Enter password',
                        labelText: 'Password',
                        leadingIcon: Icons.lock,
                        isPassword: true,
                      ),
                      const SizedBox(height: 24),
                      PrimaryButton(
                        title: 'Sign In',
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Form submitted!')),
                          );
                        },
                      ),
                      const SizedBox(height: 12),
                      SecondaryButton(
                        title: 'Create Account',
                        onPressed: () {},
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildSection({
    required String title,
    required List<Widget> children,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: AppTextStyles.h4.copyWith(
            fontWeight: FontWeight.bold,
            color: Theme.of(context).primaryColor,
          ),
        ),
        const SizedBox(height: 16),
        ...children,
      ],
    );
  }

  void _simulateLoading() {
    setState(() {
      _isLoading = true;
    });

    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Loading completed!')),
        );
      }
    });
  }
}
