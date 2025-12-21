import 'package:customer_app/features/location/services/location_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

/// Map-based picker to let the user pin a location and confirm the address.
class LocationPickerScreen extends ConsumerStatefulWidget {
  const LocationPickerScreen({
    super.key,
    this.initialCenter,
    this.initialAddress,
    this.initialLabel,
    this.initialDetails,
    this.initialType,
  });

  final LatLng? initialCenter;
  final String? initialAddress;
  final String? initialLabel;
  final String? initialDetails;
  final String? initialType;

  @override
  ConsumerState<LocationPickerScreen> createState() => _LocationPickerScreenState();
}

class _LocationPickerScreenState extends ConsumerState<LocationPickerScreen> {
  final MapController _mapController = MapController();
  LatLng? _center;
  String? _address;
  String? _city;
  String? _state;
  String? _postalCode;
  String? _country;
  bool _loading = true;
  String? _error;
  final TextEditingController _detailsController = TextEditingController();
  final TextEditingController _labelController = TextEditingController();
  String _selectedType = 'Home';
  final TextEditingController _searchController = TextEditingController();
  List<String> _suggestions = <String>[];
  bool _searching = false;

  @override
  void initState() {
    super.initState();
    if ((widget.initialLabel ?? '').isNotEmpty) {
      _labelController.text = widget.initialLabel!.trim();
    }
    if ((widget.initialDetails ?? '').isNotEmpty) {
      _detailsController.text = widget.initialDetails!.trim();
    }
    if ((widget.initialType ?? '').isNotEmpty) {
      _selectedType = widget.initialType!.trim();
    }
    if ((widget.initialAddress ?? '').isNotEmpty) {
      _address = widget.initialAddress;
    }

    if (widget.initialCenter != null) {
      _center = widget.initialCenter;
      _loading = false;

      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_center != null) {
          _mapController.move(_center!, 17);
          _reverseGeocode(_center!);
        }
      });
    } else {
      _initLocation();
    }
  }

  @override
  void dispose() {
    _detailsController.dispose();
    _labelController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _initLocation() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        setState(() {
          _error = 'Location services are disabled. Please enable them to pick a location.';
          _loading = false;
        });
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied || permission == LocationPermission.deniedForever) {
        setState(() {
          _error = 'Location permission denied. Please allow location access to pick a location.';
          _loading = false;
        });
        return;
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
      );

      final LatLng initial = LatLng(position.latitude, position.longitude);
      setState(() {
        _center = initial;
        _loading = false;
      });

      await _reverseGeocode(initial);
      _mapController.move(initial, 16);
    } catch (e) {
      setState(() {
        _error = 'Failed to fetch location: $e';
        _loading = false;
      });
    }
  }

  Future<void> _reverseGeocode(LatLng point) async {
    try {
      final placemarks = await placemarkFromCoordinates(point.latitude, point.longitude);
      if (placemarks.isEmpty) return;
      final place = placemarks.first;
      final parts = <String>[
        if (place.street != null && place.street!.isNotEmpty) place.street!,
        if (place.subLocality != null && place.subLocality!.isNotEmpty) place.subLocality!,
        if (place.locality != null && place.locality!.isNotEmpty) place.locality!,
        if (place.administrativeArea != null && place.administrativeArea!.isNotEmpty) place.administrativeArea!,
        if (place.postalCode != null && place.postalCode!.isNotEmpty) place.postalCode!,
        if (place.country != null && place.country!.isNotEmpty) place.country!,
      ];
      setState(() {
        _address = parts.join(', ');
        _city = (place.locality?.isNotEmpty ?? false) ? place.locality : _city;
        _state = (place.administrativeArea?.isNotEmpty ?? false) ? place.administrativeArea : _state;
        _postalCode = (place.postalCode?.isNotEmpty ?? false) ? place.postalCode : _postalCode;
        _country = (place.country?.isNotEmpty ?? false) ? place.country : _country;

        if (_labelController.text.isEmpty) {
          final locality = (place.subLocality?.isNotEmpty ?? false)
              ? place.subLocality!
              : (place.locality ?? '');
          if (locality.isNotEmpty) {
            _labelController.text = locality;
          }
        }
      });
    } catch (_) {
      // Ignore reverse geocode failures; user can still confirm coordinates.
    }
  }

  void _onMapMoveEnd(MapEvent event) {
    if (event is! MapEventMoveEnd) return;
    final center = event.camera.center;
    setState(() {
      _center = center;
    });
    _reverseGeocode(center);
  }

  Future<void> _onSearchChanged(String query) async {
    if (query.trim().length < 3) {
      setState(() {
        _suggestions = <String>[];
        _searching = false;
      });
      return;
    }

    setState(() {
      _searching = true;
    });

    final service = ref.read(locationServiceProvider);
    final results = await service.searchAddress(query.trim());

    if (!mounted) return;
    setState(() {
      _suggestions = results;
      _searching = false;
    });
  }

  Future<void> _selectSuggestion(String suggestion) async {
    setState(() {
      _suggestions = <String>[];
      _searchController.text = suggestion;
      _searching = false;
    });

    try {
      final locations = await locationFromAddress(suggestion);
      if (locations.isEmpty) return;
      final loc = locations.first;
      final target = LatLng(loc.latitude, loc.longitude);
      _mapController.move(target, 17);
      _reverseGeocode(target);
      setState(() {
        _center = target;
      });
    } catch (_) {
      // Ignore search selection errors.
    }
  }

  void _confirmSelection() {
    if (_center == null) return;
    Navigator.of(context).pop(<String, dynamic>{
      'lat': _center!.latitude,
      'lng': _center!.longitude,
      'address': _address ?? _detailsController.text.trim(),
      'formattedAddress': _address ?? _detailsController.text.trim(),
      'label': _labelController.text.trim(),
      'details': _detailsController.text.trim(),
      'addressType': _selectedType,
      'city': _city,
      'state': _state,
      'postalCode': _postalCode,
      'country': _country,
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: const Text('Select delivery location'),
        actions: [
          IconButton(
            icon: const Icon(Icons.my_location),
            onPressed: _initLocation,
            tooltip: 'Use current location',
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? _ErrorState(message: _error!, onRetry: _initLocation)
              : Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      child: Column(
                        children: [
                          TextField(
                            controller: _searchController,
                            onChanged: _onSearchChanged,
                            decoration: InputDecoration(
                              hintText: 'Search for area, street name...',
                              prefixIcon: const Icon(Icons.search),
                              filled: true,
                              fillColor: Colors.white.withValues(alpha: 0.05),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.1)),
                              ),
                            ),
                            style: const TextStyle(color: Colors.white),
                          ),
                          if (_searching)
                            const Padding(
                              padding: EdgeInsets.only(top: 8),
                              child: LinearProgressIndicator(minHeight: 2),
                            ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Stack(
                        children: [
                          FlutterMap(
                            mapController: _mapController,
                            options: MapOptions(
                              initialCenter: _center!,
                              initialZoom: 17,
                              onMapEvent: _onMapMoveEnd,
                            ),
                            children: [
                              TileLayer(
                                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                                userAgentPackageName: 'com.homigo.customer',
                              ),
                            ],
                          ),
                          if (_suggestions.isNotEmpty)
                            Positioned(
                              top: 12,
                              left: 20,
                              right: 20,
                              child: Material(
                                color: Colors.black,
                                borderRadius: BorderRadius.circular(12),
                                elevation: 6,
                                child: ConstrainedBox(
                                  constraints: BoxConstraints(
                                    maxHeight: MediaQuery.of(context).size.height * 0.3,
                                  ),
                                  child: ListView.separated(
                                    shrinkWrap: true,
                                    itemCount: _suggestions.length,
                                    separatorBuilder: (_, __) => const Divider(height: 1, color: Colors.white12),
                                    itemBuilder: (context, index) {
                                      final item = _suggestions[index];
                                      return ListTile(
                                        title: Text(item, style: const TextStyle(color: Colors.white)),
                                        onTap: () => _selectSuggestion(item),
                                      );
                                    },
                                  ),
                                ),
                              ),
                            ),
                          const IgnorePointer(
                            child: Center(
                              child: Icon(
                                Icons.location_on,
                                size: 44,
                                color: Colors.redAccent,
                              ),
                            ),
                          ),
                          Positioned(
                            top: 16,
                            left: 16,
                            right: 16,
                            child: Center(
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(12),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(alpha: 0.2),
                                      blurRadius: 10,
                                    ),
                                  ],
                                ),
                                child: const Text(
                                  'Move pin to your exact delivery location',
                                  style: TextStyle(fontWeight: FontWeight.w600),
                                ),
                              ),
                            ),
                          ),
                          Positioned(
                            bottom: 24,
                            left: 0,
                            right: 0,
                            child: Center(
                              child: ElevatedButton.icon(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.redAccent,
                                  shape: const StadiumBorder(),
                                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                                ),
                                onPressed: _initLocation,
                                icon: const Icon(Icons.my_location),
                                label: const Text('Use current location'),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.grey[900],
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.3),
                            blurRadius: 10,
                          ),
                        ],
                      ),
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Delivery details',
                            style: theme.textTheme.titleMedium?.copyWith(color: Colors.white, fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            controller: _labelController,
                            decoration: InputDecoration(
                              prefixIcon: const Icon(Icons.place_outlined),
                              labelText: 'Area / Landmark',
                              filled: true,
                              fillColor: Colors.white.withValues(alpha: 0.05),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.1)),
                              ),
                              labelStyle: const TextStyle(color: Colors.white70),
                            ),
                            style: const TextStyle(color: Colors.white),
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            controller: _detailsController,
                            decoration: InputDecoration(
                              hintText: 'E.g. Floor, House no.',
                              labelText: 'Address details',
                              filled: true,
                              fillColor: Colors.white.withValues(alpha: 0.05),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.1)),
                              ),
                              hintStyle: const TextStyle(color: Colors.white54),
                              labelStyle: const TextStyle(color: Colors.white70),
                            ),
                            style: const TextStyle(color: Colors.white),
                            maxLines: 2,
                          ),
                          const SizedBox(height: 12),
                          if (_address != null)
                            Text(
                              _address!,
                              style: const TextStyle(color: Colors.white70),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          const SizedBox(height: 12),
                          Text(
                            'Save address as',
                            style: theme.textTheme.bodySmall?.copyWith(color: Colors.white70, fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              _typeChip('Home'),
                              const SizedBox(width: 8),
                              _typeChip('Work'),
                              const SizedBox(width: 8),
                              _typeChip('Other'),
                            ],
                          ),
                          const SizedBox(height: 16),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.redAccent,
                                padding: const EdgeInsets.symmetric(vertical: 14),
                                textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                              ),
                              onPressed: _center == null ? null : _confirmSelection,
                              child: const Text('Save address'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
    );
  }

  Widget _typeChip(String label) {
    final bool selected = _selectedType == label;
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) {
        setState(() {
          _selectedType = label;
        });
      },
      selectedColor: Colors.redAccent,
      backgroundColor: Colors.white.withValues(alpha: 0.05),
      labelStyle: TextStyle(
        color: selected ? Colors.white : Colors.white70,
        fontWeight: FontWeight.w600,
      ),
      shape: StadiumBorder(
        side: BorderSide(
          color: selected ? Colors.redAccent : Colors.white.withValues(alpha: 0.15),
        ),
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 48, color: Colors.red),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Try again'),
            ),
          ],
        ),
      ),
    );
  }
}
