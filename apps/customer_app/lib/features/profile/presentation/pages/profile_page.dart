import 'package:universal_io/io.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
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
import '../../../help/presentation/pages/help_center_screen.dart';
import '../../../notifications/presentation/pages/notification_center_page.dart';
import '../../../../core/utils/image_compression_util.dart';
import 'edit_profile_screen.dart';
import 'manage_addresses_screen.dart';
import 'payment_options_screen.dart';
import 'settings_page.dart';

import '../../../../shared/widgets/cards/modern_card.dart';
/// Comprehensive profile page with extensive user data display
class ProfilePage extends ConsumerStatefulWidget {
  const ProfilePage({super.key});

  @override
  ConsumerState<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends ConsumerState<ProfilePage> {
  bool _requestedBootstrapRefresh = false;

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
              if (user != null && !_requestedBootstrapRefresh) {
                _requestedBootstrapRefresh = true;
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  ref.read(profileControllerProvider.notifier).refresh();
                });
              }

              return Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.account_circle_outlined, size: 56, color: Colors.grey),
                      const SizedBox(height: 12),
                      const Text(
                        'We could not load your profile yet.',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        user == null
                            ? 'Please sign in again to continue.'
                            : 'Tap retry to sync your profile data.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
                      ),
                      const SizedBox(height: 16),
                      FilledButton.icon(
                        onPressed: () => ref.read(profileControllerProvider.notifier).refresh(),
                        icon: const Icon(Icons.refresh),
                        label: const Text('Retry profile load'),
                      ),
                    ],
                  ),
                ),
              );
            }

            _requestedBootstrapRefresh = false;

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

  Future<void> _copyAccountSummary(BuildContext context) async {
    final summary = [
      'Customer: ${profile.displayName ?? 'Not set'}',
      'Email: $email',
      'Phone: ${profile.phoneNumber ?? 'Not set'}',
      'Preferred payment: ${profile.preferredPaymentMethod ?? 'Not set'}',
      'Member since: ${DateFormat('dd MMM yyyy').format(profile.createdAt)}',
      'Customer ID: ${profile.uid}',
    ].join('\n');

    await Clipboard.setData(ClipboardData(text: summary));
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Account summary copied')),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final double completion = _calculateCompletion();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 980),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
          _HeroCard(
            profile: profile,
            email: email,
            onEditProfile: () => _showEditPersonalInfo(context, ref, profile),
            onPhotoTap: () => _handlePhotoUpdate(context, ref),
          ),
          const SizedBox(height: 12),
          _MembershipBanner(
            tier: profile.membershipTier ?? 'Gold',
            onTap: () => _showMembershipSheet(context, profile),
          ),
          const SizedBox(height: 16),
          _QuickSummaryStrip(
            completion: completion,
            loyalty: profile.loyaltyPoints,
            totalSpent: profile.totalSpent,
          ),
          const SizedBox(height: 20),

          _SectionTitle('Service stats'),
          const _StatsRowSpacer(),
          _StatsRow(profile: profile),
          const SizedBox(height: 20),

          _SectionTitle('Wallet & perks'),
          _ListCard(items: [
            _ListEntry(
              icon: Icons.account_balance_wallet_outlined,
              label: 'Wallet',
              value: 'View',
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const WalletScreen()),
              ),
            ),
            _ListEntry(
              icon: Icons.card_giftcard_outlined,
              label: 'Refer & earn',
              value: 'Share and earn rewards',
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const ReferralScreen()),
              ),
            ),
          ]),

          const SizedBox(height: 20),
          _SectionTitle('Service bookings'),
          _ListCard(items: [
            _ListEntry(
              icon: Icons.history_rounded,
              label: 'Your bookings',
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const MyBookingsPage(initialIndex: 1)),
              ),
            ),
            _ListEntry(
              icon: Icons.location_on_outlined,
              label: 'Address book',
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const ManageAddressesScreen()),
              ),
            ),
            _ListEntry(
              icon: Icons.bookmark_border,
              label: 'Saved services',
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const FavoritesScreen()),
              ),
            ),
            _ListEntry(
              icon: Icons.tune_outlined,
              label: 'Service preferences',
              onTap: () => _showEditPreferences(context, ref, profile),
            ),
            _ListEntry(
              icon: Icons.home_repair_service_outlined,
              label: 'On-site service request',
              onTap: () => _showOnSiteServiceRequestSheet(context, profile),
            ),
            _ListEntry(
              icon: Icons.help_center_outlined,
              label: 'Service booking help',
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const HelpCenterScreen()),
              ),
            ),
            _ListEntry(
              icon: Icons.visibility_off_outlined,
              label: 'Hidden providers',
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => _HiddenProvidersPage(userId: profile.uid)),
              ),
            ),
            _ListEntry(
              icon: Icons.store_outlined,
              label: 'Provider updates',
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const NotificationCenterPage()),
              ),
            ),
          ]),

          const SizedBox(height: 20),
          _SectionTitle('Support & more'),
          _ListCard(items: [
            _ListEntry(
              icon: Icons.support_agent,
              label: 'Help & support',
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const HelpCenterScreen()),
              ),
            ),
            _ListEntry(
              icon: Icons.settings_outlined,
              label: 'Settings',
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => SettingsPage(profile: profile)),
              ),
            ),
            _ListEntry(
              icon: Icons.info_outline,
              label: 'Account info',
              onTap: () => _showEditContactInfo(context, ref, profile),
            ),
            _ListEntry(
              icon: Icons.copy_all_outlined,
              label: 'Copy account summary',
              onTap: () => _copyAccountSummary(context),
            ),
            _ListEntry(
              icon: Icons.logout,
              label: 'Logout',
              onTap: () => ref.read(authControllerProvider.notifier).signOut(),
              danger: true,
            ),
          ]),

          const SizedBox(height: 20),
          _SectionTitle('Profile details'),
          _DetailCard(
            title: 'Personal',
            rows: [
              _InfoRow(label: 'Name', value: profile.displayName ?? 'Add your name'),
              _InfoRow(label: 'Email', value: email),
              if (profile.dateOfBirth != null)
                _InfoRow(
                  label: 'Date of birth',
                  value: DateFormat('dd MMM yyyy').format(profile.dateOfBirth!),
                ),
              if (profile.gender != null)
                _InfoRow(label: 'Gender', value: profile.gender!),
            ],
            onTap: () => _showEditPersonalInfo(context, ref, profile),
          ),
          const SizedBox(height: 12),
          _DetailCard(
            title: 'Contact',
            rows: [
              if (profile.phoneNumber != null)
                _InfoRow(label: 'Primary', value: profile.phoneNumber!),
              if (profile.alternatePhone != null)
                _InfoRow(label: 'Alternate', value: profile.alternatePhone!),
              if (profile.emergencyContactName != null)
                _InfoRow(
                  label: 'Emergency',
                  value: '${profile.emergencyContactName} - ${profile.emergencyContactPhone ?? "N/A"}',
                ),
              if (profile.phoneNumber == null && profile.alternatePhone == null && profile.emergencyContactName == null)
                _InfoRow(label: 'Contact', value: 'Add your phone numbers'),
            ],
            onTap: () => _showEditContactInfo(context, ref, profile),
          ),
          const SizedBox(height: 12),
          _DetailCard(
            title: 'Address',
            rows: [
              if (profile.addresses.isNotEmpty)
                _InfoRow(
                  label: profile.addresses.first.label,
                  value:
                      '${profile.addresses.first.line1}${profile.addresses.first.line2?.isNotEmpty == true ? ', ${profile.addresses.first.line2}' : ''}, ${profile.addresses.first.city}',
                )
              else
                _InfoRow(label: 'Address', value: 'Add a default address'),
            ],
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const ManageAddressesScreen()),
            ),
          ),
          const SizedBox(height: 12),
          _DetailCard(
            title: 'Billing',
            rows: [
              _InfoRow(
                label: 'Preferred payment',
                value: profile.preferredPaymentMethod ?? 'Add payment method',
              ),
              _InfoRow(
                label: 'GST',
                value: profile.gstNumber ?? 'Add GST number',
              ),
              _InfoRow(
                label: 'PAN',
                value: profile.panNumber ?? 'Add PAN',
              ),
            ],
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const PaymentOptionsScreen()),
            ),
          ),
          const SizedBox(height: 12),
          _DetailCard(
            title: 'Preferences',
            rows: [
              _InfoRow(
                label: 'Notifications',
                value: profile.notificationsEnabled ? 'Enabled' : 'Disabled',
                valueColor: profile.notificationsEnabled ? DesignTokens.success : DesignTokens.error,
              ),
              _InfoRow(
                label: 'Email alerts',
                value: profile.emailNotifications ? 'On' : 'Off',
              ),
              _InfoRow(
                label: 'SMS alerts',
                value: profile.smsNotifications ? 'On' : 'Off',
              ),
              _InfoRow(
                label: 'Language',
                value: profile.language ?? 'English',
              ),
              _InfoRow(
                label: 'Service time',
                value: profile.preferredServiceTime ?? 'Anytime',
              ),
            ],
            onTap: () => _showEditPreferences(context, ref, profile),
          ),

          const SizedBox(height: 20),
          _SectionTitle('Account info'),
          _DetailCard(
            title: 'Status',
            rows: [
              _InfoRow(
                label: 'Member since',
                value: DateFormat('dd MMM yyyy').format(profile.createdAt),
              ),
              if (profile.lastBookingDate != null)
                _InfoRow(
                  label: 'Last booking',
                  value: DateFormat('dd MMM yyyy').format(profile.lastBookingDate!),
                ),
              _InfoRow(
                label: 'Account',
                value: profile.isActive ? 'Active' : 'Inactive',
                valueColor: profile.isActive ? DesignTokens.success : DesignTokens.error,
              ),
              if (profile.referralCode != null)
                _InfoRow(label: 'Referral code', value: profile.referralCode!),
            ],
          ),

          const SizedBox(height: 20),
          _SectionTitle('Gift cards'),
          _ListCard(items: [
            _ListEntry(
              icon: Icons.card_giftcard,
              label: 'Buy Gift Card',
              onTap: () => _showBuyGiftCardSheet(context, profile),
            ),
            _ListEntry(
              icon: Icons.redeem_outlined,
              label: 'Claim Gift Card',
              onTap: () => _showClaimGiftCardSheet(context, profile),
            ),
          ]),

          const SizedBox(height: 20),
          _SectionTitle('Business & enterprise'),
          _ListCard(items: [
            _ListEntry(
              icon: Icons.apartment_outlined,
              label: 'For businesses',
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const _EnterprisePage(type: _EnterpriseType.employer)),
              ),
            ),
            _ListEntry(
              icon: Icons.badge_outlined,
              label: 'For team members',
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const _EnterprisePage(type: _EnterpriseType.employee)),
              ),
            ),
          ]),

          const SizedBox(height: 20),
          _SectionTitle('Impact & rewards'),
          _ListCard(items: [
            _ListEntry(
              icon: Icons.volunteer_activism_outlined,
              label: 'Your impact',
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => _ImpactPage(profile: profile)),
              ),
            ),
            _ListEntry(
              icon: Icons.receipt_long_outlined,
              label: 'Get donation receipt',
              onTap: () => _requestDonationReceipt(context, profile),
            ),
            _ListEntry(
              icon: Icons.card_membership_outlined,
              label: 'Memberships & rewards',
              value: profile.membershipTier ?? 'Gold',
              onTap: () => _showMembershipSheet(context, profile),
            ),
          ]),
          const SizedBox(height: 24),
        ],
          ),
        ),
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
          builder: (context, setState) => SingleChildScrollView(
            child: Column(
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
      ),
    );
  }

  static void _showMembershipSheet(BuildContext context, CustomerProfile profile) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        final double bottomPadding = MediaQuery.of(context).viewInsets.bottom;
        return Padding(
          padding: EdgeInsets.fromLTRB(16, 12, 16, 12 + bottomPadding),
          child: SingleChildScrollView(
            child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.onSurfaceVariant.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              _LoyaltyMembershipCard(profile: profile),
              const SizedBox(height: 12),
              Text(
                'Keep your benefits active',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              Text(
                'Save your billing details and keep your wallet topped up for faster service checkout.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: DesignTokens.textMuted),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: SecondaryButton(
                      text: 'Wallet',
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => const WalletScreen()),
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: DesignTokens.spacing12),
                  Expanded(
                    child: PrimaryButton(
                      text: 'Billing details',
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => const PaymentOptionsScreen()),
                        );
                      },
                    ),
                  ),
                ],
              ),
              SizedBox(height: MediaQuery.of(context).padding.bottom),
            ],
            ),
          ),
        );
      },
    );
  }

  static Future<void> _showOnSiteServiceRequestSheet(BuildContext context, CustomerProfile profile) async {
    final TextEditingController serviceController = TextEditingController();
    final TextEditingController notesController = TextEditingController();
    DateTime? preferredDate;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        final bottomInset = MediaQuery.of(context).viewInsets.bottom;
        return Padding(
          padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + bottomInset),
          child: StatefulBuilder(
            builder: (context, setState) {
              return SingleChildScrollView(
                child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.onSurfaceVariant.withValues(alpha: 0.3),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'On-site service request',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: serviceController,
                    decoration: const InputDecoration(
                      labelText: 'What service do you need?',
                      border: OutlineInputBorder(),
                    ),
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: 12),
                  InkWell(
                    onTap: () async {
                      final now = DateTime.now();
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: preferredDate ?? now,
                        firstDate: now,
                        lastDate: now.add(const Duration(days: 365)),
                      );
                      if (picked != null) {
                        setState(() => preferredDate = picked);
                      }
                    },
                    child: InputDecorator(
                      decoration: const InputDecoration(
                        labelText: 'Preferred date',
                        border: OutlineInputBorder(),
                      ),
                      child: Text(
                        preferredDate == null
                            ? 'Select'
                            : DateFormat('dd MMM yyyy').format(preferredDate!),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: notesController,
                    decoration: const InputDecoration(
                      labelText: 'Notes (optional)',
                      border: OutlineInputBorder(),
                    ),
                    maxLines: 3,
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: SecondaryButton(
                          text: 'Cancel',
                          onPressed: () => Navigator.of(context).pop(),
                        ),
                      ),
                      const SizedBox(width: DesignTokens.spacing12),
                      Expanded(
                        child: PrimaryButton(
                          text: 'Submit',
                          onPressed: () async {
                            final service = serviceController.text.trim();
                            if (service.isEmpty) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Please enter a service.')),
                              );
                              return;
                            }

                            try {
                              await FirebaseFirestore.instance.collection('on_site_service_requests').add({
                                'userId': profile.uid,
                                'email': profile.email,
                                'service': service,
                                'notes': notesController.text.trim(),
                                'preferredDate': preferredDate != null ? Timestamp.fromDate(preferredDate!) : null,
                                'createdAt': FieldValue.serverTimestamp(),
                                'status': 'pending',
                              });

                              if (context.mounted) {
                                Navigator.of(context).pop();
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Request submitted.')),
                                );
                              }
                            } catch (e) {
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text('Could not submit request: $e')),
                                );
                              }
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                ],
                ),
              );
            },
          ),
        );
      },
    );
  }

  static Future<void> _showBuyGiftCardSheet(BuildContext context, CustomerProfile profile) async {
    final TextEditingController recipientController = TextEditingController();
    final TextEditingController amountController = TextEditingController(text: '500');
    final TextEditingController messageController = TextEditingController();

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        final bottomInset = MediaQuery.of(context).viewInsets.bottom;
        return Padding(
          padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + bottomInset),
          child: SingleChildScrollView(
            child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Buy Gift Card',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: recipientController,
                decoration: const InputDecoration(
                  labelText: 'Recipient (name / phone / email)',
                  border: OutlineInputBorder(),
                ),
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: amountController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Amount',
                  border: OutlineInputBorder(),
                  prefixText: '₹',
                ),
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: messageController,
                decoration: const InputDecoration(
                  labelText: 'Message (optional)',
                  border: OutlineInputBorder(),
                ),
                maxLines: 2,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: SecondaryButton(
                      text: 'Cancel',
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ),
                  const SizedBox(width: DesignTokens.spacing12),
                  Expanded(
                    child: PrimaryButton(
                      text: 'Continue',
                      onPressed: () async {
                        final recipient = recipientController.text.trim();
                        final amount = int.tryParse(amountController.text.trim());
                        if (recipient.isEmpty || amount == null || amount <= 0) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Enter a valid recipient and amount.')),
                          );
                          return;
                        }

                        try {
                          await FirebaseFirestore.instance.collection('gift_card_purchases').add({
                            'userId': profile.uid,
                            'email': profile.email,
                            'recipient': recipient,
                            'amount': amount,
                            'message': messageController.text.trim(),
                            'createdAt': FieldValue.serverTimestamp(),
                            'status': 'pending',
                          });

                          if (context.mounted) {
                            Navigator.of(context).pop();
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Gift card request created.')),
                            );
                          }
                        } catch (e) {
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Could not create request: $e')),
                            );
                          }
                        }
                      },
                    ),
                  ),
                ],
              ),
            ],
            ),
          ),
        );
      },
    );
  }

  static Future<void> _showClaimGiftCardSheet(BuildContext context, CustomerProfile profile) async {
    final TextEditingController codeController = TextEditingController();
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        final bottomInset = MediaQuery.of(context).viewInsets.bottom;
        return Padding(
          padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + bottomInset),
          child: SingleChildScrollView(
            child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Claim Gift Card',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: codeController,
                decoration: const InputDecoration(
                  labelText: 'Gift card code',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: SecondaryButton(
                      text: 'Cancel',
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ),
                  const SizedBox(width: DesignTokens.spacing12),
                  Expanded(
                    child: PrimaryButton(
                      text: 'Submit',
                      onPressed: () async {
                        final code = codeController.text.trim();
                        if (code.isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Enter a gift card code.')),
                          );
                          return;
                        }

                        try {
                          await FirebaseFirestore.instance.collection('gift_card_claim_requests').add({
                            'userId': profile.uid,
                            'email': profile.email,
                            'code': code,
                            'createdAt': FieldValue.serverTimestamp(),
                            'status': 'pending',
                          });

                          if (context.mounted) {
                            Navigator.of(context).pop();
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Claim request submitted.')),
                            );
                          }
                        } catch (e) {
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Could not submit request: $e')),
                            );
                          }
                        }
                      },
                    ),
                  ),
                ],
              ),
            ],
            ),
          ),
        );
      },
    );
  }

  static Future<void> _requestDonationReceipt(BuildContext context, CustomerProfile profile) async {
    try {
      await FirebaseFirestore.instance.collection('donation_receipt_requests').add({
        'userId': profile.uid,
        'email': profile.email,
        'createdAt': FieldValue.serverTimestamp(),
        'status': 'pending',
      });
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Receipt request submitted.')),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not submit request: $e')),
        );
      }
    }
  }
}



