import 'package:universal_io/io.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

import '../../../auth/domain/app_user.dart';
import '../../../auth/presentation/auth_controller.dart';
import '../../../wallet/screens/wallet_screen.dart';
import '../../../referral/presentation/pages/referral_screen.dart';
import '../../domain/models/customer_profile.dart';
import '../controllers/profile_controller.dart';
import 'package:customer_app/shared/theme/design_tokens.dart';
import 'package:customer_app/shared/widgets/buttons/primary_button.dart';
import '../../../favorites/presentation/pages/favorites_screen.dart';
import 'package:customer_app/shared/widgets/buttons/secondary_button.dart';
import 'package:customer_app/features/bookings/presentation/pages/my_bookings_page.dart';
import '../../../../shared/widgets/cards/modern_card.dart';
import '../../../../core/utils/image_compression_util.dart';
import 'edit_profile_screen.dart';
import 'manage_addresses_screen.dart';
import 'payment_options_screen.dart';
import '../../../../shared/widgets/text/section_header.dart';

/// Comprehensive profile page with extensive user data display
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
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (Object error, StackTrace stackTrace) => Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.error_outline, size: 48, color: DesignTokens.error),
                const SizedBox(height: 16),
                Text('Error: ${error.toString()}'),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => ref.read(profileControllerProvider.notifier).refresh(),
                  child: const Text('Retry'),
                ),
              ],
            ),
          ),
          data: (CustomerProfile? profile) {
            if (profile == null) {
              return const Center(child: Text('No profile data'));
            }

            return RefreshIndicator(
              onRefresh: () async => ref.read(profileControllerProvider.notifier).refresh(),
              child: _ComprehensiveProfileContent(
                profile: profile,
                email: user?.email ?? profile.email,
                userId: user?.uid,
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Main content widget with all profile sections
class _ComprehensiveProfileContent extends ConsumerWidget {
  const _ComprehensiveProfileContent({
    required this.profile,
    required this.email,
    this.userId,
  });

  final CustomerProfile profile;
  final String email;
  final String? userId;

  /// Calculate profile completion percentage
  double _calculateCompletion() {
    int completed = 0;
    int total = 18;

    if (profile.displayName?.isNotEmpty ?? false) completed++;
    if (profile.email.isNotEmpty) completed++;
    if (profile.phoneNumber?.isNotEmpty ?? false) completed++;
    if (profile.photoUrl?.isNotEmpty ?? false) completed++;
    if (profile.dateOfBirth != null) completed++;
    if (profile.gender?.isNotEmpty ?? false) completed++;
    if (profile.alternatePhone?.isNotEmpty ?? false) completed++;
    if (profile.emergencyContactName?.isNotEmpty ?? false) completed++;
    if (profile.emergencyContactPhone?.isNotEmpty ?? false) completed++;
    if (profile.addresses.isNotEmpty) completed++;
    if (profile.preferredPaymentMethod?.isNotEmpty ?? false) completed++;
    if (profile.gstNumber?.isNotEmpty ?? false) completed++;
    if (profile.panNumber?.isNotEmpty ?? false) completed++;
    if (profile.language?.isNotEmpty ?? false) completed++;
    if (profile.preferredServiceTime?.isNotEmpty ?? false) completed++;
    completed++; // notificationsEnabled
    completed++; // isVerified
    completed++; // isActive

    return (completed / total) * 100;
  }

  /// Handle photo selection from gallery or camera
  Future<void> _handlePhotoUpdate(BuildContext context, WidgetRef ref) async {
    final picker = ImagePicker();
    
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (context) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Choose from Gallery'),
              onTap: () => Navigator.pop(context, ImageSource.gallery),
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Take a Photo'),
              onTap: () => Navigator.pop(context, ImageSource.camera),
            ),
          ],
        ),
      ),
    );

    if (source == null || !context.mounted) return;

    try {
      final image = await picker.pickImage(
        source: source,
        maxWidth: 1920,
        maxHeight: 1920,
        imageQuality: 90,
      );

      if (image != null && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Compressing and uploading photo...'),
            backgroundColor: Colors.blue,
            duration: Duration(seconds: 2),
          ),
        );
        
        // Compress image before upload to reduce file size
        final imageFile = File(image.path);
        final compressedFile = await ImageCompressionUtil.compressImage(imageFile);
        
        await ref.read(profileControllerProvider.notifier)
          .uploadProfilePhoto(compressedFile);
          
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Profile photo updated!'),
              backgroundColor: Colors.green,
            ),
          );
        }
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with avatar and name
          _ProfileHeaderSection(
            profile: profile,
            onPhotoTap: () => _handlePhotoUpdate(context, ref),
          ),
          const SizedBox(height: 16),

          // Profile Completion Indicator
          _ProfileCompletionCard(completion: _calculateCompletion()),
          const SizedBox(height: 16),

          // Loyalty & Membership
          if (profile.membershipTier != null || profile.loyaltyPoints > 0)
            _LoyaltyMembershipCard(profile: profile),
          if (profile.membershipTier != null || profile.loyaltyPoints > 0)
            const SizedBox(height: 16),

          // Statistics Section
          _StatisticsSection(profile: profile),
          const SizedBox(height: 24),

          // Personal Information Section
          SectionHeader(
            title: 'Personal Information',
            icon: Icons.person_outline,
            onAction: () => _showEditPersonalInfo(context, ref, profile),
            actionIcon: Icons.edit_outlined,
          ),
          const SizedBox(height: 12),
          const SizedBox(height: 12),
          _PersonalInfoCard(
            profile: profile, 
            email: email,
            onTap: () => _showEditPersonalInfo(context, ref, profile),
          ),
          const SizedBox(height: 24),
          const SizedBox(height: 24),

          // Contact Information
          SectionHeader(
            title: 'Contact Information',
            icon: Icons.contact_phone_outlined,
            onAction: () => _showEditContactInfo(context, ref, profile),
            actionIcon: Icons.edit_outlined,
          ),
          const SizedBox(height: 12),
          const SizedBox(height: 12),
          _ContactInfoCard(
            profile: profile,
            onTap: () => _showEditContactInfo(context, ref, profile),
          ),
          const SizedBox(height: 24),
          const SizedBox(height: 24),

          // Single Address Section
          SectionHeader(
            title: 'Service Address',
            icon: Icons.location_on_outlined,
            onAction: () => _showEditAddress(context, ref, profile),
            actionIcon: Icons.edit_outlined,
          ),
          const SizedBox(height: 12),
          const SizedBox(height: 12),
          _SingleAddressCard(
            profile: profile,
            onTap: () => _showEditAddress(context, ref, profile),
          ),
          const SizedBox(height: 24),
          const SizedBox(height: 24),

          // Billing & Payment
          SectionHeader(
            title: 'Billing & Payment',
            icon: Icons.payment_outlined,
            onAction: () => _showEditBilling(context, ref, profile),
            actionIcon: Icons.edit_outlined,
          ),
          const SizedBox(height: 12),
          _BillingInfoCard(
            profile: profile,
            onTap: () => _showEditBilling(context, ref, profile),
          ),
          const SizedBox(height: 24),

          // Preferences
          SectionHeader(
            title: 'Preferences',
            icon: Icons.settings_outlined,
            onAction: () => _showEditPreferences(context, ref, profile),
            actionIcon: Icons.edit_outlined,
          ),
          const SizedBox(height: 12),
          const SizedBox(height: 12),
          _PreferencesCard(
            profile: profile,
            onTap: () => _showEditPreferences(context, ref, profile),
          ),
          const SizedBox(height: 24),
          const SizedBox(height: 24),

          // Quick Actions
          SectionHeader(title: 'Quick Actions', icon: Icons.dashboard_outlined),
          const SizedBox(height: 12),
          _QuickActionTile(
            icon: Icons.history_rounded,
            label: 'Order History',
            subtitle: 'View past and upcoming bookings',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const MyBookingsPage(initialIndex: 1)),
            ),
          ),
          const SizedBox(height: 12),
          _QuickActionsGrid(userId: userId),
          const SizedBox(height: 24),

          // Account Information
          SectionHeader(title: 'Account Information', icon: Icons.info_outline),
          const SizedBox(height: 12),
          _AccountInfoCard(profile: profile),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  static void _showEditPersonalInfo(BuildContext context, WidgetRef ref, CustomerProfile profile) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => EditProfileScreen(profile: profile),
      ),
    );
  }

  static void _showEditContactInfo(BuildContext context, WidgetRef ref, CustomerProfile profile) {
    // Reusing EditProfileScreen as it covers contact info as well
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => EditProfileScreen(profile: profile),
      ),
    );
  }

  static void _showEditAddress(BuildContext context, WidgetRef ref, CustomerProfile profile) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => const ManageAddressesScreen(),
      ),
    );
  }

  static void _showEditBilling(BuildContext context, WidgetRef ref, CustomerProfile profile) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => const PaymentOptionsScreen(),
      ),
    );
  }

  static void _showEditPreferences(BuildContext context, WidgetRef ref, CustomerProfile profile) {
    bool notificationsEnabled = profile.notificationsEnabled;
    bool emailNotifications = profile.emailNotifications;
    bool smsNotifications = profile.smsNotifications;
    String? selectedLanguage = profile.language;
    String? selectedServiceTime = profile.preferredServiceTime;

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
              Text('Edit Preferences',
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
              const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  initialValue: ['English', 'Hindi', 'Tamil', 'Telugu', 'Marathi'].contains(selectedLanguage)
                      ? selectedLanguage
                      : null,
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
                initialValue: ['Morning (6 AM - 12 PM)', 'Afternoon (12 PM - 5 PM)', 'Evening (5 PM - 9 PM)'].contains(selectedServiceTime) ? selectedServiceTime : null,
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
                  SecondaryButton(
                    text: 'Cancel',
                    onPressed: () => Navigator.pop(context),
                  ),
                  const SizedBox(width: DesignTokens.spacing8),
                  PrimaryButton(
                    text: 'Save',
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
}



/// Profile completion indicator card
class _ProfileCompletionCard extends StatelessWidget {
  const _ProfileCompletionCard({required this.completion});

  final double completion;

  Color _getColor() {
    if (completion >= 80) return DesignTokens.success;
    if (completion >= 50) return DesignTokens.warning;
    return DesignTokens.error;
  }

  String _getMessage() {
    if (completion >= 90) return 'Your profile is almost complete!';
    if (completion >= 70) return 'Great! Keep going to complete your profile.';
    if (completion >= 50) return 'You\'re halfway there!';
    return 'Complete your profile to unlock all features.';
  }

  @override
  Widget build(BuildContext context) {
    final color = _getColor();

    return ModernCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.analytics_outlined, color: color, size: 20),
              const SizedBox(width: DesignTokens.spacing8),
              Text(
                'Profile Strength',
                style: DesignTokens.titleSmall.copyWith(
                  fontWeight: FontWeight.bold,
                  color: DesignTokens.textHigh,
                ),
              ),
              const Spacer(),
              Text(
                '${completion.toInt()}%',
                style: DesignTokens.titleMedium.copyWith(
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ],
          ),
          const SizedBox(height: DesignTokens.spacing12),
          ClipRRect(
            borderRadius: BorderRadius.circular(DesignTokens.radiusSm),
            child: LinearProgressIndicator(
              value: completion / 100,
              minHeight: 8,
              backgroundColor: color.withValues(alpha: 0.2),
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),
          const SizedBox(height: DesignTokens.spacing8),
          Text(
            _getMessage(),
            style: DesignTokens.bodySmall.copyWith(
              color: DesignTokens.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}

/// Profile header with avatar and basic info
class _ProfileHeaderSection extends StatelessWidget {
  const _ProfileHeaderSection({
    required this.profile,
    this.onPhotoTap,
  });

  final CustomerProfile profile;
  final VoidCallback? onPhotoTap;

  @override
  Widget build(BuildContext context) {
    return ModernCard(
      child: Column(
        children: [
          Stack(
            children: [
              GestureDetector(
                onTap: onPhotoTap,
                child: CircleAvatar(
                  radius: 50,
                  backgroundColor: DesignTokens.primary.withValues(alpha: 0.1),
                  backgroundImage: profile.photoUrl != null && profile.photoUrl!.isNotEmpty
                      ? NetworkImage(profile.photoUrl!)
                      : null,
                  child: profile.photoUrl == null || profile.photoUrl!.isEmpty
                      ? Text(
                          profile.displayName?.isNotEmpty == true
                              ? profile.displayName![0].toUpperCase()
                              : profile.email[0].toUpperCase(),
                          style: DesignTokens.displayMedium.copyWith(
                            color: DesignTokens.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        )
                      : null,
                ),
              ),
              if (onPhotoTap != null)
                Positioned(
                  bottom: 0,
                  left: 0,
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: DesignTokens.primary,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                    child: const Icon(Icons.camera_alt, color: Colors.white, size: 14),
                  ),
                ),
              if (profile.isVerified)
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: DesignTokens.success,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                    child: const Icon(Icons.verified, color: Colors.white, size: 16),
                  ),
                ),
            ],
          ),
          const SizedBox(height: DesignTokens.spacing16),
          Text(
            profile.displayName ?? 'Guest User',
            style: DesignTokens.titleLarge.copyWith(
              fontWeight: FontWeight.bold,
              color: DesignTokens.textHigh,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: DesignTokens.spacing4),
          Text(
            profile.email,
            style: DesignTokens.bodyMedium.copyWith(
              color: DesignTokens.textMuted,
            ),
            textAlign: TextAlign.center,
          ),
          if (profile.phoneNumber != null) ...[
            const SizedBox(height: DesignTokens.spacing4),
            Text(
              profile.phoneNumber!,
              style: DesignTokens.bodyMedium.copyWith(
                color: DesignTokens.textMuted,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ],
      ),
    );
  }
}

/// Loyalty and membership card
class _LoyaltyMembershipCard extends StatelessWidget {
  const _LoyaltyMembershipCard({required this.profile});

  final CustomerProfile profile;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            theme.colorScheme.primary,
            theme.colorScheme.secondary,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Membership',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: Colors.white70,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    profile.membershipTier ?? 'Bronze',
                    style: theme.textTheme.titleLarge?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              Icon(
                Icons.card_membership,
                color: Colors.white70,
                size: 32,
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Loyalty Points',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: Colors.white70,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(Icons.stars, color: Colors.amber, size: 20),
                      const SizedBox(width: 4),
                      Text(
                        profile.loyaltyPoints.toString(),
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              if (profile.totalSpent > 0)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'Total Spent',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: Colors.white70,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '₹${NumberFormat('#,##0.00').format(profile.totalSpent)}',
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Statistics section
class _StatisticsSection extends StatelessWidget {
  const _StatisticsSection({required this.profile});

  final CustomerProfile profile;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: StatCard(
            icon: Icons.assignment_outlined,
            label: 'Total Bookings',
            value: profile.totalBookings.toString(),
            color: Colors.blue,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: StatCard(
            icon: Icons.check_circle_outline,
            label: 'Completed',
            value: profile.completedBookings.toString(),
            color: Colors.green,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: StatCard(
            icon: Icons.star_outline,
            label: 'Rating',
            value: profile.averageRating.toStringAsFixed(1),
            color: Colors.amber,
          ),
        ),
      ],
    );
  }
}



/// Personal information card
class _PersonalInfoCard extends StatelessWidget {
  const _PersonalInfoCard({
    required this.profile, 
    required this.email,
    this.onTap,
  });

  final CustomerProfile profile;
  final String email;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return ModernCard(
      onTap: onTap,
      child: Column(
        children: [
          _InfoRow(
            icon: Icons.email_outlined,
            label: 'Email',
            value: email,
          ),
          if (profile.dateOfBirth != null) ...[
            const Divider(),
            _InfoRow(
              icon: Icons.cake_outlined,
              label: 'Date of Birth',
              value: DateFormat('dd MMM yyyy').format(profile.dateOfBirth!),
            ),
          ],
          if (profile.gender != null) ...[
            const Divider(),
            _InfoRow(
              icon: Icons.person_outline,
              label: 'Gender',
              value: profile.gender!,
            ),
          ],
        ],
      ),
    );
  }
}

/// Contact information card
class _ContactInfoCard extends StatelessWidget {
  const _ContactInfoCard({
    required this.profile,
    this.onTap,
  });

  final CustomerProfile profile;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return ModernCard(
      onTap: onTap,
      child: Column(
        children: [
          if (profile.phoneNumber != null)
            _InfoRow(
              icon: Icons.phone_outlined,
              label: 'Primary Phone',
              value: profile.phoneNumber!,
            ),
          if (profile.alternatePhone != null) ...[
            const Divider(),
            _InfoRow(
              icon: Icons.phone_android_outlined,
              label: 'Alternate Phone',
              value: profile.alternatePhone!,
            ),
          ],
          if (profile.emergencyContactName != null) ...[
            const Divider(),
            _InfoRow(
              icon: Icons.emergency_outlined,
              label: 'Emergency Contact',
              value: '${profile.emergencyContactName} - ${profile.emergencyContactPhone ?? "N/A"}',
            ),
          ],
          if (profile.phoneNumber == null && profile.alternatePhone == null && profile.emergencyContactName == null)
            Text(
              'No contact information',
              style: DesignTokens.bodyMedium.copyWith(color: DesignTokens.textMuted),
            ),
        ],
      ),
    );
  }
}

/// Single address card
class _SingleAddressCard extends StatelessWidget {
  const _SingleAddressCard({
    required this.profile,
    this.onTap,
  });

  final CustomerProfile profile;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final address = profile.addresses.isNotEmpty ? profile.addresses.first : null;

    return ModernCard(
      onTap: onTap,
      child: address != null
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.home, color: DesignTokens.primary),
                    const SizedBox(width: DesignTokens.spacing8),
                    Text(
                      address.label,
                      style: DesignTokens.titleMedium.copyWith(
                        fontWeight: FontWeight.bold,
                        color: DesignTokens.textHigh,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: DesignTokens.spacing12),
                Text(address.line1, style: DesignTokens.bodyMedium),
                if (address.line2 != null && address.line2!.isNotEmpty)
                  Text(address.line2!, style: DesignTokens.bodyMedium),
                Text(
                  '${address.city}, ${address.state} ${address.postalCode}',
                  style: DesignTokens.bodyMedium,
                ),
                Text(address.country, style: DesignTokens.bodyMedium),
              ],
            )
          : Center(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  'No address added',
                  style: DesignTokens.bodyMedium.copyWith(color: DesignTokens.textMuted),
                ),
              ),
            ),
    );
  }
}

/// Billing information card
class _BillingInfoCard extends StatelessWidget {
  const _BillingInfoCard({
    required this.profile,
    this.onTap,
  });

  final CustomerProfile profile;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final hasAnyBilling = profile.preferredPaymentMethod != null || 
                          profile.gstNumber != null || 
                          profile.panNumber != null;

    final cardContent = Column(
      children: [
        if (profile.preferredPaymentMethod != null)
          _InfoRow(
            icon: Icons.payment,
            label: 'Preferred Payment',
            value: profile.preferredPaymentMethod!,
            iconColor: Colors.green,
          ),
        if (profile.gstNumber != null) ...[
          const Divider(),
          _InfoRow(
            icon: Icons.receipt_outlined,
            label: 'GST Number',
            value: profile.gstNumber!,
            iconColor: Colors.blue,
          ),
        ],
        if (profile.panNumber != null) ...[
          const Divider(),
          _InfoRow(
            icon: Icons.badge_outlined,
            label: 'PAN Number',
            value: profile.panNumber!,
            iconColor: Colors.orange,
          ),
        ],
        if (!hasAnyBilling)
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Icon(
                  Icons.account_balance_wallet_outlined,
                  size: 48,
                  color: DesignTokens.textMuted,
                ),
                const SizedBox(height: DesignTokens.spacing8),
                Text(
                  'No billing information added',
                  style: DesignTokens.bodyMedium.copyWith(
                    color: DesignTokens.textMuted,
                  ),
                ),
                const SizedBox(height: DesignTokens.spacing4),
                Text(
                  'Tap edit to add payment details',
                  style: DesignTokens.bodySmall.copyWith(
                    color: DesignTokens.textMuted,
                  ),
                ),
              ],
            ),
          ),
      ],
    );

    return ModernCard(
       onTap: onTap,
       child: cardContent,
     );
  }
}

