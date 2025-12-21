
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../shared/theme/design_tokens.dart';
import '../../../authentication/domain/providers/auth_providers.dart';
import '../../../profile/presentation/pages/provider_profile_tab.dart';
import '../../../emergency/presentation/pages/emergency_page.dart';
import '../../../services/presentation/pages/provider_service_catalog_page.dart';
import 'help_support_page.dart';
import '../../../referral/presentation/pages/provider_referral_page.dart';

class ProviderMorePage extends ConsumerWidget {
  const ProviderMorePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Note: ProviderProfileDisplayPage is a wrapper we might need if ProviderProfilePage expects args.
    // Assuming ProviderProfilePage works standalone or we wrap it.
    // Based on previous file reads, ProviderProfilePage takes no args but uses internal state/providers.
    
    return Scaffold(
      backgroundColor: DesignTokens.background,
      appBar: AppBar(
        title: const Text('More'),
        backgroundColor: DesignTokens.surface,
        scrolledUnderElevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _MenuItem(
            icon: Icons.person_outline,
            label: 'Profile',
            onTap: () {
               // Navigation logic to Profile
               // Since we are in a tab shell, pushing a page hides the bottom bar typically
               Navigator.of(context).push(
                 MaterialPageRoute(builder: (_) => const ProviderProfileTab()),
               );
            },
          ),
          const SizedBox(height: 16),
          _MenuItem(
            icon: Icons.format_list_bulleted,
            label: 'Service Catalog',
            subtitle: 'Manage your services and prices',
            onTap: () {
               Navigator.of(context).push(
                 MaterialPageRoute(builder: (_) => const ProviderServiceCatalogPage()),
               );
            },
          ),
          const SizedBox(height: 16),
          _MenuItem(
            icon: Icons.card_giftcard,
            label: 'Refer & Earn',
            subtitle: 'Share Homigoe and earn rewards',
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const ProviderReferralPage()),
              );
            },
          ),
           const SizedBox(height: 16),
          _MenuItem(
            icon: Icons.help_outline,
            label: 'Help & Support',
            onTap: () {
               Navigator.of(context).push(
                 MaterialPageRoute(builder: (_) => const HelpSupportPage()),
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
               Navigator.of(context).push(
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
