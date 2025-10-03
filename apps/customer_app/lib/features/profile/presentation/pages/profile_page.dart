import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/domain/app_user.dart';
import '../../../auth/presentation/auth_controller.dart';
import '../../domain/models/customer_profile.dart';
import '../../domain/models/saved_address.dart';
import '../controllers/profile_controller.dart';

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
              onAddAddress: () => _showAddressSheet(context, profile),
              onEditAddress: (SavedAddress address) => _showAddressSheet(context, profile, existing: address),
              onDeleteAddress: (SavedAddress address) => _confirmDeleteAddress(context, address),
              onSetDefault: (SavedAddress address) => _setAsDefault(context, address),
            );
          },
        ),
      ),
      floatingActionButton: profileAsync.maybeWhen(
        data: (CustomerProfile? profile) => profile == null
            ? null
            : FloatingActionButton.extended(
                onPressed: () => _showAddressSheet(context, profile),
                icon: const Icon(Icons.add_location_alt_outlined),
                label: const Text('Add address'),
              ),
        orElse: () => null,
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

  Future<void> _showAddressSheet(BuildContext pageContext, CustomerProfile profile, {SavedAddress? existing}) async {
    final TextEditingController labelController = TextEditingController(text: existing?.label ?? '');
    final TextEditingController line1Controller = TextEditingController(text: existing?.line1 ?? '');
    final TextEditingController line2Controller = TextEditingController(text: existing?.line2 ?? '');
    final TextEditingController cityController = TextEditingController(text: existing?.city ?? '');
    final TextEditingController stateController = TextEditingController(text: existing?.state ?? '');
    final TextEditingController postalCodeController = TextEditingController(text: existing?.postalCode ?? '');
    final TextEditingController countryController = TextEditingController(text: existing?.country ?? '');
    final GlobalKey<FormState> formKey = GlobalKey<FormState>();
    bool isSaving = false;
    bool makeDefault = existing?.isDefault ?? profile.addresses.isEmpty;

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
                        Text(
                          existing == null ? 'Add new address' : 'Edit address',
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () => Navigator.of(bottomSheetContext).pop(false),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: labelController,
                      decoration: const InputDecoration(
                        labelText: 'Label (e.g. Home, Office)',
                        prefixIcon: Icon(Icons.label_outline),
                      ),
                      validator: (String? value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Label is required';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: line1Controller,
                      decoration: const InputDecoration(
                        labelText: 'Address line 1',
                        prefixIcon: Icon(Icons.home_outlined),
                      ),
                      validator: (String? value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Address line 1 is required';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: line2Controller,
                      decoration: const InputDecoration(
                        labelText: 'Address line 2 (optional)',
                        prefixIcon: Icon(Icons.home_work_outlined),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: cityController,
                      decoration: const InputDecoration(
                        labelText: 'City',
                        prefixIcon: Icon(Icons.location_city_outlined),
                      ),
                      validator: (String? value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'City is required';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: TextFormField(
                            controller: stateController,
                            decoration: const InputDecoration(
                              labelText: 'State',
                              prefixIcon: Icon(Icons.map_outlined),
                            ),
                            validator: (String? value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'State is required';
                              }
                              return null;
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextFormField(
                            controller: postalCodeController,
                            decoration: const InputDecoration(
                              labelText: 'Postal code',
                              prefixIcon: Icon(Icons.local_post_office_outlined),
                            ),
                            validator: (String? value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Postal code is required';
                              }
                              if (value.length < 4) {
                                return 'Enter a valid postal code';
                              }
                              return null;
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: countryController,
                      decoration: const InputDecoration(
                        labelText: 'Country',
                        prefixIcon: Icon(Icons.public_outlined),
                      ),
                      validator: (String? value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Country is required';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    SwitchListTile(
                      value: makeDefault,
                      onChanged: existing?.isDefault == true
                          ? null
                          : (bool value) => setModalState(() => makeDefault = value),
                      title: const Text('Set as default address'),
                      subtitle: const Text('This address will be used for bookings and services'),
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: isSaving
                          ? null
                          : () async {
                              if (!formKey.currentState!.validate()) {
                                return;
                              }
                              setModalState(() => isSaving = true);
                              await ref.read(profileControllerProvider.notifier).saveAddress(
                                    addressId: existing?.id,
                                    label: labelController.text.trim(),
                                    line1: line1Controller.text.trim(),
                                    line2: line2Controller.text.trim().isEmpty
                                        ? null
                                        : line2Controller.text.trim(),
                                    city: cityController.text.trim(),
                                    stateName: stateController.text.trim(),
                                    postalCode: postalCodeController.text.trim(),
                                    country: countryController.text.trim(),
                                    setAsDefault: makeDefault,
                                  );
                              if (!pageContext.mounted) {
                                return;
                              }
                              final AsyncValue<CustomerProfile?> latest = ref.read(profileControllerProvider);
                              final Object? error = latest.whenOrNull(error: (Object error, StackTrace _) => error);
                              if (error != null) {
                                setModalState(() => isSaving = false);
                                ScaffoldMessenger.of(pageContext).showSnackBar(
                                  SnackBar(content: Text('Could not save address: $error')),
                                );
                              } else {
                                Navigator.of(pageContext).pop(true);
                              }
                            },
                      child: isSaving
                          ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
                          : Text(existing == null ? 'Save address' : 'Update address'),
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );

    labelController.dispose();
    line1Controller.dispose();
    line2Controller.dispose();
    cityController.dispose();
    stateController.dispose();
    postalCodeController.dispose();
    countryController.dispose();

    if (didSave == true && pageContext.mounted) {
      ScaffoldMessenger.of(pageContext).showSnackBar(
        SnackBar(content: Text(existing == null ? 'Address added' : 'Address updated')),
      );
    }
  }

  Future<void> _confirmDeleteAddress(BuildContext context, SavedAddress address) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Remove address'),
          content: Text('Are you sure you want to delete "${address.label}"?'),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirmed == true) {
      await ref.read(profileControllerProvider.notifier).removeAddress(address.id);
      final AsyncValue<CustomerProfile?> latest = ref.read(profileControllerProvider);
      final Object? error = latest.whenOrNull(error: (Object error, StackTrace _) => error);
      if (!context.mounted) {
        return;
      }
      if (error != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not delete address: $error')),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Address "${address.label}" removed')),
        );
      }
    }
  }

  Future<void> _setAsDefault(BuildContext context, SavedAddress address) async {
    await ref.read(profileControllerProvider.notifier).markAddressAsDefault(address.id);
    final AsyncValue<CustomerProfile?> latest = ref.read(profileControllerProvider);
    final Object? error = latest.whenOrNull(error: (Object error, StackTrace _) => error);
    if (!context.mounted) {
      return;
    }
    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not update default address: $error')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('"${address.label}" is now the default address')),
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
    required this.onAddAddress,
    required this.onEditAddress,
    required this.onDeleteAddress,
    required this.onSetDefault,
  });

  final CustomerProfile profile;
  final String email;
  final Future<void> Function() onRefresh;
  final VoidCallback onEditProfile;
  final VoidCallback onAddAddress;
  final void Function(SavedAddress address) onEditAddress;
  final void Function(SavedAddress address) onDeleteAddress;
  final void Function(SavedAddress address) onSetDefault;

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
          _AddressSection(
            addresses: profile.addresses,
            onAddAddress: onAddAddress,
            onEditAddress: onEditAddress,
            onDeleteAddress: onDeleteAddress,
            onSetDefault: onSetDefault,
          ),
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

class _AddressSection extends StatelessWidget {
  const _AddressSection({
    required this.addresses,
    required this.onAddAddress,
    required this.onEditAddress,
    required this.onDeleteAddress,
    required this.onSetDefault,
  });

  final List<SavedAddress> addresses;
  final VoidCallback onAddAddress;
  final void Function(SavedAddress address) onEditAddress;
  final void Function(SavedAddress address) onDeleteAddress;
  final void Function(SavedAddress address) onSetDefault;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                Text('Saved addresses', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                TextButton.icon(
                  onPressed: onAddAddress,
                  icon: const Icon(Icons.add_location_alt_outlined),
                  label: const Text('Add'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (addresses.isEmpty)
              _EmptyAddresses(onAddAddress: onAddAddress)
            else
              ...addresses.map((SavedAddress address) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _AddressCard(
                    address: address,
                    onEdit: () => onEditAddress(address),
                    onDelete: () => onDeleteAddress(address),
                    onSetDefault: address.isDefault ? null : () => onSetDefault(address),
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }
}

class _EmptyAddresses extends StatelessWidget {
  const _EmptyAddresses({required this.onAddAddress});

  final VoidCallback onAddAddress;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
  color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(Icons.location_off_outlined, color: theme.colorScheme.onSurfaceVariant),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'No addresses yet',
                  style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Add a default address to speed up future bookings and make scheduling even easier.',
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: 12),
          FilledButton.tonal(
            onPressed: onAddAddress,
            child: const Text('Add your first address'),
          ),
        ],
      ),
    );
  }
}

class _AddressCard extends StatelessWidget {
  const _AddressCard({
    required this.address,
    required this.onEdit,
    required this.onDelete,
    this.onSetDefault,
  });

  final SavedAddress address;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback? onSetDefault;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    address.label,
                    style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
                if (address.isDefault)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Icon(Icons.star, size: 16, color: theme.colorScheme.primary),
                        const SizedBox(width: 4),
                        Text(
                          'Default',
                          style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.primary),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              <String?>[
                address.line1,
                address.line2,
                '${address.city}, ${address.state} ${address.postalCode}',
                address.country,
              ].whereType<String>().where((String element) => element.isNotEmpty).join('\n'),
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                TextButton.icon(
                  onPressed: onEdit,
                  icon: const Icon(Icons.edit_outlined),
                  label: const Text('Edit'),
                ),
                Row(
                  children: <Widget>[
                    if (onSetDefault != null)
                      TextButton.icon(
                        onPressed: onSetDefault,
                        icon: const Icon(Icons.star_outline),
                        label: const Text('Set default'),
                      ),
                    IconButton(
                      onPressed: onDelete,
                      icon: Icon(Icons.delete_outline, color: theme.colorScheme.error),
                      tooltip: 'Remove',
                    ),
                  ],
                ),
              ],
            ),
          ],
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