/// Preferences card
class _PreferencesCard extends StatelessWidget {
  const _PreferencesCard({
    required this.profile,
    this.onTap,
  });

  final CustomerProfile profile;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return ModernCard(
      onTap: onTap,
      child: Column(
        children: [
          _InfoRow(
            icon: Icons.notifications_outlined,
            label: 'Notifications',
            value: profile.notificationsEnabled ? 'Enabled' : 'Disabled',
            valueColor: profile.notificationsEnabled ? DesignTokens.success : DesignTokens.error,
          ),
          const Divider(),
          _InfoRow(
            icon: Icons.email_outlined,
            label: 'Email Notifications',
            value: profile.emailNotifications ? 'Yes' : 'No',
          ),
          const Divider(),
          _InfoRow(
            icon: Icons.sms_outlined,
            label: 'SMS Notifications',
            value: profile.smsNotifications ? 'Yes' : 'No',
          ),
          if (profile.language != null) ...[
            const Divider(),
            _InfoRow(
              icon: Icons.language_outlined,
              label: 'Language',
              value: profile.language!,
            ),
          ],
          if (profile.preferredServiceTime != null) ...[
            const Divider(),
            _InfoRow(
              icon: Icons.access_time_outlined,
              label: 'Preferred Service Time',
              value: profile.preferredServiceTime!,
            ),
          ],
        ],
      ),
    );
  }
}

