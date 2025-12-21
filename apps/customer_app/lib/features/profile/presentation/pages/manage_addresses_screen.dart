import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:customer_app/shared/theme/design_tokens.dart';
import 'package:customer_app/shared/widgets/cards/modern_card.dart';
import 'package:latlong2/latlong.dart';
import '../../../location/presentation/pages/location_picker_screen.dart';
import '../../domain/models/saved_address.dart';
import '../controllers/profile_controller.dart';

/// Manage Addresses Screen
/// 
/// Allows users to manage their saved addresses:
/// - View all saved addresses
/// - Add new address
/// - Edit existing address
/// - Delete address
/// - Set default address
class ManageAddressesScreen extends ConsumerStatefulWidget {
  const ManageAddressesScreen({super.key});

  @override
  ConsumerState<ManageAddressesScreen> createState() => _ManageAddressesScreenState();
}

class _ManageAddressesScreenState extends ConsumerState<ManageAddressesScreen> {
  
  void _addAddress() async {
    final result = await _openLocationPicker();

    if (!mounted || result == null) return;

    final profile = ref.read(profileControllerProvider).value;
    if (profile == null) return;

    final newAddress = _mapResultToSavedAddress(
      result,
      isDefault: profile.addresses.isEmpty,
    );

    final updatedAddresses = [...profile.addresses, newAddress];
    await _updateAddresses(updatedAddresses, 'Address added successfully');
  }

  void _editAddress(SavedAddress address) async {
    final result = await _openLocationPicker(existing: address);

    if (!mounted || result == null) return;

    final profile = ref.read(profileControllerProvider).value;
    if (profile == null) return;

    final updatedAddress = _mapResultToSavedAddress(
      result,
      existing: address,
      isDefault: address.isDefault,
    );

    final updatedAddresses = profile.addresses.map((a) {
      if (a.id == address.id) {
        return updatedAddress;
      }
      return a;
    }).toList();

    await _updateAddresses(updatedAddresses, 'Address updated successfully');
  }

  void _deleteAddress(SavedAddress address) {
    showDialog<void>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Delete Address'),
          content: Text(
            'Are you sure you want to delete "${address.label}" address?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () async {
                Navigator.pop(context);
                final profile = ref.read(profileControllerProvider).value;
                if (profile == null) return;

                final updatedAddresses = profile.addresses.where((a) => a.id != address.id).toList();
                
                // If deleted address was default, set first address as default
                if (address.isDefault && updatedAddresses.isNotEmpty) {
                  updatedAddresses[0] = updatedAddresses[0].copyWith(isDefault: true);
                }

                await _updateAddresses(updatedAddresses, 'Address deleted');
              },
              style: FilledButton.styleFrom(
                backgroundColor: Colors.red,
              ),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
  }

  void _setDefaultAddress(SavedAddress address) async {
    if (address.isDefault) return;

    final profile = ref.read(profileControllerProvider).value;
    if (profile == null) return;

    final updatedAddresses = profile.addresses.map((a) {
      return a.copyWith(isDefault: a.id == address.id);
    }).toList();

    await _updateAddresses(updatedAddresses, 'Set "${address.label}" as default');
  }

