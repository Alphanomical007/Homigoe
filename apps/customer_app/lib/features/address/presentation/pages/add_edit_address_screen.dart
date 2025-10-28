import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import 'package:customer_app/shared/utils/geohash_util.dart';

import '../../../location/presentation/pages/location_picker_page.dart';

import '../../../profile/domain/models/saved_address.dart';
import '../../../profile/presentation/controllers/profile_controller.dart';

/// Screen for adding a new address or editing an existing one.
///
/// Provides a form with all necessary address fields and validation.
/// When [existingAddress] is null, the screen operates in "add" mode.
/// When [existingAddress] is provided, it operates in "edit" mode.
class AddEditAddressScreen extends ConsumerStatefulWidget {
  const AddEditAddressScreen({
    super.key,
    this.existingAddress,
  });

  final SavedAddress? existingAddress;

  @override
  ConsumerState<AddEditAddressScreen> createState() => _AddEditAddressScreenState();
}

class _AddEditAddressScreenState extends ConsumerState<AddEditAddressScreen> {
  final _formKey = GlobalKey<FormState>();
  final _labelController = TextEditingController();
  final _line1Controller = TextEditingController();
  final _line2Controller = TextEditingController();
  final _cityController = TextEditingController();
  final _stateController = TextEditingController();
  final _postalCodeController = TextEditingController();
  final _countryController = TextEditingController();
  final _locationSummaryController = TextEditingController();

  double? _latitude;
  double? _longitude;
  String? _geohash;

  bool _isDefault = false;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final existing = widget.existingAddress;
    if (existing != null) {
      _labelController.text = existing.label;
      _line1Controller.text = existing.line1;
      _line2Controller.text = existing.line2 ?? '';
      _cityController.text = existing.city;
      _stateController.text = existing.state;
      _postalCodeController.text = existing.postalCode;
      _countryController.text = existing.country;
      _isDefault = existing.isDefault;
      _latitude = existing.latitude;
      _longitude = existing.longitude;
      _geohash = existing.geohash;
      _locationSummaryController.text = existing.formattedAddress ?? existing.line1;
    } else {
      _countryController.text = 'India'; // Default country
    }
  }

  @override
  void dispose() {
    _labelController.dispose();
    _line1Controller.dispose();
    _line2Controller.dispose();
    _cityController.dispose();
    _stateController.dispose();
    _postalCodeController.dispose();
    _countryController.dispose();
    _locationSummaryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.existingAddress != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Address' : 'Add Address'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _labelController,
              decoration: const InputDecoration(
                labelText: 'Address Label',
                hintText: 'e.g., Home, Work, Office',
                prefixIcon: Icon(Icons.label_outline),
              ),
              textCapitalization: TextCapitalization.words,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter a label for this address';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _line1Controller,
              decoration: const InputDecoration(
                labelText: 'Address Line 1',
                hintText: 'Street address, P.O. box',
                prefixIcon: Icon(Icons.home_outlined),
              ),
              textCapitalization: TextCapitalization.words,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter address line 1';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _locationSummaryController,
              readOnly: true,
              decoration: InputDecoration(
                labelText: 'Location (Map)',
                hintText: 'Tap to drop a pin',
                prefixIcon: const Icon(Icons.map_outlined),
                suffixIcon: IconButton(
                  onPressed: _openMapPicker,
                  icon: const Icon(Icons.place),
                  tooltip: 'Select on map',
                ),
              ),
              onTap: _openMapPicker,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _line2Controller,
              decoration: const InputDecoration(
                labelText: 'Address Line 2 (Optional)',
                hintText: 'Apartment, suite, unit',
                prefixIcon: Icon(Icons.apartment_outlined),
              ),
              textCapitalization: TextCapitalization.words,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: TextFormField(
                    controller: _cityController,
                    decoration: const InputDecoration(
                      labelText: 'City',
                      prefixIcon: Icon(Icons.location_city_outlined),
                    ),
                    textCapitalization: TextCapitalization.words,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Required';
                      }
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _stateController,
                    decoration: const InputDecoration(
                      labelText: 'State',
                    ),
                    textCapitalization: TextCapitalization.words,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Required';
                      }
                      return null;
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _postalCodeController,
                    decoration: const InputDecoration(
                      labelText: 'Postal Code',
                      prefixIcon: Icon(Icons.pin_outlined),
                    ),
                    keyboardType: TextInputType.number,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Required';
                      }
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: TextFormField(
                    controller: _countryController,
                    decoration: const InputDecoration(
                      labelText: 'Country',
                      prefixIcon: Icon(Icons.public_outlined),
                    ),
                    textCapitalization: TextCapitalization.words,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Required';
                      }
                      return null;
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Card(
              child: SwitchListTile(
                value: _isDefault,
                onChanged: (value) {
                  setState(() {
                    _isDefault = value;
                  });
                },
                title: const Text('Set as Default Address'),
                subtitle: const Text('Use this address for all deliveries by default'),
                secondary: const Icon(Icons.star_outline),
              ),
            ),
            const SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: _isSaving ? null : _saveAddress,
              icon: _isSaving
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                      ),
                    )
                  : const Icon(Icons.check),
              label: Text(isEditing ? 'Update Address' : 'Save Address'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _saveAddress() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      final existing = widget.existingAddress;
      
      final notifier = ref.read(profileControllerProvider.notifier);
      await notifier.saveAddress(
        addressId: existing?.id,
        label: _labelController.text.trim(),
        line1: _line1Controller.text.trim(),
        line2: _line2Controller.text.trim().isEmpty
            ? null
            : _line2Controller.text.trim(),
        city: _cityController.text.trim(),
        stateName: _stateController.text.trim(),
        postalCode: _postalCodeController.text.trim(),
        country: _countryController.text.trim(),
        setAsDefault: _isDefault,
        latitude: _latitude,
        longitude: _longitude,
        geohash: _geohash,
        formattedAddress: _locationSummaryController.text.trim().isEmpty
            ? null
            : _locationSummaryController.text.trim(),
      );

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              existing != null
                  ? 'Address updated successfully'
                  : 'Address added successfully',
            ),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to save address: $error'),
            backgroundColor: Theme.of(context).colorScheme.error,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  Future<void> _openMapPicker() async {
    final picked = await LocationPickerPage.push(
      context,
      initialPosition: _latitude != null && _longitude != null
          ? LatLng(_latitude!, _longitude!)
          : null,
      initialAddress: _locationSummaryController.text.isEmpty
          ? null
          : _locationSummaryController.text,
    );

    if (picked == null) return;

    setState(() {
      _latitude = picked.coordinate.latitude;
      _longitude = picked.coordinate.longitude;
      _geohash = GeoHashUtils.encode(_latitude!, _longitude!);
      final placemark = picked.placemark;
      if (placemark != null) {
        if (_line1Controller.text.trim().isEmpty && placemark.street != null) {
          _line1Controller.text = placemark.street!;
        }
        if (_cityController.text.trim().isEmpty && placemark.locality != null) {
          _cityController.text = placemark.locality!;
        }
        if (_stateController.text.trim().isEmpty && placemark.administrativeArea != null) {
          _stateController.text = placemark.administrativeArea!;
        }
        if (_postalCodeController.text.trim().isEmpty && placemark.postalCode != null) {
          _postalCodeController.text = placemark.postalCode!;
        }
        if (_countryController.text.trim().isEmpty && placemark.country != null) {
          _countryController.text = placemark.country!;
        }
      }
      _locationSummaryController.text = picked.address;
    });
  }
}