/// Quick glance summary strip
class _QuickSummaryStrip extends StatelessWidget {
  const _QuickSummaryStrip({
    required this.completion,
    required this.loyalty,
    required this.totalSpent,
  });

  final double completion;
  final int loyalty;
  final double totalSpent;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final isCompact = constraints.maxWidth < 520;
        final children = <Widget>[
          _SummaryChip(
            icon: Icons.analytics_outlined,
            label: 'Strength',
            value: '${completion.toInt()}%',
            color: theme.colorScheme.primary,
          ),
          _SummaryChip(
            icon: Icons.stars_outlined,
            label: 'Loyalty',
            value: loyalty > 0 ? loyalty.toString() : 'Earn more',
            color: theme.colorScheme.tertiary,
            subtitle: totalSpent > 0 ? '₹${NumberFormat('#,##0').format(totalSpent)} spent' : null,
          ),
        ];

        if (isCompact) {
          return Column(
            children: [
              children[0],
              const SizedBox(height: 10),
              children[1],
            ],
          );
        }

        return Row(
          children: [
            children[0],
            const SizedBox(width: 10),
            children[1],
          ],
        );
      },
    );
  }
}

class _SummaryChip extends StatelessWidget {
  const _SummaryChip({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
    this.subtitle,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color color;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withValues(alpha: 0.2)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2))],
                  ),
                  child: Icon(icon, color: color, size: 18),
                ),
                const SizedBox(width: 8),
                Text(label, style: DesignTokens.labelSmall.copyWith(fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              value,
              style: DesignTokens.titleLarge.copyWith(fontWeight: FontWeight.w800, color: DesignTokens.textHigh),
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 4),
              Text(
                subtitle!,
                style: DesignTokens.bodySmall.copyWith(color: DesignTokens.textMuted),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({
    required this.profile,
    required this.email,
    this.onEditProfile,
    this.onPhotoTap,
  });

  final CustomerProfile profile;
  final String email;
  final VoidCallback? onEditProfile;
  final VoidCallback? onPhotoTap;

  @override
  Widget build(BuildContext context) {
    Widget avatar = GestureDetector(
      onTap: onPhotoTap,
      child: CircleAvatar(
        radius: 28,
        backgroundColor: DesignTokens.primary.withValues(alpha: 0.15),
        backgroundImage: profile.photoUrl?.isNotEmpty == true ? NetworkImage(profile.photoUrl!) : null,
        child: profile.photoUrl?.isNotEmpty == true
            ? null
            : Text(
                profile.displayName?.isNotEmpty == true
                    ? profile.displayName![0].toUpperCase()
                    : email[0].toUpperCase(),
                style: DesignTokens.titleLarge.copyWith(color: DesignTokens.primary, fontWeight: FontWeight.bold),
              ),
      ),
    );

    Widget details = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          profile.displayName ?? 'Guest User',
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: DesignTokens.titleLarge.copyWith(fontWeight: FontWeight.w800, color: DesignTokens.textHigh),
        ),
        const SizedBox(height: 4),
        Text(
          email,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: DesignTokens.bodyMedium.copyWith(color: DesignTokens.textMuted),
        ),
        const SizedBox(height: 4),
        TextButton.icon(
          onPressed: onEditProfile,
          style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: const Size(0, 30)),
          icon: const Icon(Icons.edit_outlined, size: 16),
          label: const Text('Edit profile'),
        ),
      ],
    );

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 12, offset: Offset(0, 4))],
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth < 360) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                avatar,
                const SizedBox(height: 12),
                details,
              ],
            );
          }

          return Row(
            children: [
              avatar,
              const SizedBox(width: 14),
              Expanded(child: details),
            ],
          );
        },
      ),
    );
  }
}