/// Quick actions grid
class _QuickActionsGrid extends StatelessWidget {
  const _QuickActionsGrid({this.userId});

  final String? userId;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _QuickActionCard(
                icon: Icons.account_balance_wallet,
                label: 'Wallet',
                onTap: userId != null
                    ? () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const WalletScreen(),
                          ),
                        )
                    : null,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _QuickActionCard(
                icon: Icons.favorite_border,
                label: 'Favorites',
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const FavoritesScreen(),
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _QuickActionCard(
                icon: Icons.card_giftcard,
                label: 'Refer & Earn',
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const ReferralScreen(),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            const Expanded(child: SizedBox()), // Placeholder for balance
          ],
        ),
      ],
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  const _QuickActionCard({
    required this.icon,
    required this.label,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return ModernCard(
      onTap: onTap,
      child: Column(
        children: [
          Icon(icon, size: 32, color: DesignTokens.primary),
          const SizedBox(height: DesignTokens.spacing8),
          Text(
            label,
            style: DesignTokens.bodyMedium.copyWith(
              fontWeight: FontWeight.w600,
              color: DesignTokens.textHigh,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

/// Account information card
class _AccountInfoCard extends StatelessWidget {
  const _AccountInfoCard({required this.profile});

  final CustomerProfile profile;

  @override
  Widget build(BuildContext context) {
    return ModernCard(
      child: Column(
        children: [
          _InfoRow(
            icon: Icons.calendar_today_outlined,
            label: 'Member Since',
            value: DateFormat('dd MMM yyyy').format(profile.createdAt),
          ),
          if (profile.lastBookingDate != null) ...[
            const Divider(),
            _InfoRow(
              icon: Icons.history_outlined,
              label: 'Last Booking',
              value: DateFormat('dd MMM yyyy').format(profile.lastBookingDate!),
            ),
          ],
          if (profile.referralCode != null) ...[
            const Divider(),
            _InfoRow(
              icon: Icons.qr_code_outlined,
              label: 'Referral Code',
              value: profile.referralCode!,
              trailing: IconButton(
                icon: const Icon(Icons.copy, size: 18),
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: profile.referralCode!));
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Referral code copied!')),
                  );
                },
              ),
            ),
          ],
          const Divider(),
          _InfoRow(
            icon: profile.isActive ? Icons.check_circle : Icons.cancel,
            label: 'Account Status',
            value: profile.isActive ? 'Active' : 'Inactive',
            valueColor: profile.isActive ? DesignTokens.success : DesignTokens.error,
          ),
        ],
      ),
    );
  }
}

/// Info row widget
class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    this.valueColor,
    this.trailing,
    this.iconColor,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color? valueColor;
  final Widget? trailing;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 20, color: iconColor ?? DesignTokens.textMuted),
        const SizedBox(width: DesignTokens.spacing12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: DesignTokens.bodySmall.copyWith(
                  color: DesignTokens.textMuted,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: DesignTokens.bodyMedium.copyWith(
                  fontWeight: FontWeight.w500,
                  color: valueColor ?? DesignTokens.textHigh,
                ),
              ),
            ],
          ),
        ),
        if (trailing != null) trailing!,
      ],
    );
  }
}

class _QuickActionTile extends StatelessWidget {
  const _QuickActionTile({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ModernCard(
      onTap: onTap,
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: DesignTokens.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: DesignTokens.primary),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: DesignTokens.titleMedium.copyWith(fontWeight: FontWeight.bold),
                ),
                Text(
                  subtitle,
                  style: DesignTokens.bodySmall.copyWith(color: DesignTokens.textMuted),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, color: DesignTokens.textMuted),
        ],
      ),
    );
  }
}
