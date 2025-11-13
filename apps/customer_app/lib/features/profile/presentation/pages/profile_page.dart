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
import '../../domain/models/saved_address.dart';
import '../controllers/profile_controller.dart';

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
                Icon(Icons.error_outline, size: 48, color: Theme.of(context).colorScheme.error),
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
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 85,
      );

      if (image != null && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Photo selected! Upload feature coming soon.'),
            backgroundColor: Colors.blue,
          ),
        );
        // TODO: Upload to Firebase Storage
        // final photoUrl = await uploadToFirebaseStorage(image.path);
        // await ref.read(profileControllerProvider.notifier)
        //   .updatePersonalInfo(profile.displayName, profile.phoneNumber, photoUrl);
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
          _SectionTitle(
            title: 'Personal Information',
            icon: Icons.person_outline,
            onEdit: () => _showEditPersonalInfo(context, ref, profile),
          ),
          const SizedBox(height: 12),
          _PersonalInfoCard(profile: profile, email: email),
          const SizedBox(height: 24),

          // Contact Information
          _SectionTitle(
            title: 'Contact Information',
            icon: Icons.contact_phone_outlined,
            onEdit: () => _showEditContactInfo(context, ref, profile),
          ),
          const SizedBox(height: 12),
          _ContactInfoCard(profile: profile),
          const SizedBox(height: 24),

          // Single Address Section
          _SectionTitle(
            title: 'Service Address',
            icon: Icons.location_on_outlined,
            onEdit: () => _showEditAddress(context, ref, profile),
          ),
          const SizedBox(height: 12),
          _SingleAddressCard(profile: profile),
          const SizedBox(height: 24),

          // Billing & Payment
          _SectionTitle(
            title: 'Billing & Payment',
            icon: Icons.payment_outlined,
            onEdit: () => _showEditBilling(context, ref, profile),
          ),
          const SizedBox(height: 12),
          _BillingInfoCard(profile: profile),
          const SizedBox(height: 24),

          // Preferences
          _SectionTitle(
            title: 'Preferences',
            icon: Icons.settings_outlined,
            onEdit: () => _showEditPreferences(context, ref, profile),
          ),
          const SizedBox(height: 12),
          _PreferencesCard(profile: profile),
          const SizedBox(height: 24),

          // Quick Actions
          _SectionTitle(title: 'Quick Actions', icon: Icons.dashboard_outlined),
          const SizedBox(height: 12),
          _QuickActionsGrid(userId: userId),
          const SizedBox(height: 24),

          // Account Information
          _SectionTitle(title: 'Account Information', icon: Icons.info_outline),
          const SizedBox(height: 12),
          _AccountInfoCard(profile: profile),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  static void _showEditPersonalInfo(BuildContext context, WidgetRef ref, CustomerProfile profile) {
    final nameController = TextEditingController(text: profile.displayName ?? '');
    final dobController = TextEditingController(
      text: profile.dateOfBirth != null 
          ? DateFormat('yyyy-MM-dd').format(profile.dateOfBirth!) 
          : '',
    );
    String? selectedGender = profile.gender;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          left: 16,
          right: 16,
          top: 16,
          bottom: MediaQuery.of(context).viewInsets.bottom + 16,
        ),
        child: StatefulBuilder(
          builder: (context, setState) => Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Edit Personal Information',
                  style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 16),
              TextField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: 'Full Name',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: dobController,
                decoration: const InputDecoration(
                  labelText: 'Date of Birth (YYYY-MM-DD)',
                  border: OutlineInputBorder(),
                ),
                readOnly: true,
                onTap: () async {
                  final date = await showDatePicker(
                    context: context,
                    initialDate: profile.dateOfBirth ?? DateTime.now(),
                    firstDate: DateTime(1900),
                    lastDate: DateTime.now(),
                  );
                  if (date != null) {
                    dobController.text = DateFormat('yyyy-MM-dd').format(date);
                  }
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: selectedGender,
                decoration: const InputDecoration(
                  labelText: 'Gender',
                  border: OutlineInputBorder(),
                ),
                items: ['Male', 'Female', 'Other', 'Prefer not to say']
                    .map((g) => DropdownMenuItem(value: g, child: Text(g)))
                    .toList(),
                onChanged: (value) {
                  setState(() => selectedGender = value);
                },
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Cancel'),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: () async {
                      final updatedProfile = profile.copyWith(
                        displayName: nameController.text.trim().isEmpty 
                            ? null 
                            : nameController.text.trim(),
                        dateOfBirth: dobController.text.isEmpty
                            ? null
                            : DateTime.tryParse(dobController.text),
                        gender: selectedGender,
                        updatedAt: DateTime.now(),
                      );
                      await ref.read(profileControllerProvider.notifier).updateProfile(updatedProfile);
                      if (context.mounted) Navigator.pop(context);
                    },
                    child: const Text('Save'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  static void _showEditContactInfo(BuildContext context, WidgetRef ref, CustomerProfile profile) {
    final phoneController = TextEditingController(text: profile.phoneNumber ?? '');
    final altPhoneController = TextEditingController(text: profile.alternatePhone ?? '');
    final emergencyNameController = TextEditingController(text: profile.emergencyContactName ?? '');
    final emergencyPhoneController = TextEditingController(text: profile.emergencyContactPhone ?? '');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          left: 16,
          right: 16,
          top: 16,
          bottom: MediaQuery.of(context).viewInsets.bottom + 16,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Edit Contact Information',
                  style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 16),
              TextField(
                controller: phoneController,
                decoration: const InputDecoration(
                  labelText: 'Primary Phone',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.phone),
                ),
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: altPhoneController,
                decoration: const InputDecoration(
                  labelText: 'Alternate Phone',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.phone_outlined),
                ),
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: emergencyNameController,
                decoration: const InputDecoration(
                  labelText: 'Emergency Contact Name',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.person_outline),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: emergencyPhoneController,
                decoration: const InputDecoration(
                  labelText: 'Emergency Contact Phone',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.emergency_outlined),
                ),
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Cancel'),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: () async {
                      final updatedProfile = profile.copyWith(
                        phoneNumber: phoneController.text.trim().isEmpty 
                            ? null 
                            : phoneController.text.trim(),
                        alternatePhone: altPhoneController.text.trim().isEmpty 
                            ? null 
                            : altPhoneController.text.trim(),
                        emergencyContactName: emergencyNameController.text.trim().isEmpty 
                            ? null 
                            : emergencyNameController.text.trim(),
                        emergencyContactPhone: emergencyPhoneController.text.trim().isEmpty 
                            ? null 
                            : emergencyPhoneController.text.trim(),
                        updatedAt: DateTime.now(),
                      );
                      await ref.read(profileControllerProvider.notifier).updateProfile(updatedProfile);
                      if (context.mounted) Navigator.pop(context);
                    },
                    child: const Text('Save'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  static void _showEditAddress(BuildContext context, WidgetRef ref, CustomerProfile profile) {
    final address = profile.addresses.isNotEmpty ? profile.addresses.first : null;
    
    final line1Controller = TextEditingController(text: address?.line1 ?? '');
    final line2Controller = TextEditingController(text: address?.line2 ?? '');
    final cityController = TextEditingController(text: address?.city ?? '');
    final stateController = TextEditingController(text: address?.state ?? '');
    final postalCodeController = TextEditingController(text: address?.postalCode ?? '');
    final countryController = TextEditingController(text: address?.country ?? 'India');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          left: 16,
          right: 16,
          top: 16,
          bottom: MediaQuery.of(context).viewInsets.bottom + 16,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Edit Service Address',
                  style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 16),
              TextField(
                controller: line1Controller,
                decoration: const InputDecoration(
                  labelText: 'Address Line 1',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: line2Controller,
                decoration: const InputDecoration(
                  labelText: 'Address Line 2 (Optional)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: cityController,
                decoration: const InputDecoration(
                  labelText: 'City',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: stateController,
                      decoration: const InputDecoration(
                        labelText: 'State',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: postalCodeController,
                      decoration: const InputDecoration(
                        labelText: 'Postal Code',
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.number,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextField(
                controller: countryController,
                decoration: const InputDecoration(
                  labelText: 'Country',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Cancel'),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: () async {
                      final newAddress = SavedAddress(
                        id: address?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
                        label: 'Home',
                        line1: line1Controller.text.trim(),
                        line2: line2Controller.text.trim().isEmpty ? null : line2Controller.text.trim(),
                        city: cityController.text.trim(),
                        state: stateController.text.trim(),
                        postalCode: postalCodeController.text.trim(),
                        country: countryController.text.trim(),
                        isDefault: true,
                      );
                      
                      final updatedProfile = profile.copyWith(
                        addresses: [newAddress],
                        updatedAt: DateTime.now(),
                      );
                      
                      await ref.read(profileControllerProvider.notifier).updateProfile(updatedProfile);
                      if (context.mounted) Navigator.pop(context);
                    },
                    child: const Text('Save'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  static void _showEditBilling(BuildContext context, WidgetRef ref, CustomerProfile profile) {
    final paymentMethodController = TextEditingController(
      text: profile.preferredPaymentMethod ?? '',
    );
    final gstController = TextEditingController(text: profile.gstNumber ?? '');
    final panController = TextEditingController(text: profile.panNumber ?? '');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          left: 16,
          right: 16,
          top: 16,
          bottom: MediaQuery.of(context).viewInsets.bottom + 16,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Edit Billing Information',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 24),
            TextField(
              controller: paymentMethodController,
              decoration: const InputDecoration(
                labelText: 'Preferred Payment Method',
                hintText: 'e.g., UPI, Card, Cash',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: gstController,
              decoration: const InputDecoration(
                labelText: 'GST Number (Optional)',
                hintText: 'Enter 15-digit GST number',
                border: OutlineInputBorder(),
              ),
              maxLength: 15,
              textCapitalization: TextCapitalization.characters,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: panController,
              decoration: const InputDecoration(
                labelText: 'PAN Number (Optional)',
                hintText: 'Enter 10-character PAN',
                border: OutlineInputBorder(),
              ),
              maxLength: 10,
              textCapitalization: TextCapitalization.characters,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () async {
                final updatedProfile = profile.copyWith(
                  preferredPaymentMethod: paymentMethodController.text.trim().isNotEmpty
                      ? paymentMethodController.text.trim()
                      : null,
                  gstNumber: gstController.text.trim().isNotEmpty
                      ? gstController.text.trim().toUpperCase()
                      : null,
                  panNumber: panController.text.trim().isNotEmpty
                      ? panController.text.trim().toUpperCase()
                      : null,
                );

                await ref
                    .read(profileControllerProvider.notifier)
                    .updateProfile(updatedProfile);

                if (context.mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Billing information updated!')),
                  );
                }
              },
              child: const Padding(
                padding: EdgeInsets.all(12.0),
                child: Text('Save Changes'),
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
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
      builder: (context) => Padding(
        padding: const EdgeInsets.all(16),
        child: StatefulBuilder(
          builder: (context, setState) => Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Edit Preferences',
                  style: Theme.of(context).textTheme.titleLarge),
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
                value: selectedLanguage,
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
                value: selectedServiceTime,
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
                  const SizedBox(width: 8),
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
            ],
          ),
        ),
      ),
    );
  }
}

/// Section title with optional edit button
class _SectionTitle extends StatelessWidget {
  const _SectionTitle({
    required this.title,
    required this.icon,
    this.onEdit,
  });

  final String title;
  final IconData icon;
  final VoidCallback? onEdit;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 20, color: Theme.of(context).colorScheme.primary),
        const SizedBox(width: 8),
        Text(
          title,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const Spacer(),
        if (onEdit != null)
          IconButton(
            icon: const Icon(Icons.edit_outlined, size: 20),
            onPressed: onEdit,
            tooltip: 'Edit',
          ),
      ],
    );
  }
}

/// Profile completion indicator card
class _ProfileCompletionCard extends StatelessWidget {
  const _ProfileCompletionCard({required this.completion});

  final double completion;

  Color _getColor() {
    if (completion >= 80) return Colors.green;
    if (completion >= 50) return Colors.orange;
    return Colors.red;
  }

  String _getMessage() {
    if (completion >= 90) return 'Your profile is almost complete!';
    if (completion >= 70) return 'Great! Keep going to complete your profile.';
    if (completion >= 50) return 'You\'re halfway there!';
    return 'Complete your profile to unlock all features.';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = _getColor();

    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.analytics_outlined, color: color, size: 20),
                const SizedBox(width: 8),
                Text(
                  'Profile Strength',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                Text(
                  '${completion.toInt()}%',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: completion / 100,
                minHeight: 8,
                backgroundColor: color.withOpacity(0.2),
                valueColor: AlwaysStoppedAnimation<Color>(color),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _getMessage(),
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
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
    final theme = Theme.of(context);
    
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Stack(
              children: [
                GestureDetector(
                  onTap: onPhotoTap,
                  child: CircleAvatar(
                    radius: 50,
                    backgroundColor: theme.colorScheme.primaryContainer,
                    backgroundImage: profile.photoUrl != null && profile.photoUrl!.isNotEmpty
                        ? NetworkImage(profile.photoUrl!)
                        : null,
                    child: profile.photoUrl == null || profile.photoUrl!.isEmpty
                        ? Text(
                            profile.displayName?.isNotEmpty == true
                                ? profile.displayName![0].toUpperCase()
                                : profile.email[0].toUpperCase(),
                            style: theme.textTheme.headlineMedium?.copyWith(
                              color: theme.colorScheme.onPrimaryContainer,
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
                        color: theme.colorScheme.primary,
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
                        color: Colors.green,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                      child: const Icon(Icons.verified, color: Colors.white, size: 16),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              profile.displayName ?? 'Guest User',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4),
            Text(
              profile.email,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            if (profile.phoneNumber != null) ...[
              const SizedBox(height: 4),
              Text(
                profile.phoneNumber!,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
            ],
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
          child: _StatCard(
            icon: Icons.assignment_outlined,
            label: 'Total Bookings',
            value: profile.totalBookings.toString(),
            color: Colors.blue,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _StatCard(
            icon: Icons.check_circle_outline,
            label: 'Completed',
            value: profile.completedBookings.toString(),
            color: Colors.green,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _StatCard(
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

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 1,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 8),
            Text(
              value,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: Theme.of(context).textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

/// Personal information card
class _PersonalInfoCard extends StatelessWidget {
  const _PersonalInfoCard({required this.profile, required this.email});

  final CustomerProfile profile;
  final String email;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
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
      ),
    );
  }
}

/// Contact information card
class _ContactInfoCard extends StatelessWidget {
  const _ContactInfoCard({required this.profile});

  final CustomerProfile profile;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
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
              const Text('No contact information'),
          ],
        ),
      ),
    );
  }
}

/// Single address card
class _SingleAddressCard extends StatelessWidget {
  const _SingleAddressCard({required this.profile});

  final CustomerProfile profile;

  @override
  Widget build(BuildContext context) {
    final address = profile.addresses.isNotEmpty ? profile.addresses.first : null;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: address != null
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.home, color: Theme.of(context).colorScheme.primary),
                      const SizedBox(width: 8),
                      Text(
                        address.label,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(address.line1),
                  if (address.line2 != null && address.line2!.isNotEmpty)
                    Text(address.line2!),
                  Text('${address.city}, ${address.state} ${address.postalCode}'),
                  Text(address.country),
                ],
              )
            : const Center(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Text('No address added'),
                ),
              ),
      ),
    );
  }
}

/// Billing information card
class _BillingInfoCard extends StatelessWidget {
  const _BillingInfoCard({required this.profile});

  final CustomerProfile profile;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasAnyBilling = profile.preferredPaymentMethod != null || 
                          profile.gstNumber != null || 
                          profile.panNumber != null;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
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
                      color: theme.colorScheme.outline,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'No billing information added',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Tap edit to add payment details',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.outline,
                      ),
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

/// Preferences card
class _PreferencesCard extends StatelessWidget {
  const _PreferencesCard({required this.profile});

  final CustomerProfile profile;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _InfoRow(
              icon: Icons.notifications_outlined,
              label: 'Notifications',
              value: profile.notificationsEnabled ? 'Enabled' : 'Disabled',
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
    return Row(
      children: [
        Expanded(
          child: _QuickActionCard(
            icon: Icons.account_balance_wallet,
            label: 'Wallet',
            onTap: userId != null
                ? () => Navigator.push(
                      context,
                      MaterialPageRoute(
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
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const ReferralScreen(),
              ),
            ),
          ),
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
    final theme = Theme.of(context);
    
    return Card(
      elevation: 2,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Icon(icon, size: 32, color: theme.colorScheme.primary),
              const SizedBox(height: 8),
              Text(
                label,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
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
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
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
              valueColor: profile.isActive ? Colors.green : Colors.red,
            ),
          ],
        ),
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
        Icon(icon, size: 20, color: iconColor ?? Theme.of(context).colorScheme.onSurfaceVariant),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w500,
                      color: valueColor,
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