class _MembershipBanner extends StatelessWidget {
  const _MembershipBanner({required this.tier, required this.onTap});

  final String tier;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF0F0F0F), Color(0xFF1C1C1C)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.workspace_premium, color: Colors.amber, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Renew your $tier membership',
                    style: DesignTokens.titleMedium.copyWith(color: Colors.amber.shade200, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Unlock free delivery, priority slots, and special offers.',
                    style: DesignTokens.bodySmall.copyWith(color: Colors.white70),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: Colors.white70),
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Text(
        title,
        style: DesignTokens.titleMedium.copyWith(fontWeight: FontWeight.w800),
      ),
    );
  }
}

class _ListCard extends StatelessWidget {
  const _ListCard({required this.items});

  final List<_ListEntry> items;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, 4))],
      ),
      child: Column(
        children: [
          for (int i = 0; i < items.length; i++) ...[
            _ListTile(entry: items[i]),
            if (i != items.length - 1)
              Divider(height: 1, color: Colors.grey.shade200, indent: 56, endIndent: 16),
          ],
        ],
      ),
    );
  }
}

class _ListEntry {
  const _ListEntry({
    required this.icon,
    required this.label,
    this.value,
    this.onTap,
    this.danger = false,
  });

  final IconData icon;
  final String label;
  final String? value;
  final VoidCallback? onTap;
  final bool danger;
}

