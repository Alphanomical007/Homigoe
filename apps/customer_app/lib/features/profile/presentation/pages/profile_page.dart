import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../address/presentation/pages/address_list_screen.dart';
import '../../../auth/domain/app_user.dart';
import '../../../auth/presentation/auth_controller.dart';
import '../../../wallet/screens/wallet_screen.dart';
import '../../../referral/presentation/pages/referral_screen.dart';
import '../../domain/models/customer_profile.dart';
import '../controllers/profile_controller.dart';
import 'edit_profile_screen.dart';
import 'manage_addresses_screen.dart';
import 'payment_options_screen.dart';
import '../../../help/presentation/pages/help_center_screen.dart';

class ProfilePage extends ConsumerStatefulWidget {
  const ProfilePage({super.key});

  @override
  ConsumerState<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends ConsumerState<ProfilePage> {
  @override
  Widget build(BuildContext context) {
    final AsyncValue<CustomerProfile?> profileAsync = ref.watch(profileControllerProvider);
    final AppUser? user = ref.watch(authControllerProvider).maybeWhen(
          authenticated: (AppUser appUser) => appUser,
          orElse: () => null,
        );

    // DEBUG: Log profile state
    debugPrint('🟣 ProfilePage build - profileAsync state: ${profileAsync.runtimeType}');
    profileAsync.when(
      loading: () => debugPrint('🟣 Profile is LOADING'),
      error: (e, st) => debugPrint('🟣 Profile has ERROR: $e'),
      data: (profile) => debugPrint('🟣 Profile has DATA: ${profile?.displayName ?? "null"}'),
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        actions: <Widget>[
          IconButton(
            tooltip: 'Refresh',
            icon: const Icon(Icons.refresh),
            onPressed: profileAsync.isLoading
                ? null
                : () => ref.read(profileControllerProvider.notifier).refresh(),
          ),
          IconButton(
            tooltip: 'Sign out',
            icon: const Icon(Icons.logout_rounded),
            onPressed: () => ref.read(authControllerProvider.notifier).signOut(),
          ),
        ],
      ),
      body: SafeArea(
        child: profileAsync.when(
          loading: () => const _FullScreenLoader(),
          error: (Object error, StackTrace stackTrace) => _ProfileError(
            message: error.toString(),
            onRetry: () => ref.read(profileControllerProvider.notifier).refresh(),
          ),
          data: (CustomerProfile? profile) {
            if (profile == null) {
              return const _ProfileEmptyState();
            }

            return _ProfileContent(
              profile: profile,
              email: user?.email ?? profile.email,
              onRefresh: () => ref.read(profileControllerProvider.notifier).refresh(),
              onEditProfile: () => _showEditProfileSheet(context, profile),
              userId: user?.uid,
            );
          },
        ),
      ),
    );
  }

