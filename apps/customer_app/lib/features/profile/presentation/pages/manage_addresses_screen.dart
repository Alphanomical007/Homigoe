import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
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
    final newAddressMap = await Navigator.of(context).push<Map<String, dynamic>>(
      MaterialPageRoute(
        builder: (context) => const AddEditAddressScreen(),
      ),
    );
    
    if (!mounted || newAddressMap == null) return;

    final profile = ref.read(profileControllerProvider).value;
    if (profile == null) return;

    final newAddress = SavedAddress(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      label: newAddressMap['label'],
      line1: newAddressMap['street'],
      line2: newAddressMap['apartment'],
      city: newAddressMap['city'],
      state: newAddressMap['state'],
      postalCode: newAddressMap['pincode'],
      country: 'India', // Default for now
      isDefault: profile.addresses.isEmpty,
    );

    final updatedAddresses = [...profile.addresses, newAddress];
    await _updateAddresses(updatedAddresses, 'Address added successfully');
  }

  void _editAddress(SavedAddress address) async {
    final addressMap = {
      'id': address.id,
      'label': address.label,
      'street': address.line1,
      'apartment': address.line2,
      'city': address.city,
      'state': address.state,
      'pincode': address.postalCode,
      'isDefault': address.isDefault,
    };

    final updatedAddressMap = await Navigator.of(context).push<Map<String, dynamic>>(
      MaterialPageRoute(
        builder: (context) => AddEditAddressScreen(address: addressMap),
      ),
    );
    
    if (!mounted || updatedAddressMap == null) return;

    final profile = ref.read(profileControllerProvider).value;
    if (profile == null) return;

    final updatedAddresses = profile.addresses.map((a) {
      if (a.id == address.id) {
        return a.copyWith(
          label: updatedAddressMap['label'],
          line1: updatedAddressMap['street'],
          line2: updatedAddressMap['apartment'],
          city: updatedAddressMap['city'],
          state: updatedAddressMap['state'],
          postalCode: updatedAddressMap['pincode'],
        );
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

  @override
  Widget build(BuildContext context) {
    final profileAsync = ref.watch(profileControllerProvider);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Addresses'),
        elevation: 0,
      ),
      body: profileAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Error: $err')),
        data: (profile) {
          if (profile == null) return const Center(child: Text('No profile data'));
          final addresses = profile.addresses;

          return addresses.isEmpty
              ? _buildEmptyState(colorScheme)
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

  Widget _buildEmptyState(ColorScheme colorScheme) {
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
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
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
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDefault = address.isDefault;

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: isDefault
              ? colorScheme.primary
              : colorScheme.outlineVariant,
          width: isDefault ? 2 : 1,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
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
                      borderRadius: BorderRadius.circular(8),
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
                          style: theme.textTheme.labelLarge?.copyWith(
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
                        color: colorScheme.primary,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.star,
                            size: 12,
                            color: colorScheme.onPrimary,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'DEFAULT',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: colorScheme.onPrimary,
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
                      borderRadius: BorderRadius.circular(12),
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
                            Icon(Icons.delete_outline, color: Colors.red),
                            SizedBox(width: 12),
                            Text('Delete', style: TextStyle(color: Colors.red)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),
              // Address details
              Text(
                address.line1,
                style: theme.textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (address.line2 != null && address.line2!.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  address.line2!,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
              const SizedBox(height: 4),
              Text(
                '${address.city}, ${address.state} - ${address.postalCode}',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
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

/// Add/Edit Address Screen
class AddEditAddressScreen extends StatefulWidget {
  const AddEditAddressScreen({super.key, this.address});

  final Map<String, dynamic>? address;

  @override
  State<AddEditAddressScreen> createState() => _AddEditAddressScreenState();
}

class _AddEditAddressScreenState extends State<AddEditAddressScreen> {
  final _formKey = GlobalKey<FormState>();
  final _streetController = TextEditingController();
  final _apartmentController = TextEditingController();
  final _cityController = TextEditingController();
  final _pincodeController = TextEditingController();

  String _selectedLabel = 'Home';
  String _selectedState = 'Karnataka';

  final List<String> _labels = ['Home', 'Work', 'Other'];
  final List<String> _states = [
    'Andhra Pradesh',
    'Karnataka',
    'Kerala',
    'Tamil Nadu',
    'Telangana',
    'Maharashtra',
    'Gujarat',
    'Rajasthan',
    'Delhi',
    'Uttar Pradesh',
  ];

  @override
  void initState() {
    super.initState();
    if (widget.address != null) {
      _streetController.text = widget.address!['street'] ?? '';
      _apartmentController.text = widget.address!['apartment'] ?? '';
      _cityController.text = widget.address!['city'] ?? '';
      _pincodeController.text = widget.address!['pincode'] ?? '';
      _selectedLabel = widget.address!['label'] ?? 'Home';
      _selectedState = widget.address!['state'] ?? 'Karnataka';
    }
  }

  @override
  void dispose() {
    _streetController.dispose();
    _apartmentController.dispose();
    _cityController.dispose();
    _pincodeController.dispose();
    super.dispose();
  }

  String? _validateRequired(String? value, String fieldName) {
    if (value == null || value.isEmpty) {
      return '$fieldName is required';
    }
    return null;
  }

  String? _validatePincode(String? value) {
    if (value == null || value.isEmpty) {
      return 'Pincode is required';
    }
    if (value.length != 6 || int.tryParse(value) == null) {
      return 'Enter valid 6-digit pincode';
    }
    return null;
  }

  void _saveAddress() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final address = {
      'street': _streetController.text,
      'apartment': _apartmentController.text,
      'city': _cityController.text,
      'state': _selectedState,
      'pincode': _pincodeController.text,
      'label': _selectedLabel,
    };

    Navigator.of(context).pop(address);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isEditing = widget.address != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Address' : 'Add Address'),
        elevation: 0,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Label Selection
            Text(
              'Address Label',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: _labels.map((label) {
                final isSelected = _selectedLabel == label;
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: Text(label),
                      selected: isSelected,
                      onSelected: (selected) {
                        if (selected) {
                          setState(() {
                            _selectedLabel = label;
                          });
                        }
                      },
                      showCheckmark: false,
                      side: BorderSide(
                        color: isSelected
                            ? colorScheme.primary
                            : colorScheme.outlineVariant,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 24),

            // Street Address
            TextFormField(
              controller: _streetController,
              decoration: InputDecoration(
                labelText: 'Street Address *',
                hintText: 'House/Flat no., Building name, Street',
                prefixIcon: const Icon(Icons.location_on_outlined),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
              ),
              textCapitalization: TextCapitalization.words,
              maxLines: 2,
              validator: (value) => _validateRequired(value, 'Street address'),
            ),
            const SizedBox(height: 16),

            // Apartment/Suite
            TextFormField(
              controller: _apartmentController,
              decoration: InputDecoration(
                labelText: 'Apartment/Suite (Optional)',
                hintText: 'Apt, Suite, Floor',
                prefixIcon: const Icon(Icons.apartment),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
              ),
              textCapitalization: TextCapitalization.words,
            ),
            const SizedBox(height: 16),

            // City
            TextFormField(
              controller: _cityController,
              decoration: InputDecoration(
                labelText: 'City *',
                hintText: 'Enter city',
                prefixIcon: const Icon(Icons.location_city),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
              ),
              textCapitalization: TextCapitalization.words,
              validator: (value) => _validateRequired(value, 'City'),
            ),
            const SizedBox(height: 16),

            // State Dropdown
            DropdownButtonFormField<String>(
              initialValue: _selectedState,
              decoration: InputDecoration(
                labelText: 'State *',
                prefixIcon: const Icon(Icons.map),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
              ),
              items: _states.map((state) {
                return DropdownMenuItem(
                  value: state,
                  child: Text(state),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    _selectedState = value;
                  });
                }
              },
            ),
            const SizedBox(height: 16),

            // Pincode
            TextFormField(
              controller: _pincodeController,
              decoration: InputDecoration(
                labelText: 'Pincode *',
                hintText: '6-digit pincode',
                prefixIcon: const Icon(Icons.pin_drop_outlined),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
              ),
              keyboardType: TextInputType.number,
              maxLength: 6,
              validator: _validatePincode,
            ),
            const SizedBox(height: 24),

            // Save Button
            FilledButton(
              onPressed: _saveAddress,
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                isEditing ? 'Update Address' : 'Save Address',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Cancel Button
            OutlinedButton(
              onPressed: () => Navigator.of(context).pop(),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'Cancel',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
