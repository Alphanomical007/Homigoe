import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';

import '../../../../shared/utils/geohash_util.dart';
import '../pages/location_picker_page.dart';

class ProviderAddressData {
  final String displayAddress;
  final double latitude;
  final double longitude;
  final String geohash;
  
  // Structured data if needed later
  final String line1;
  final String? line2;
  final String city;
  final String state;
  final String postalCode;
  final String country;

  ProviderAddressData({
    required this.displayAddress,
    required this.latitude,
    required this.longitude,
    required this.geohash,
    required this.line1,
    this.line2,
    required this.city,
    required this.state,
    required this.postalCode,
    required this.country,
  });
}

/// Screen for adding or editing the provider's service location.
class AddEditAddressScreen extends StatefulWidget {
  const AddEditAddressScreen({
    super.key,
    this.initialAddress,
    this.initialLatitude,
    this.initialLongitude,
  });

  final String? initialAddress;
  final double? initialLatitude;
  final double? initialLongitude;

  @override
  State<AddEditAddressScreen> createState() => _AddEditAddressScreenState();
}

class _AddEditAddressScreenState extends State<AddEditAddressScreen> {
  final _formKey = GlobalKey<FormState>();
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

  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    // Initialize if we have lat/long (we assume if we have lat/long we might have address components, 
    // but here we only have the full string passed in. 
    // We can try to pre-fill the summary, but specific fields might be empty unless we parse the string.
    // For now, if we don't have structured data, we just assume the user will enter it or pick from map.
    // Ideally we would reverse geocode the initial lat/long if we don't have components.
    
    _latitude = widget.initialLatitude;
    _longitude = widget.initialLongitude;
    if (_latitude != null && _longitude != null) {
      _geohash = GeoHashUtils.encode(_latitude!, _longitude!);
    }
    
    if (widget.initialAddress != null) {
      _locationSummaryController.text = widget.initialAddress!;
      // Simple heuristic fill if possible, otherwise leave blank to let user correct it
      // _line1Controller.text = widget.initialAddress!; 
    }
    
    _countryController.text = 'India'; // Default
  }

  @override
  void dispose() {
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
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Service Location'),
        backgroundColor: colorScheme.surface,
        scrolledUnderElevation: 0,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            _buildSectionHeader(context, 'Location'),
            const SizedBox(height: 16),
            InkWell(
              onTap: _openMapPicker,
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: colorScheme.outlineVariant.withValues(alpha: 0.5),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(Icons.map_outlined, color: colorScheme.primary),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Pin on Map',
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _locationSummaryController.text.isNotEmpty
                                ? _locationSummaryController.text
                                : 'Tap to select location on map',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: _locationSummaryController.text.isNotEmpty
                                  ? colorScheme.onSurface
                                  : colorScheme.onSurfaceVariant,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    Icon(Icons.chevron_right, color: colorScheme.onSurfaceVariant),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            TextFormField(
              controller: _line1Controller,
              decoration: const InputDecoration(
                labelText: 'Address Line 1',
                hintText: 'Street address, P.O. box',
                prefixIcon: Icon(Icons.home_outlined),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(12)),
                ),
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
              controller: _line2Controller,
              decoration: const InputDecoration(
                labelText: 'Address Line 2 (Optional)',
                hintText: 'Apartment, suite, unit',
                prefixIcon: Icon(Icons.apartment_outlined),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(12)),
                ),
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
                      border: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(12)),
                      ),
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
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(12)),
                      ),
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
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(12)),
                      ),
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
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(12)),
                      ),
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
            const SizedBox(height: 32),
            FilledButton.icon(
              onPressed: _isSaving ? null : _saveAddress,
              icon: _isSaving
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.check),
              label: const Text('Save Location'),
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleMedium?.copyWith(
        fontWeight: FontWeight.bold,
        color: Theme.of(context).colorScheme.primary,
      ),
    );
  }

  Future<void> _saveAddress() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    
    if (_latitude == null || _longitude == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Please pin your location on the map'),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      // Construct full address string
      final parts = [
        _line1Controller.text.trim(),
        if (_line2Controller.text.trim().isNotEmpty) _line2Controller.text.trim(),
        _cityController.text.trim(),
        _stateController.text.trim(),
        '${_postalCodeController.text.trim()}, ${_countryController.text.trim()}'
      ];
      
      final fullAddress = parts.join(', ');

      final result = ProviderAddressData(
        displayAddress: fullAddress,
        latitude: _latitude!,
        longitude: _longitude!,
        geohash: _geohash ?? GeoHashUtils.encode(_latitude!, _longitude!),
        line1: _line1Controller.text.trim(),
        line2: _line2Controller.text.trim().isNotEmpty ? _line2Controller.text.trim() : null,
        city: _cityController.text.trim(),
        state: _stateController.text.trim(),
        postalCode: _postalCodeController.text.trim(),
        country: _countryController.text.trim(),
      );

      if (mounted) {
        Navigator.pop(context, result);
      }
    } catch (error) {
       // Should not happen for local processing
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
      
      // Auto-fill fields if we got a placemark
      if (placemark != null) {
        if (placemark.street != null && placemark.street!.isNotEmpty) {
           _line1Controller.text = placemark.street!;
        }
        if (placemark.locality != null && placemark.locality!.isNotEmpty) {
          _cityController.text = placemark.locality!;
        }
        if (placemark.administrativeArea != null && placemark.administrativeArea!.isNotEmpty) {
          _stateController.text = placemark.administrativeArea!;
        }
        if (placemark.postalCode != null && placemark.postalCode!.isNotEmpty) {
          _postalCodeController.text = placemark.postalCode!;
        }
        if (placemark.country != null && placemark.country!.isNotEmpty) {
          _countryController.text = placemark.country!;
        }
      }
      
      _locationSummaryController.text = picked.address;
    });
  }
}