  Future<void> _showEditProfileSheet(BuildContext pageContext, CustomerProfile profile) async {
    final TextEditingController nameController = TextEditingController(text: profile.displayName ?? '');
    final TextEditingController phoneController = TextEditingController(text: profile.phoneNumber ?? '');
    final TextEditingController photoController = TextEditingController(text: profile.photoUrl ?? '');
    final GlobalKey<FormState> formKey = GlobalKey<FormState>();
    bool isSaving = false;

    final bool? didSave = await showModalBottomSheet<bool>(
      context: pageContext,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (BuildContext sheetContext) {
        return Padding(
          padding: EdgeInsets.only(
            left: 24,
            right: 24,
            bottom: MediaQuery.of(sheetContext).viewInsets.bottom + 24,
            top: 24,
          ),
          child: StatefulBuilder(
            builder: (BuildContext bottomSheetContext, StateSetter setModalState) {
              return Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        const Text(
                          'Edit personal details',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () => Navigator.of(bottomSheetContext).pop(false),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: nameController,
                      decoration: const InputDecoration(
                        labelText: 'Full name',
                        prefixIcon: Icon(Icons.person_outline),
                      ),
                      textCapitalization: TextCapitalization.words,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: phoneController,
                      decoration: const InputDecoration(
                        labelText: 'Phone number',
                        prefixIcon: Icon(Icons.phone_rounded),
                      ),
                      keyboardType: TextInputType.phone,
                      validator: (String? value) {
                        if (value == null || value.isEmpty) {
                          return null;
                        }
                        if (value.length < 8) {
                          return 'Please enter a valid phone number';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: photoController,
                      decoration: const InputDecoration(
                        labelText: 'Profile photo URL',
                        prefixIcon: Icon(Icons.link_outlined),
                      ),
                      keyboardType: TextInputType.url,
                      validator: (String? value) {
                        if (value == null || value.isEmpty) {
                          return null;
                        }
                        final Uri? uri = Uri.tryParse(value);
                        if (uri == null || !uri.hasScheme || !uri.hasAuthority) {
                          return 'Please provide a valid URL';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 24),
                    FilledButton(
                      onPressed: isSaving
                          ? null
                          : () async {
                              if (!formKey.currentState!.validate()) {
                                return;
                              }
                              setModalState(() => isSaving = true);
                              await ref.read(profileControllerProvider.notifier).updatePersonalInfo(
                                    displayName: nameController.text.trim().isEmpty
                                        ? null
                                        : nameController.text.trim(),
                                    phoneNumber: phoneController.text.trim().isEmpty
                                        ? null
                                        : phoneController.text.trim(),
                                    photoUrl: photoController.text.trim().isEmpty
                                        ? null
                                        : photoController.text.trim(),
                                  );
                              if (!pageContext.mounted) {
                                return;
                              }
                              final AsyncValue<CustomerProfile?> latest = ref.read(profileControllerProvider);
                              final Object? error = latest.whenOrNull(error: (Object error, StackTrace _) => error);
                              if (error != null) {
                                setModalState(() => isSaving = false);
                                ScaffoldMessenger.of(pageContext).showSnackBar(
                                  SnackBar(content: Text('Could not update profile: $error')),
                                );
                              } else {
                                Navigator.of(pageContext).pop(true);
                              }
                            },
                      child: isSaving
                          ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
                          : const Text('Save changes'),
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );

    nameController.dispose();
    phoneController.dispose();
    photoController.dispose();

    if (didSave == true && pageContext.mounted) {
      ScaffoldMessenger.of(pageContext).showSnackBar(
        const SnackBar(content: Text('Profile updated successfully')),
      );
    }
  }

}

class _ProfileContent extends StatelessWidget {
  const _ProfileContent({
    required this.profile,
    required this.email,
    required this.onRefresh,
    required this.onEditProfile,
    this.userId,
  });

  final CustomerProfile profile;
  final String email;
  final Future<void> Function() onRefresh;
  final VoidCallback onEditProfile;
  final String? userId;

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 24, 16, 120),
        children: <Widget>[
          _ProfileHeaderCard(
            profile: profile,
            email: email,
            onEdit: onEditProfile,
          ),
          const SizedBox(height: 16),
          _ContactCard(profile: profile, email: email),
          const SizedBox(height: 16),
          _QuickActionsSection(userId: userId),
          const SizedBox(height: 16),
          _AddressNavigationCard(addressCount: profile.addresses.length),
          const SizedBox(height: 16),
          const _ProfileMenuSection(),
        ],
      ),
    );
  }
}

class _ProfileHeaderCard extends StatelessWidget {
  const _ProfileHeaderCard({required this.profile, required this.email, required this.onEdit});

  final CustomerProfile profile;
  final String email;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final TextTheme textTheme = theme.textTheme;

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                CircleAvatar(
                  radius: 38,
                  backgroundColor: theme.colorScheme.primaryContainer,
                  backgroundImage:
                      profile.photoUrl != null && profile.photoUrl!.isNotEmpty ? NetworkImage(profile.photoUrl!) : null,
                  child: (profile.photoUrl == null || profile.photoUrl!.isEmpty)
                      ? Icon(Icons.person_outline, size: 40, color: theme.colorScheme.primary)
                      : null,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        profile.displayName?.isNotEmpty == true ? profile.displayName! : 'Set your name',
                        style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        email,
                        style: textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
                FilledButton.tonal(
                  onPressed: onEdit,
                  child: const Text('Edit'),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: theme.colorScheme.secondaryContainer,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: <Widget>[
                  Icon(Icons.verified_user_outlined, color: theme.colorScheme.secondary),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'Account created',
                          style: textTheme.labelMedium,
                        ),
                        Text(
                          _formatDate(profile.createdAt),
                          style: textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: <Widget>[
                      Text(
                        'Last updated',
                        style: textTheme.labelMedium,
                      ),
                      Text(
                        _formatDate(profile.updatedAt),
                        style: textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  static String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  }
}

class _ContactCard extends StatelessWidget {
  const _ContactCard({required this.profile, required this.email});

  final CustomerProfile profile;
  final String email;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text('Contact information', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 16),
            _InfoRow(
              icon: Icons.email_outlined,
              label: 'Email',
              value: email,
            ),
            const SizedBox(height: 12),
            _InfoRow(
              icon: Icons.phone_outlined,
              label: 'Phone number',
              value: profile.phoneNumber?.isNotEmpty == true ? profile.phoneNumber! : 'Add a phone number',
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.label, required this.value});

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Icon(icon, color: theme.colorScheme.primary),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(label, style: theme.textTheme.labelMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
              const SizedBox(height: 4),
              Text(value, style: theme.textTheme.bodyLarge),
            ],
          ),
        ),
      ],
    );
  }
}

/// Card widget providing navigation to the address management feature.
///
/// Displays a ListTile that navigates to the AddressListScreen when tapped.
class _AddressNavigationCard extends StatelessWidget {
  const _AddressNavigationCard({required this.addressCount});

  final int addressCount;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 12,
        ),
        leading: CircleAvatar(
          backgroundColor: theme.colorScheme.primaryContainer,
          child: Icon(
            Icons.location_on_outlined,
            color: theme.colorScheme.primary,
          ),
        ),
        title: Text(
          'My Addresses',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Text(
          addressCount == 0
              ? 'No saved addresses'
              : '$addressCount saved ${addressCount == 1 ? 'address' : 'addresses'}',
          style: theme.textTheme.bodyMedium,
        ),
        trailing: Icon(
          Icons.chevron_right,
          color: theme.colorScheme.onSurfaceVariant,
        ),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const AddressListScreen(),
            ),
          );
        },
      ),
    );
  }
}