  Future<void> _updateAddresses(List<SavedAddress> addresses, String successMessage) async {
    final profile = ref.read(profileControllerProvider).value;
    if (profile == null) return;

    final updatedProfile = profile.copyWith(addresses: addresses, updatedAt: DateTime.now());
    
    try {
      await ref.read(profileControllerProvider.notifier).updateProfile(updatedProfile);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.check_circle, color: Colors.white),
                const SizedBox(width: 12),
                Text(successMessage),
              ],
            ),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to update address: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  Future<Map<String, dynamic>?> _openLocationPicker({SavedAddress? existing}) {
    final LatLng? center = (existing?.latitude != null && existing?.longitude != null)
        ? LatLng(existing!.latitude!, existing.longitude!)
        : null;

    String? trimValue(String? value) {
      if (value == null) return null;
      final trimmed = value.trim();
      return trimmed.isEmpty ? null : trimmed;
    }

    final initialAddress = trimValue(existing?.formattedAddress) ??
        trimValue(existing?.line2) ??
        trimValue(existing?.line1);

    return Navigator.of(context).push<Map<String, dynamic>>(
      MaterialPageRoute(
        builder: (_) => LocationPickerScreen(
          initialCenter: center,
          initialAddress: initialAddress,
          initialLabel: trimValue(existing?.line1),
          initialDetails: trimValue(existing?.line2),
          initialType: existing?.label,
          initialReceiverName: existing?.receiverName,
        ),
      ),
    );
  }

  SavedAddress _mapResultToSavedAddress(
    Map<String, dynamic> data, {
    SavedAddress? existing,
    required bool isDefault,
  }) {
    String? trimValue(String? value) {
      if (value == null) return null;
      final trimmed = value.trim();
      return trimmed.isEmpty ? null : trimmed;
    }

    final formatted = trimValue(data['formattedAddress'] as String?) ??
      trimValue(data['address'] as String?) ??
      trimValue(existing?.formattedAddress) ??
      trimValue(existing?.line2) ??
        '';

    final details = trimValue(data['details'] as String?) ?? trimValue(existing?.line2);
    final receiverName = trimValue(data['receiverName'] as String?) ?? trimValue(existing?.receiverName);
    final labelType = trimValue(data['addressType'] as String?) ?? trimValue(existing?.label) ?? 'Home';
    final labelText = trimValue(data['label'] as String?) ?? trimValue(existing?.line1);
    final city = trimValue(data['city'] as String?) ?? trimValue(existing?.city) ?? '';
    final state = trimValue(data['state'] as String?) ?? trimValue(existing?.state) ?? '';
    final postal = trimValue(data['postalCode'] as String?) ?? trimValue(existing?.postalCode) ?? '';
    final country = trimValue(data['country'] as String?) ?? existing?.country ?? 'India';

    return SavedAddress(
      id: existing?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
      receiverName: receiverName,
      label: labelType,
      line1: labelText ?? existing?.line1 ?? 'Saved address',
      line2: details ?? existing?.line2,
      city: city,
      state: state,
      postalCode: postal,
      country: country,
      isDefault: existing?.isDefault ?? isDefault,
      latitude: (data['lat'] as num?)?.toDouble() ?? existing?.latitude,
      longitude: (data['lng'] as num?)?.toDouble() ?? existing?.longitude,
      formattedAddress: formatted,
    );
  }

  @override
  Widget build(BuildContext context) {
    final profileAsync = ref.watch(profileControllerProvider);



    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: AppBar(
        title: const Text('Manage Addresses'),
        elevation: 0,
        backgroundColor: Colors.transparent,
      ),
      body: profileAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Error: $err')),
        data: (profile) {
          if (profile == null) return const Center(child: Text('No profile data'));
          final addresses = profile.addresses;

            return addresses.isEmpty
              ? _buildEmptyState()
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: addresses.length,
                  separatorBuilder: (context, index) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final address = addresses[index];
                    return _AddressCard(
                      address: address,
                      onTap: () => _editAddress(address),
                      onEdit: () => _editAddress(address),
                      onDelete: () => _deleteAddress(address),
                      onSetDefault: () => _setDefaultAddress(address),
                    );
                  },
                );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addAddress,
        icon: const Icon(Icons.add),
        label: const Text('Add Address'),
      ),
    );
  }

  Widget _buildEmptyState() {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.location_off_outlined,
              size: 80,
              color: colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 16),
            Text(
              'No Addresses Saved',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              'Add your first address to get started',
              style: DesignTokens.bodyMedium.copyWith(
                color: DesignTokens.textMuted,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _addAddress,
              icon: const Icon(Icons.add),
              label: const Text('Add Address'),
            ),
          ],
        ),
      ),
    );
  }
}

class _AddressCard extends StatelessWidget {
  const _AddressCard({
    required this.address,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
    required this.onSetDefault,
  });

  final SavedAddress address;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onSetDefault;