class _ListTile extends StatelessWidget {
  const _ListTile({required this.entry});

  final _ListEntry entry;

  @override
  Widget build(BuildContext context) {
    final Color baseColor = entry.danger ? DesignTokens.error : DesignTokens.textHigh;
    return InkWell(
      onTap: entry.onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: entry.danger ? DesignTokens.error.withValues(alpha: 0.08) : DesignTokens.primary.withValues(alpha: 0.08),
                shape: BoxShape.circle,
              ),
              child: Icon(entry.icon, color: baseColor, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(entry.label, style: DesignTokens.titleMedium.copyWith(fontWeight: FontWeight.w600, color: baseColor)),
                  if (entry.value != null)
                    Text(
                      entry.value!,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: DesignTokens.bodySmall.copyWith(color: DesignTokens.textMuted),
                    ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: DesignTokens.textMuted),
          ],
        ),
      ),
    );
  }
}

enum _EnterpriseType { employer, employee }

class _EnterprisePage extends StatefulWidget {
  const _EnterprisePage({required this.type});

  final _EnterpriseType type;

  @override
  State<_EnterprisePage> createState() => _EnterprisePageState();
}

class _EnterprisePageState extends State<_EnterprisePage> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController orgController = TextEditingController();
  final TextEditingController messageController = TextEditingController();

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    orgController.dispose();
    messageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.type == _EnterpriseType.employer ? 'For businesses' : 'For team members';

    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            ModernCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Contact our team',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Share your details and we will reach out with next steps.',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: DesignTokens.textMuted),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: 'Name', border: OutlineInputBorder()),
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: emailController,
              decoration: const InputDecoration(labelText: 'Email', border: OutlineInputBorder()),
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: phoneController,
              decoration: const InputDecoration(labelText: 'Phone (optional)', border: OutlineInputBorder()),
              keyboardType: TextInputType.phone,
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: orgController,
              decoration: const InputDecoration(labelText: 'Organization (optional)', border: OutlineInputBorder()),
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: messageController,
              decoration: const InputDecoration(labelText: 'Message (optional)', border: OutlineInputBorder()),
              maxLines: 3,
            ),
            const SizedBox(height: 16),
            PrimaryButton(
              text: 'Submit',
              onPressed: () async {
                final name = nameController.text.trim();
                final email = emailController.text.trim();
                if (name.isEmpty || email.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Name and email are required.')),
                  );
                  return;
                }
                try {
                  await FirebaseFirestore.instance.collection('enterprise_leads').add({
                    'type': widget.type.name,
                    'name': name,
                    'email': email,
                    'phone': phoneController.text.trim(),
                    'organization': orgController.text.trim(),
                    'message': messageController.text.trim(),
                    'createdAt': FieldValue.serverTimestamp(),
                    'status': 'new',
                  });
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Submitted.')),
                    );
                  }
                } catch (e) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Could not submit: $e')),
                    );
                  }
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _ImpactPage extends StatelessWidget {
  const _ImpactPage({required this.profile});

  final CustomerProfile profile;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Your impact')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            ModernCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Summary',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 10),
                  _ImpactRow(label: 'Total bookings', value: profile.totalBookings.toString()),
                  _ImpactRow(label: 'Completed bookings', value: profile.completedBookings.toString()),
                  _ImpactRow(label: 'Loyalty points', value: profile.loyaltyPoints.toString()),
                  _ImpactRow(
                    label: 'Total spent',
                    value: '₹${NumberFormat('#,##0.00').format(profile.totalSpent)}',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            ModernCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Receipts',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'You can request a donation receipt and we will email it to you after verification.',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: DesignTokens.textMuted),
                  ),
                  const SizedBox(height: 12),
                  PrimaryButton(
                    text: 'Request donation receipt',
                    onPressed: () async {
                      try {
                        await FirebaseFirestore.instance.collection('donation_receipt_requests').add({
                          'userId': profile.uid,
                          'email': profile.email,
                          'createdAt': FieldValue.serverTimestamp(),
                          'status': 'pending',
                        });
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Receipt request submitted.')),
                          );
                        }
                      } catch (e) {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Could not submit request: $e')),
                          );
                        }
                      }
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ImpactRow extends StatelessWidget {
  const _ImpactRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(child: Text(label, style: Theme.of(context).textTheme.bodyMedium)),
          const SizedBox(width: 12),
          Text(value, style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}

class _HiddenProvidersPage extends StatefulWidget {
  const _HiddenProvidersPage({required this.userId});

  final String userId;

  @override
  State<_HiddenProvidersPage> createState() => _HiddenProvidersPageState();
}

class _HiddenProvidersPageState extends State<_HiddenProvidersPage> {
  final TextEditingController providerIdController = TextEditingController();

  @override
  void dispose() {
    providerIdController.dispose();
    super.dispose();
  }

  CollectionReference<Map<String, dynamic>> get _collection =>
      FirebaseFirestore.instance.collection('users').doc(widget.userId).collection('hidden_providers');

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Hidden providers')),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  TextField(
                    controller: providerIdController,
                    decoration: const InputDecoration(
                      labelText: 'Provider ID',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  PrimaryButton(
                    text: 'Hide provider',
                    onPressed: () async {
                      final providerId = providerIdController.text.trim();
                      if (providerId.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Enter a provider ID.')),
                        );
                        return;
                      }
                      try {
                        await _collection.doc(providerId).set({
                          'providerId': providerId,
                          'createdAt': FieldValue.serverTimestamp(),
                        });
                        providerIdController.clear();
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Provider hidden.')),
                          );
                        }
                      } catch (e) {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Could not hide provider: $e')),
                          );
                        }
                      }
                    },
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                stream: _collection.orderBy('createdAt', descending: true).snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return Center(child: Text('Error: ${snapshot.error}'));
                  }
                  if (!snapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final docs = snapshot.data!.docs;
                  if (docs.isEmpty) {
                    return const Center(child: Text('No hidden providers.'));
                  }

                  return ListView.separated(
                    itemCount: docs.length,
                    separatorBuilder: (_, __) => const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final doc = docs[index];
                      final providerId = (doc.data()['providerId'] as String?) ?? doc.id;
                      return ListTile(
                        title: Text(providerId),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete_outline),
                          onPressed: () async {
                            try {
                              await _collection.doc(doc.id).delete();
                            } catch (e) {
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text('Could not unhide provider: $e')),
                                );
                              }
                            }
                          },
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.label,
    required this.value,
    this.valueColor,
  });

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              label,
              style: DesignTokens.bodySmall.copyWith(color: DesignTokens.textMuted),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              value,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: DesignTokens.bodyMedium.copyWith(
                color: valueColor ?? DesignTokens.textHigh,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailCard extends StatelessWidget {
  const _DetailCard({required this.title, required this.rows, this.onTap});

  final String title;
  final List<_InfoRow> rows;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return ModernCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                title,
                style: DesignTokens.titleMedium.copyWith(fontWeight: FontWeight.w700),
              ),
              const Spacer(),
              if (onTap != null) const Icon(Icons.edit_outlined, size: 18, color: DesignTokens.textMuted),
            ],
          ),
          const SizedBox(height: 8),
          ...List.generate(rows.length, (index) {
            final row = rows[index];
            return Column(
              children: [
                row,
                if (index != rows.length - 1) Divider(color: Colors.grey.shade200, height: 12),
              ],
            );
          }),
        ],
      ),
    );
  }
}

