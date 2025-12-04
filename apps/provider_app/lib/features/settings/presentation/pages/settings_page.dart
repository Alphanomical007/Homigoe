import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../shared/theme/app_text_styles.dart';
import '../../../authentication/domain/providers/auth_providers.dart';
import '../../../authentication/presentation/pages/login_page.dart';
import '../../../profile/data/services/provider_profile_service.dart';
import '../../../profile/domain/models/provider_profile.dart';

class SettingsPage extends ConsumerWidget {
  static const routeName = '/settings';
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final providerId = ref.watch(currentProviderIdProvider);
    final service = ProviderProfileService();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.textPrimary,
        title: Text('Settings', style: AppTextStyles.h6.copyWith(fontWeight: FontWeight.w600)),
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
                        _buildSectionHeader('Account'),
                        const SizedBox(height: 8),
                        _buildSettingsTile(
                          context,
                          icon: CupertinoIcons.person_circle,
                          title: 'Edit Profile',
                          subtitle: 'Manage your personal information',
                          onTap: () {
                            // Navigate to profile edit or profile tab
                            // For now, just show a snackbar or pop back to profile tab if accessible
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Go to Profile tab to edit your profile')),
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
                              const SnackBar(content: Text('Security settings coming soon')),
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
                            activeTrackColor: AppColors.primary,
                          ),
                        ),
                        
                        const SizedBox(height: 24),
                        _buildSectionHeader('Support'),
                        const SizedBox(height: 8),
                        _buildSettingsTile(
                          context,
                          icon: CupertinoIcons.question_circle,
                          title: 'Help Center',
                          onTap: () {},
                        ),
                        const SizedBox(height: 12),
                        _buildSettingsTile(
                          context,
                          icon: CupertinoIcons.doc_text,
                          title: 'Terms of Service',
                          onTap: () {},
                        ),
                        
                        const SizedBox(height: 32),
                        SizedBox(
                          width: double.infinity,
                          child: CupertinoButton(
                            color: AppColors.error.withValues(alpha: 0.1),
                            child: Text(
                              'Log Out',
                              style: AppTextStyles.buttonLarge.copyWith(color: AppColors.error),
                            ),
                            onPressed: () => _handleLogout(context, ref),
                          ),
                        ),
                        
                        const SizedBox(height: 24),
                        Center(
                          child: Text(
                            'Version 1.0.0',
                            style: AppTextStyles.caption.copyWith(color: AppColors.textSecondary),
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
        style: AppTextStyles.caption.copyWith(
          fontWeight: FontWeight.bold,
          color: AppColors.textSecondary,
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
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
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
                    color: AppColors.primary.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: AppColors.primary, size: 20),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: AppTextStyles.bodyLarge.copyWith(fontWeight: FontWeight.w600),
                      ),
                      if (subtitle != null) ...[
                        const SizedBox(height: 2),
                        Text(
                          subtitle,
                          style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary),
                        ),
                      ],
                    ],
                  ),
                ),
                if (trailing != null)
                  trailing
                else
                  Icon(CupertinoIcons.chevron_right, color: AppColors.textSecondary, size: 16),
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
            child: const Text('Log Out', style: TextStyle(color: AppColors.error)),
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