  @override
  Widget build(BuildContext context) {


    final isDefault = address.isDefault;
    final receiver = (address.receiverName ?? '').trim();

    final primaryLine = address.line1.trim().isNotEmpty
      ? address.line1.trim()
      : (address.formattedAddress ?? '').trim();
    final secondaryLineRaw = (address.line2 ?? '').trim();
    final formatted = (address.formattedAddress ?? '').trim();
    final secondaryLine = secondaryLineRaw.isNotEmpty
      ? secondaryLineRaw
      : (formatted.isNotEmpty && formatted != primaryLine ? formatted : '');

    final locationLineParts = <String>[
      address.city.trim(),
      address.state.trim(),
    ].where((p) => p.isNotEmpty).toList();
    final locationLine = locationLineParts.join(', ');
    final postal = address.postalCode.trim();
    final locationLineWithPostal = locationLine.isNotEmpty
        ? (postal.isNotEmpty ? '$locationLine - $postal' : locationLine)
        : postal;

    return ModernCard(
      onTap: onTap,
      padding: const EdgeInsets.all(DesignTokens.spacing16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with label and default badge
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: _getLabelColor(address.label).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(DesignTokens.radiusSm),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      _getLabelIcon(address.label),
                      size: 16,
                      color: _getLabelColor(address.label),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      address.label,
                      style: DesignTokens.label.copyWith(
                        color: _getLabelColor(address.label),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              if (isDefault) ...[
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: DesignTokens.primary,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.star,
                        size: 12,
                        color: Colors.white,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'DEFAULT',
                        style: DesignTokens.labelSmall.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const Spacer(),
              PopupMenuButton<String>(
                icon: const Icon(Icons.more_vert),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
                ),
                onSelected: (value) {
                  switch (value) {
                    case 'edit':
                      onEdit();
                      break;
                    case 'default':
                      onSetDefault();
                      break;
                    case 'delete':
                      onDelete();
                      break;
                  }
                },
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: 'edit',
                    child: Row(
                      children: [
                        Icon(Icons.edit_outlined),
                        SizedBox(width: 12),
                        Text('Edit'),
                      ],
                    ),
                  ),
                  if (!isDefault)
                    const PopupMenuItem(
                      value: 'default',
                      child: Row(
                        children: [
                          Icon(Icons.star_outline),
                          SizedBox(width: 12),
                          Text('Set as Default'),
                        ],
                      ),
                    ),
                  const PopupMenuItem(
                    value: 'delete',
                    child: Row(
                      children: [
                        Icon(Icons.delete_outline, color: DesignTokens.error),
                        SizedBox(width: 12),
                        Text('Delete', style: TextStyle(color: DesignTokens.error)),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: DesignTokens.spacing12),
          // Address details
          if (receiver.isNotEmpty) ...[
            Text(
              receiver,
              style: DesignTokens.bodyLarge.copyWith(
                fontWeight: FontWeight.w700,
                color: DesignTokens.textHigh,
              ),
            ),
            const SizedBox(height: 4),
          ],
          Text(
            primaryLine,
            style: DesignTokens.bodyLarge.copyWith(
              fontWeight: FontWeight.w600,
              color: DesignTokens.textHigh,
            ),
          ),
          if (secondaryLine.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              secondaryLine,
              style: DesignTokens.bodyMedium.copyWith(
                color: DesignTokens.textMuted,
              ),
            ),
          ],
          const SizedBox(height: 4),
          if (locationLineWithPostal.isNotEmpty)
            Text(
              locationLineWithPostal,
              style: DesignTokens.bodyMedium.copyWith(
                color: DesignTokens.textMuted,
              ),
            ),
        ],
      ),
    );
  }

  Color _getLabelColor(String? label) {
    switch (label?.toLowerCase()) {
      case 'home':
        return Colors.green;
      case 'work':
        return Colors.blue;
      case 'other':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }

  IconData _getLabelIcon(String? label) {
    switch (label?.toLowerCase()) {
      case 'home':
        return Icons.home;
      case 'work':
        return Icons.work;
      case 'other':
        return Icons.location_on;
      default:
        return Icons.place;
    }
  }
}