class _StatsRowSpacer extends StatelessWidget {
  const _StatsRowSpacer();

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}

class _StatsRow extends StatelessWidget {
  const _StatsRow({required this.profile});

  final CustomerProfile profile;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isCompact = constraints.maxWidth < 700;
        if (!isCompact) {
          return Row(
            children: [
              _StatCard(label: 'Total bookings', valueBuilder: _StatValue.total, profile: profile),
              const SizedBox(width: 10),
              _StatCard(label: 'Completed', valueBuilder: _StatValue.completed, profile: profile),
              const SizedBox(width: 10),
              _StatCard(label: 'Rating', valueBuilder: _StatValue.rating, profile: profile),
            ],
          );
        }

        return Column(
          children: [
            Row(
              children: [
                _StatCard(label: 'Total bookings', valueBuilder: _StatValue.total, profile: profile),
                const SizedBox(width: 10),
                _StatCard(label: 'Completed', valueBuilder: _StatValue.completed, profile: profile),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                _StatCard(label: 'Rating', valueBuilder: _StatValue.rating, profile: profile),
                const Spacer(),
              ],
            ),
          ],
        );
      },
    );
  }
}

enum _StatValue { total, completed, rating }

class _StatCard extends StatelessWidget {
  const _StatCard({required this.label, required this.valueBuilder, required this.profile});

