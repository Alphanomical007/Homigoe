import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:customer_app/shared/theme/design_tokens.dart';
import 'package:app_settings/app_settings.dart';
import 'package:geolocator/geolocator.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../data/credential_lock_service.dart';
import 'admin_requests_page.dart';

import '../../domain/models/customer_profile.dart';
import '../../../auth/presentation/auth_controller.dart';
import '../controllers/profile_controller.dart';
import 'edit_profile_screen.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key, required this.profile});

  final CustomerProfile profile;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isAdminUser = profile.email.toLowerCase().contains('admin');
    final width = MediaQuery.sizeOf(context).width;
    final horizontalInset = width >= 1200
      ? 40.0
      : width >= 900
        ? 24.0
        : 16.0;
    final items = <_SettingItem>[
      _SettingItem(
        title: 'Edit Profile',
        subtitle: 'Change your name, description and profile photo',
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => EditProfileScreen(profile: profile)),
        ),
      ),
      _SettingItem(
        title: 'Notification Settings',
        subtitle: 'Define what emails and notifications you want to see',
        onTap: () => _showPreferences(context, ref, profile),
      ),
      _SettingItem(
        title: 'Account Settings',
        subtitle: 'Change your email or delete your account',
        onTap: () => _showAccountSheet(context, ref, profile),
      ),
      _SettingItem(
        title: 'App Permissions',
        subtitle: 'Review notifications and location permissions',
        onTap: () => _showPermissionsDialog(context),
      ),
      if (isAdminUser)
        _SettingItem(
          title: 'Admin Requests Console',
          subtitle: 'Process email and account removal requests',
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const AdminRequestsPage()),
          ),
        ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: ListView.separated(
        padding: EdgeInsets.fromLTRB(horizontalInset, 16, horizontalInset, 16),
        itemCount: items.length,
        separatorBuilder: (_, __) => const Divider(height: 1),
        itemBuilder: (context, index) {
          final item = items[index];
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 980),
              child: ListTile(
                title: Text(item.title, style: DesignTokens.titleMedium.copyWith(fontWeight: FontWeight.w700)),
                subtitle: Text(item.subtitle, style: DesignTokens.bodySmall.copyWith(color: DesignTokens.textMuted)),
                trailing: const Icon(Icons.chevron_right),
                onTap: item.onTap,
              ),
            ),
          );
        },
      ),
    );
  }

  static void _showPreferences(BuildContext context, WidgetRef ref, CustomerProfile profile) {
    bool notificationsEnabled = profile.notificationsEnabled;
    bool emailNotifications = profile.emailNotifications;
    bool smsNotifications = profile.smsNotifications;
    String? selectedLanguage = profile.language;
    String? selectedServiceTime = profile.preferredServiceTime;
    bool? systemNotificationsEnabled;

    final flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(16),
        child: StatefulBuilder(
          builder: (context, setState) => Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (systemNotificationsEnabled == null)
                FutureBuilder<bool?>(
                  future: _fetchSystemNotificationStatus(flutterLocalNotificationsPlugin),
                  builder: (context, snapshot) {
                    if (snapshot.hasData) {
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        if (context.mounted) {
                          setState(() {
                            systemNotificationsEnabled = snapshot.data;
                          });
                        }
                      });
                    }
                    return const SizedBox.shrink();
                  },
                ),
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.onSurfaceVariant.withValues(alpha: 0.4),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text('Notification Settings',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              SwitchListTile(
                title: const Text('Enable Notifications'),
                value: notificationsEnabled,
                onChanged: (val) => setState(() => notificationsEnabled = val),
              ),
              SwitchListTile(
                title: const Text('Email Notifications'),
                value: emailNotifications,
                onChanged: (val) => setState(() => emailNotifications = val),
              ),
              SwitchListTile(
                title: const Text('SMS Notifications'),
                value: smsNotifications,
                onChanged: (val) => setState(() => smsNotifications = val),
              ),
              const SizedBox(height: 8),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('System notifications'),
                subtitle: Text(
                  systemNotificationsEnabled == null
                      ? 'Status unavailable (use system settings on iOS/macOS)'
                      : (systemNotificationsEnabled! ? 'Enabled at OS level' : 'Disabled at OS level'),
                  style: DesignTokens.bodySmall.copyWith(color: DesignTokens.textMuted),
                ),
                trailing: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => AppSettings.openAppSettings(type: AppSettingsType.notification),
                      child: const Text('Open settings'),
                    ),
                    TextButton(
                      onPressed: () async {
                        final granted = await _requestNotificationPermission(flutterLocalNotificationsPlugin);
                        if (context.mounted) {
                          setState(() => systemNotificationsEnabled = granted);
                        }
                      },
                      child: const Text('Request permission'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: selectedLanguage,
                decoration: const InputDecoration(
                  labelText: 'Language',
                  border: OutlineInputBorder(),
                ),
                items: ['English', 'Hindi', 'Tamil', 'Telugu', 'Marathi']
                    .map((l) => DropdownMenuItem(value: l, child: Text(l)))
                    .toList(),
                onChanged: (value) => setState(() => selectedLanguage = value),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: selectedServiceTime,
                decoration: const InputDecoration(
                  labelText: 'Preferred Service Time',
                  border: OutlineInputBorder(),
                ),
                items: ['Morning (6 AM - 12 PM)', 'Afternoon (12 PM - 5 PM)', 'Evening (5 PM - 9 PM)']
                    .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                    .toList(),
                onChanged: (value) => setState(() => selectedServiceTime = value),
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Cancel'),
                  ),
                  const SizedBox(width: DesignTokens.spacing8),
                  ElevatedButton(
                    onPressed: () async {
                      final updatedProfile = profile.copyWith(
                        notificationsEnabled: notificationsEnabled,
                        emailNotifications: emailNotifications,
                        smsNotifications: smsNotifications,
                        language: selectedLanguage,
                        preferredServiceTime: selectedServiceTime,
                        updatedAt: DateTime.now(),
                      );
                      await ref.read(profileControllerProvider.notifier).updateProfile(updatedProfile);
                      if (context.mounted) Navigator.pop(context);
                    },
                    child: const Text('Save'),
                  ),
                ],
              ),
              SizedBox(height: MediaQuery.of(context).viewInsets.bottom),
            ],
          ),
        ),
      ),
    );
  }

  static void _showAccountSheet(BuildContext context, WidgetRef ref, CustomerProfile profile) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Account Settings', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 12),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.email_outlined),
              title: const Text('Change email'),
              subtitle: const Text('Update your account email'),
              onTap: () {
                Navigator.pop(context);
                _showChangeEmailDialog(context, ref, profile);
              },
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.delete_forever, color: Colors.red),
              title: const Text('Delete account'),
              subtitle: const Text('Request account removal'),
              onTap: () {
                Navigator.pop(context);
                _showDeleteDialog(context, ref);
              },
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.logout, color: Colors.red),
              title: const Text('Sign out'),
              onTap: () {
                Navigator.pop(context);
                ref.read(authControllerProvider.notifier).signOut();
              },
            ),
          ],
        ),
      ),
    );
  }

  static Future<void> _showPermissionsDialog(BuildContext context) {
    return showDialog<void>(
      context: context,
      builder: (context) {
        return FutureBuilder<_LocationInfo>(
          future: _loadLocationInfo(),
          builder: (context, snapshot) {
            final locationStatusText = snapshot.hasData
                ? _formatLocationStatus(
                    snapshot.data!.permission,
                    snapshot.data!.servicesEnabled,
                  )
                : 'Checking…';

            return AlertDialog(
              title: const Text('App Permissions'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _PermissionRow(
                    title: 'Notifications',
                    subtitle: 'Control alerts for bookings, reminders, and offers.',
                  ),
                  const SizedBox(height: 12),
                  _PermissionRow(
                    title: 'Location',
                    subtitle: 'Status: $locationStatusText',
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => AppSettings.openAppSettings(type: AppSettingsType.notification),
                  child: const Text('Notification Settings'),
                ),
                TextButton(
                  onPressed: () => AppSettings.openAppSettings(type: AppSettingsType.location),
                  child: const Text('Location Settings'),
                ),
                TextButton(
                  onPressed: () => AppSettings.openAppSettings(),
                  child: const Text('System Settings'),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Close'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  static Future<void> _showChangeEmailDialog(
    BuildContext context,
    WidgetRef ref,
    CustomerProfile profile,
  ) {
    final rootContext = context;
    final emailController = TextEditingController(text: profile.email);
    final passwordController = TextEditingController();
    final providerLabel = _currentProviderLabel();

    return showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Change email'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: emailController,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                labelText: 'New email',
                hintText: 'name@example.com',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: passwordController,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Current password',
              ),
            ),
            const SizedBox(height: 8),
            Text(
              providerLabel == null
                  ? 'We will re-verify your email. Enter the password for this account.'
                  : 'Signed in via $providerLabel. Enter your account password; Google/Apple users may need to set a password first.',
              style: const TextStyle(fontSize: 12),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              final newEmail = emailController.text.trim();
              final password = passwordController.text;
              if (newEmail.isEmpty || newEmail == profile.email) {
                ScaffoldMessenger.of(rootContext).showSnackBar(
                  const SnackBar(content: Text('Enter a different email.')),
                );
                return;
              }
              if (password.isEmpty) {
                ScaffoldMessenger.of(rootContext).showSnackBar(
                  const SnackBar(content: Text('Enter your current password.')),
                );
                return;
              }

              try {
                await ref
                    .read(credentialLockServiceProvider)
                    .assertNotLocked(value: newEmail, type: CredentialLockType.email);

                await ref
                    .read(authControllerProvider.notifier)
                    .updateEmailWithPassword(newEmail: newEmail, password: password);

                final updatedProfile = profile.copyWith(email: newEmail, updatedAt: DateTime.now());
                await ref.read(profileControllerProvider.notifier).updateProfile(updatedProfile);

                if (!dialogContext.mounted) return;
                Navigator.pop(dialogContext);
                ScaffoldMessenger.of(rootContext).showSnackBar(
                  const SnackBar(content: Text('Check your inbox to verify the new email.')),
                );
              } catch (e) {
                ScaffoldMessenger.of(rootContext).showSnackBar(
                  SnackBar(content: Text('Could not update email: $e')),
                );
              }
            },
            child: const Text('Submit'),
          ),
        ],
      ),
    );
  }

  static Future<_LocationInfo> _loadLocationInfo() async {
    final servicesEnabled = await Geolocator.isLocationServiceEnabled();
    final permission = await Geolocator.checkPermission();
    return _LocationInfo(servicesEnabled: servicesEnabled, permission: permission);
  }

  static String _formatLocationStatus(LocationPermission status, bool servicesEnabled) {
    if (!servicesEnabled) return 'Location services disabled';
    switch (status) {
      case LocationPermission.deniedForever:
        return 'Denied forever';
      case LocationPermission.denied:
        return 'Denied';
      case LocationPermission.unableToDetermine:
        return 'Unknown';
      case LocationPermission.whileInUse:
        return 'While in use';
      case LocationPermission.always:
        return 'Always';
    }
  }

  static Future<bool?> _fetchSystemNotificationStatus(
    FlutterLocalNotificationsPlugin plugin,
  ) async {
    try {
      final android = plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
      if (android != null) {
        return android.areNotificationsEnabled();
      }
      // iOS/macOS: API not exposed here; return null to indicate unknown.
      return null;
    } catch (_) {
      return null;
    }
  }

  static Future<bool?> _requestNotificationPermission(
    FlutterLocalNotificationsPlugin plugin,
  ) async {
    try {
      final android = plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
      if (android != null) {
        return android.requestNotificationsPermission();
      }

      final ios = plugin.resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>();
      if (ios != null) {
        final granted = await ios.requestPermissions(alert: true, badge: true, sound: true);
        return granted ?? false;
      }

      final macos = plugin.resolvePlatformSpecificImplementation<MacOSFlutterLocalNotificationsPlugin>();
      if (macos != null) {
        final granted = await macos.requestPermissions(alert: true, badge: true, sound: true);
        return granted ?? false;
      }

      return null;
    } catch (_) {
      return null;
    }
  }

  static String? _currentProviderLabel() {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return null;
    final providers = user.providerData.map((p) => p.providerId).toList();
    if (providers.contains('google.com')) return 'Google';
    if (providers.contains('apple.com')) return 'Apple';
    if (providers.contains('password')) return 'Email/Password';
    return providers.isNotEmpty ? providers.first : null;
  }

  static Future<void> _showDeleteDialog(BuildContext context, WidgetRef ref) {
    final rootContext = context;
    final reasonController = TextEditingController();
    return showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete account'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Submit a removal request. Our team will review and confirm via email.'),
            const SizedBox(height: 12),
            TextField(
              controller: reasonController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Reason (optional)',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              try {
                await ref
                    .read(profileControllerProvider.notifier)
                    .submitAccountDeletionRequest(reasonController.text.trim());
                if (!dialogContext.mounted) return;
                Navigator.pop(dialogContext);
                ScaffoldMessenger.of(rootContext).showSnackBar(
                  const SnackBar(content: Text('Account deletion request submitted.')),
                );
              } catch (e) {
                ScaffoldMessenger.of(rootContext).showSnackBar(
                  SnackBar(content: Text('Could not submit request: $e')),
                );
              }
            },
            child: const Text('Submit'),
          ),
        ],
      ),
    );
  }
}

class _SettingItem {
  const _SettingItem({required this.title, required this.subtitle, required this.onTap});
  final String title;
  final String subtitle;
  final VoidCallback onTap;
}

class _PermissionRow extends StatelessWidget {
  const _PermissionRow({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: DesignTokens.titleSmall.copyWith(fontWeight: FontWeight.w700)),
        const SizedBox(height: 4),
        Text(subtitle, style: DesignTokens.bodySmall.copyWith(color: DesignTokens.textMuted)),
      ],
    );
  }
}

class _LocationInfo {
  const _LocationInfo({required this.servicesEnabled, required this.permission});
  final bool servicesEnabled;
  final LocationPermission permission;
}
