
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../shared/theme/design_tokens.dart';
import '../../../authentication/domain/providers/auth_providers.dart';
import '../../../profile/presentation/pages/provider_profile_tab.dart';
import '../../../emergency/presentation/pages/emergency_page.dart';
import '../../../services/presentation/pages/provider_service_catalog_page.dart';
import '../../../shell/presentation/controllers/provider_shell_controller.dart';
import 'help_support_page.dart';
import '../../../referral/presentation/pages/provider_referral_page.dart';
import 'partner_club_page.dart';
import 'floating_cash_page.dart';
import 'reusable_bags_page.dart';
import 'login_history_page.dart';
import 'ways_to_earn_page.dart';
import 'wrong_action_page.dart';
import 'settings_page.dart';

class ProviderMorePage extends ConsumerWidget {
  const ProviderMorePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Note: ProviderProfileDisplayPage is a wrapper we might need if ProviderProfilePage expects args.
    // Assuming ProviderProfilePage works standalone or we wrap it.
    // Based on previous file reads, ProviderProfilePage takes no args but uses internal state/providers.
    
    final providerId = ref.watch(currentProviderIdProvider);

    final double bottomObstruction = MediaQuery.of(context).padding.bottom +
        70 +
        16 +
        DesignTokens.spacing12 +
        200 +
        24;

    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      backgroundColor: DesignTokens.background,
      appBar: AppBar(
        title: const Text('More'),
        backgroundColor: DesignTokens.surface,
        scrolledUnderElevation: 0,
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + bottomObstruction),
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: colorScheme.primaryContainer.withValues(alpha: 0.55),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: colorScheme.outlineVariant.withValues(alpha: 0.35),
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: colorScheme.primary,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.grid_view_rounded,
                    color: colorScheme.onPrimary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Partner menu',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w900,
                          color: colorScheme.onPrimaryContainer,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Manage your account, shifts, earnings and support.',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onPrimaryContainer.withValues(alpha: 0.85),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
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
                icon: const Icon(Icons.copy_rounded, size: 18),
                label: const Text('Copy ID'),
              ),
              OutlinedButton.icon(
                onPressed: () {
                  ProviderShellController.tabIndex.value = 3;
                },
                icon: const Icon(Icons.notifications_active_outlined, size: 18),
                label: const Text('Open Alerts'),
              ),
              OutlinedButton.icon(
                onPressed: () {
                  Navigator.of(context, rootNavigator: true).push(
                    MaterialPageRoute(builder: (_) => const SettingsPage()),
                  );
                },
                icon: const Icon(Icons.settings_outlined, size: 18),
                label: const Text('Settings'),
              ),
            ],
          ),
          const SizedBox(height: 16),

          const _SectionHeader(title: 'Account'),
          const SizedBox(height: 10),
          _MenuItem(
            icon: Icons.person_outline,
            label: 'Profile',
            subtitle: 'View and update your details',
            onTap: () {
              Navigator.of(context, rootNavigator: true).push(
                MaterialPageRoute(builder: (_) => const ProviderProfileTab()),
              );
            },
          ),
          const SizedBox(height: 12),
          _MenuItem(
            icon: Icons.auto_graph_rounded,
            label: 'Ways to earn',
            subtitle: 'Incentives, rate card & progress',
            onTap: () {
              Navigator.of(context, rootNavigator: true).push(
                MaterialPageRoute(builder: (_) => const WaysToEarnPage()),
              );
            },
          ),
          const SizedBox(height: 16),

          const _SectionHeader(title: 'Work'),
          const SizedBox(height: 10),
          _MenuItem(
            icon: Icons.format_list_bulleted,
            label: 'Service Catalog',
            subtitle: 'Manage your services and prices',
            onTap: () {
              Navigator.of(context, rootNavigator: true).push(
                MaterialPageRoute(
                  builder: (_) => const ProviderServiceCatalogPage(),
                ),
              );
            },
          ),
          const SizedBox(height: 16),
          _MenuItem(
            icon: Icons.card_giftcard,
            label: 'Refer & Earn',
            subtitle: 'Share Homigoe and earn rewards',
            onTap: () {
              Navigator.of(context, rootNavigator: true).push(
                MaterialPageRoute(builder: (_) => const ProviderReferralPage()),
              );
            },
          ),
          const SizedBox(height: 16),
          _MenuItem(
            icon: Icons.workspace_premium_outlined,
            label: 'Partner club',
            subtitle: 'Perks & partner benefits',
            onTap: () {
              Navigator.of(context, rootNavigator: true).push(
                MaterialPageRoute(builder: (_) => const PartnerClubPage()),
              );
            },
          ),
          const SizedBox(height: 16),
          _MenuItem(
            icon: Icons.report_gmailerrorred_outlined,
            label: 'Wrong action',
            subtitle: 'Report issues with orders or tasks',
            onTap: () {
              Navigator.of(context, rootNavigator: true).push(
                MaterialPageRoute(builder: (_) => const WrongActionPage()),
              );
            },
          ),
          const SizedBox(height: 16),

          const _SectionHeader(title: 'Support'),
          const SizedBox(height: 10),
          _MenuItem(
            icon: Icons.help_outline,
            label: 'Help & Support',
            subtitle: 'FAQs and contact support',
            onTap: () {
              Navigator.of(context, rootNavigator: true).push(
                MaterialPageRoute(builder: (_) => const HelpSupportPage()),
              );
            },
          ),
          const SizedBox(height: 16),
          _MenuItem(
            icon: Icons.chat_bubble_outline_rounded,
            label: 'Message center',
            subtitle: 'Notifications and updates',
            onTap: () {
              ProviderShellController.tabIndex.value = 3;
            },
          ),
          const SizedBox(height: 16),
          _MenuItem(
            icon: Icons.payments_outlined,
            label: 'Floating cash',
            subtitle: 'Know your cash status',
            onTap: () {
              Navigator.of(context, rootNavigator: true).push(
                MaterialPageRoute(builder: (_) => const FloatingCashPage()),
              );
            },
          ),
          const SizedBox(height: 16),
          _MenuItem(
            icon: Icons.shopping_bag_outlined,
            label: 'Reusable bags',
            subtitle: 'Track and manage bags',
            onTap: () {
              Navigator.of(context, rootNavigator: true).push(
                MaterialPageRoute(builder: (_) => const ReusableBagsPage()),
              );
            },
          ),
          const SizedBox(height: 16),
          _MenuItem(
            icon: Icons.manage_history_rounded,
            label: 'Login history',
            subtitle: 'Recent sign-ins on this account',
            onTap: () {
              Navigator.of(context, rootNavigator: true).push(
                MaterialPageRoute(builder: (_) => const LoginHistoryPage()),
              );
            },
          ),
          const SizedBox(height: 16),
          _MenuItem(
            icon: Icons.emergency_share_outlined,
            label: 'Emergency',
            textColor: DesignTokens.error,
            iconColor: DesignTokens.error,
            onTap: () {
              Navigator.of(context, rootNavigator: true).push(
                MaterialPageRoute(builder: (_) => const EmergencyPage()),
              );
            },
          ),
          const Divider(height: 48),
          _MenuItem(
            icon: Icons.logout,
            label: 'Logout',
            textColor: DesignTokens.textMuted,
            iconColor: DesignTokens.textMuted,
            onTap: () {
              ref.read(authRepositoryProvider).signOut();
            },
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;

  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Text(
      title,
      style: theme.textTheme.labelLarge?.copyWith(
        color: theme.colorScheme.onSurfaceVariant,
        fontWeight: FontWeight.w900,
        letterSpacing: 0.2,
      ),
    );
  }
}

class _MenuItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String? subtitle;
  final VoidCallback onTap;
  final Color? textColor;
  final Color? iconColor;

  const _MenuItem({
    required this.icon,
    required this.label,
    this.subtitle,
    required this.onTap,
    this.textColor,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: DesignTokens.surface,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.03),
                blurRadius: 10,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: (iconColor ?? DesignTokens.primary).withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  icon,
                  color: iconColor ?? DesignTokens.primary,
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: DesignTokens.titleMedium.copyWith(
                        color: textColor ?? DesignTokens.textHigh,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: 4),
                       Text(
                        subtitle!,
                        style: DesignTokens.bodySmall.copyWith(
                          color: DesignTokens.textMuted,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right,
                color: DesignTokens.textDisabled,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