  final String label;
  final _StatValue valueBuilder;
  final CustomerProfile profile;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    String value;
    switch (valueBuilder) {
      case _StatValue.total:
        value = profile.totalBookings.toString();
        break;
      case _StatValue.completed:
        value = profile.completedBookings.toString();
        break;
      case _StatValue.rating:
        value = profile.averageRating.toStringAsFixed(1);
        break;
    }

    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: theme.colorScheme.outlineVariant.withValues(alpha: 0.45)),
          boxShadow: [
            BoxShadow(
              color: theme.colorScheme.shadow.withValues(alpha: 0.06),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: DesignTokens.bodySmall.copyWith(color: DesignTokens.textMuted)),
            const SizedBox(height: 6),
            Text(
              value,
              style: DesignTokens.titleLarge.copyWith(fontWeight: FontWeight.w800, color: DesignTokens.textHigh),
            ),
          ],
        ),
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
            children: [
              Expanded(
                child: Column(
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
              ),
              const SizedBox(width: 12),
              const Icon(
                Icons.card_membership,
                color: Colors.white70,
                size: 32,
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Column(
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
                        const Icon(Icons.stars, color: Colors.amber, size: 20),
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
              ),
              const SizedBox(width: 12),
              if (profile.totalSpent > 0)
                Expanded(
                  child: Column(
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
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

