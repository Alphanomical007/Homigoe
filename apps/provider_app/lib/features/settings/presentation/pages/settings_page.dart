import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher_string.dart';
import '../../../../shared/theme/design_tokens.dart';
import '../../../../shared/navigation/app_routes.dart';
import '../../../authentication/domain/providers/auth_providers.dart';
import '../../../authentication/presentation/pages/login_page.dart';
import '../../../profile/data/services/provider_profile_service.dart';
import '../../../profile/domain/models/provider_profile.dart';
import '../../../profile/presentation/pages/provider_profile_tab.dart';
import 'help_support_page.dart';

class SettingsPage extends ConsumerWidget {
  static const routeName = '/settings';
  const SettingsPage({super.key});

  Future<void> _openExternalLink(BuildContext context, String url) async {
    final bool launched = await launchUrlString(
      url,
      mode: LaunchMode.externalApplication,
    );

    if (!launched && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Open in browser: $url')),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final providerId = ref.watch(currentProviderIdProvider);
    final service = ProviderProfileService();

    return Scaffold(
      backgroundColor: DesignTokens.background,
      appBar: AppBar(
        backgroundColor: DesignTokens.surface,
        foregroundColor: DesignTokens.textHigh,
        title: Text('Settings', style: DesignTokens.headlineSmall.copyWith(fontWeight: FontWeight.w600)),
        elevation: 0,
      ),
      body: providerId.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : StreamBuilder<ProviderProfile?>(
              stream: service.watchProfile(providerId: providerId),
              builder: (context, snapshot) {
                final profile = snapshot.data;
                // Default to true if loading or no profile yet
                final notificationsEnabled = profile?.notificationsEnabled ?? true;

                return SafeArea(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: DesignTokens.surface,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: DesignTokens.borderSubtle),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Account ID',
                                style: DesignTokens.labelSmall.copyWith(
                                  color: DesignTokens.textMedium,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                providerId,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: DesignTokens.body.copyWith(fontWeight: FontWeight.w700),
                              ),
                              const SizedBox(height: 10),
                              Wrap(
                                spacing: 10,
                                runSpacing: 10,
                                children: [
                                  OutlinedButton.icon(
                                    onPressed: () async {
                                      await Clipboard.setData(ClipboardData(text: providerId));
                                      if (context.mounted) {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          const SnackBar(content: Text('Provider ID copied')),
                                        );
                                      }
                                    },
                                    icon: const Icon(CupertinoIcons.doc_on_doc, size: 16),
                                    label: const Text('Copy ID'),
                                  ),
                                  OutlinedButton.icon(
                                    onPressed: () {
                                      Navigator.of(context, rootNavigator: true).push(
                                        AppRoutes.slide(const HelpSupportPage()),
                                      );
                                    },
                                    icon: const Icon(CupertinoIcons.chat_bubble_2, size: 16),
                                    label: const Text('Get Support'),
                                  ),
                                  OutlinedButton.icon(
                                    onPressed: profile == null
                                        ? null
                                        : () async {
                                            final summary = [
                                              'Provider: ${profile.name}',
                                              'Email: ${profile.email}',
                                              'Phone: ${profile.phone}',
                                              'Address: ${profile.address ?? 'Not set'}',
                                              'Provider ID: $providerId',
                                            ].join('\n');
                                            await Clipboard.setData(ClipboardData(text: summary));
                                            if (context.mounted) {
                                              ScaffoldMessenger.of(context).showSnackBar(
                                                const SnackBar(content: Text('Profile summary copied')),
                                              );
                                            }
                                          },
                                    icon: const Icon(CupertinoIcons.doc_text, size: 16),
                                    label: const Text('Copy Profile'),
                                  ),
                                  OutlinedButton.icon(
                                    onPressed: () async {
                                      final message = [
                                        'Hi Support Team,',
                                        'I need help with my provider account.',
                                        'Provider ID: $providerId',
                                        if (profile != null && profile.email.isNotEmpty)
                                          'Email: ${profile.email}',
                                        if (profile != null && profile.phone.isNotEmpty)
                                          'Phone: ${profile.phone}',
                                        '',
                                        'Issue:',
                                      ].join('\n');
                                      await Clipboard.setData(ClipboardData(text: message));
                                      if (context.mounted) {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          const SnackBar(content: Text('Support message copied')),
                                        );
                                      }
                                    },
                                    icon: const Icon(CupertinoIcons.envelope, size: 16),
                                    label: const Text('Copy Support Msg'),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),
                        _buildSectionHeader('Account'),
                        const SizedBox(height: 8),
                        _buildSettingsTile(
                          context,
                          icon: CupertinoIcons.person_circle,
                          title: 'Edit Profile',
                          subtitle: 'Manage your personal information',
                          onTap: () {
                            Navigator.of(context, rootNavigator: true).push(
                              AppRoutes.slide(const ProviderProfileTab()),
                            );
                          },
                        ),
                        const SizedBox(height: 12),
                        _buildSettingsTile(
                          context,
                          icon: CupertinoIcons.lock_shield,
                          title: 'Security',
                          subtitle: 'Password and authentication',
                          onTap: () {
                             ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Security settings are managed by your sign-in method.')), 
                            );
                          },
                        ),
                        
                        const SizedBox(height: 24),
                        _buildSectionHeader('Preferences'),
                        const SizedBox(height: 8),
                        _buildSettingsTile(
                          context,
                          icon: CupertinoIcons.bell,
                          title: 'Notifications',
                          subtitle: 'Manage push notifications',
                          trailing: CupertinoSwitch(
                            value: notificationsEnabled,
                            onChanged: (val) async {
                              await service.updateProfile(
                                providerId: providerId,
                                notificationsEnabled: val,
                              );
                            },
                            activeTrackColor: DesignTokens.primary,
                          ),
                        ),
                        
                        const SizedBox(height: 24),
                        _buildSectionHeader('Support'),
                        const SizedBox(height: 8),
                        _buildSettingsTile(
                          context,
                          icon: CupertinoIcons.question_circle,
                          title: 'Help Center',
                          onTap: () {
                            Navigator.of(context, rootNavigator: true).push(
                              AppRoutes.slide(const HelpSupportPage()),
                            );
                          },
                        ),
                        const SizedBox(height: 12),
                        _buildSettingsTile(
                          context,
                          icon: CupertinoIcons.doc_text,
                          title: 'Terms of Service',
                          onTap: () => _openExternalLink(context, 'https://homigoe.com/terms'),
                        ),
                        
                        const SizedBox(height: 32),
                        SizedBox(
                          width: double.infinity,
                          child: CupertinoButton(
                            color: DesignTokens.error.withValues(alpha: 0.1),
                            child: Text(
                              'Log Out',
                              style: DesignTokens.labelLarge.copyWith(color: DesignTokens.error),
                            ),
                            onPressed: () => _handleLogout(context, ref),
                          ),
                        ),
                        
                        const SizedBox(height: 24),
                        Center(
                          child: Text(
                            'Version 1.0.0',
                            style: DesignTokens.caption.copyWith(color: DesignTokens.textMedium),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        title.toUpperCase(),
        style: DesignTokens.labelSmall.copyWith(
          fontWeight: FontWeight.bold,
          color: DesignTokens.textMedium,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _buildSettingsTile(
    BuildContext context, {
    required IconData icon,
    required String title,
    String? subtitle,
    Widget? trailing,
    VoidCallback? onTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: DesignTokens.surface,
        borderRadius: BorderRadius.circular(12),
        boxShadow: DesignTokens.shadowSm,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: DesignTokens.primary.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: DesignTokens.primary, size: 20),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: DesignTokens.body.copyWith(fontWeight: FontWeight.w600),
                      ),
                      if (subtitle != null) ...[
                        const SizedBox(height: 2),
                        Text(
                            subtitle,
                            style: DesignTokens.bodyMedium.copyWith(color: DesignTokens.textMedium),
                          ),
                      ],
                    ],
                  ),
                ),
                if (trailing != null)
                  trailing
                else
                  Icon(CupertinoIcons.chevron_right, color: DesignTokens.textMedium, size: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _handleLogout(BuildContext context, WidgetRef ref) async {
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Log Out'),
        content: const Text('Are you sure you want to log out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Log Out', style: TextStyle(color: DesignTokens.error)),
          ),
        ],
      ),
    );

    if (shouldLogout == true) {
      await ref.read(authControllerProvider.notifier).signOut();
      if (context.mounted) {
        Navigator.of(context).pushNamedAndRemoveUntil(LoginPage.routeName, (route) => false);
      }
    }
  }
}