/// Quick action buttons section for Wallet, Refer & Earn, etc.
class _QuickActionsSection extends StatelessWidget {
  const _QuickActionsSection({this.userId});

  final String? userId;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
          child: Text(
            'Quick Actions',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: _QuickActionCard(
                icon: Icons.account_balance_wallet,
                label: 'Wallet',
                gradient: LinearGradient(
                  colors: [
                    theme.colorScheme.primary,
                    theme.colorScheme.primary.withValues(alpha: 0.7),
                  ],
                ),
                onTap: userId != null
                    ? () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (context) => WalletScreen(userId: userId!),
                          ),
                        )
                    : null,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _QuickActionCard(
                icon: Icons.card_giftcard,
                label: 'Refer & Earn',
                gradient: LinearGradient(
                  colors: [
                    Colors.green.shade600,
                    Colors.green.shade400,
                  ],
                ),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (context) => const ReferralScreen(),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Individual quick action card widget
class _QuickActionCard extends StatelessWidget {
  const _QuickActionCard({
    required this.icon,
    required this.label,
    required this.gradient,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final Gradient gradient;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          height: 120,
          decoration: BoxDecoration(gradient: gradient),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 40, color: Colors.white),
              const SizedBox(height: 8),
              Text(
                label,
                style: theme.textTheme.titleSmall?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProfileError extends StatelessWidget {
  const _ProfileError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(Icons.error_outline, size: 48, color: theme.colorScheme.error),
            const SizedBox(height: 16),
            Text(
              'Something went wrong',
              style: theme.textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              message,
              style: theme.textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            FilledButton(onPressed: onRetry, child: const Text('Try again')),
          ],
        ),
      ),
    );
  }
}

class _ProfileEmptyState extends StatelessWidget {
  const _ProfileEmptyState();

  @override
  Widget build(BuildContext context) {
    return const _FullScreenLoader();
  }
}

class _FullScreenLoader extends StatelessWidget {
  const _FullScreenLoader();

  @override
  Widget build(BuildContext context) {
    return const Center(child: CircularProgressIndicator());
  }
}

/// Profile Menu Section
/// Displays menu items for various profile-related actions
class _ProfileMenuSection extends StatelessWidget {
  const _ProfileMenuSection();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Column(
        children: [
          _ProfileMenuItem(
            icon: Icons.person_outline,
            title: 'Edit Profile',
            subtitle: 'Update your personal information',
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (context) => const EditProfileScreen(),
                ),
              );
            },
          ),
          Divider(height: 1, color: theme.colorScheme.outlineVariant),
          _ProfileMenuItem(
            icon: Icons.location_on_outlined,
            title: 'Manage Addresses',
            subtitle: 'Add, edit or delete addresses',
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (context) => const ManageAddressesScreen(),
                ),
              );
            },
          ),
          Divider(height: 1, color: theme.colorScheme.outlineVariant),
          _ProfileMenuItem(
            icon: Icons.payment,
            title: 'Payment Options',
            subtitle: 'Manage your payment methods',
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (context) => const PaymentOptionsScreen(),
                ),
              );
            },
          ),
          Divider(height: 1, color: theme.colorScheme.outlineVariant),
          _ProfileMenuItem(
            icon: Icons.help_outline,
            title: 'Help & Support',
            subtitle: 'FAQs, contact us, policies',
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (context) => const HelpCenterScreen(),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

/// Individual menu item widget
class _ProfileMenuItem extends StatelessWidget {
  const _ProfileMenuItem({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 20,
        vertical: 8,
      ),
      leading: CircleAvatar(
        backgroundColor: theme.colorScheme.primaryContainer,
        child: Icon(
          icon,
          color: theme.colorScheme.primary,
        ),
      ),
      title: Text(
        title,
        style: theme.textTheme.titleSmall?.copyWith(
          fontWeight: FontWeight.w600,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: theme.textTheme.bodySmall,
      ),
      trailing: Icon(
        Icons.chevron_right,
        color: theme.colorScheme.onSurfaceVariant,
      ),
      onTap: onTap,
    );
  }
}
