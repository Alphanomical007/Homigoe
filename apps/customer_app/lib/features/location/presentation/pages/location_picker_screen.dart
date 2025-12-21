import 'package:customer_app/features/location/services/location_service.dart';
import 'package:customer_app/shared/widgets/buttons/primary_button.dart';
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
    this.initialReceiverName,
  });

  final LatLng? initialCenter;
  final String? initialAddress;
  final String? initialLabel;
  final String? initialDetails;
  final String? initialType;
  final String? initialReceiverName;

  @override
  ConsumerState<LocationPickerScreen> createState() => _LocationPickerScreenState();
}

class _LocationPickerScreenState extends ConsumerState<LocationPickerScreen> {
  final MapController _mapController = MapController();
  bool _mapReady = false;
  bool _pendingMoveScheduled = false;
  LatLng? _pendingMoveCenter;
  double? _pendingMoveZoom;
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
  final TextEditingController _receiverController = TextEditingController();
  String _selectedType = 'Home';
  final TextEditingController _searchController = TextEditingController();
  List<String> _suggestions = <String>[];
  bool _searching = false;

  @override
  void initState() {
    super.initState();
    if ((widget.initialReceiverName ?? '').isNotEmpty) {
      _receiverController.text = widget.initialReceiverName!.trim();
    }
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
          _moveMap(_center!, 17);
          _reverseGeocode(_center!);
        }
      });
    } else {
      _initLocation();
    }
  }

  void _moveMap(LatLng center, double zoom) {
    _pendingMoveCenter = center;
    _pendingMoveZoom = zoom;
    _schedulePendingMove();
  }

  void _schedulePendingMove() {
    if (!_mapReady) return;
    if (_pendingMoveCenter == null) return;
    if (_pendingMoveScheduled) return;

    _pendingMoveScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _pendingMoveScheduled = false;
      if (!mounted) return;
      if (!_mapReady) return;

      final center = _pendingMoveCenter;
      final zoom = _pendingMoveZoom;
      if (center == null) return;

      try {
        _mapController.move(center, zoom ?? 16);
        _pendingMoveCenter = null;
        _pendingMoveZoom = null;
      } catch (_) {
        // flutter_map can throw if MapController is used before the map
        // has rendered at least once. Keep pending values and retry.
        _schedulePendingMove();
      }
    });
  }

  void _onMapReady() {
    if (_mapReady) return;
    _mapReady = true;
    _schedulePendingMove();
  }

  @override
  void dispose() {
    _detailsController.dispose();
    _labelController.dispose();
    _receiverController.dispose();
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
      // Defer moving until the map has rendered at least once.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _moveMap(initial, 16);
      });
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
      _moveMap(target, 17);
      _reverseGeocode(target);
      setState(() {
        _center = target;
      });
    } catch (_) {
      // Ignore search selection errors.
    }
  }

  void _confirmSelection() {
    final String addressText = (_address ?? '').trim().isNotEmpty
        ? _address!.trim()
        : _detailsController.text.trim();
    if (addressText.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter an address.')),
      );
      return;
    }

    final String labelText = _labelController.text.trim().isNotEmpty
        ? _labelController.text.trim()
        : _selectedType;

    Navigator.of(context).pop(<String, dynamic>{
      if (_center != null) 'lat': _center!.latitude,
      if (_center != null) 'lng': _center!.longitude,
      'address': addressText,
      'formattedAddress': addressText,
      'receiverName': _receiverController.text.trim(),
      'label': labelText,
      'details': _detailsController.text.trim(),
      'addressType': _selectedType,
      'city': _city,
      'state': _state,
      'postalCode': _postalCode,
      'country': _country,
    });
  }

  Widget _buildManualEntryBody(ThemeData theme) {
    final cs = theme.colorScheme;
    final fieldFill = cs.surfaceContainerHighest;
    final borderColor = cs.outline.withValues(alpha: 0.35);
    return Column(
      children: [
        if (_error != null)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            color: cs.error.withValues(alpha: 0.12),
            child: Row(
              children: [
                Icon(Icons.info_outline, color: cs.onSurface, size: 18),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    _error!,
                    style: TextStyle(color: cs.onSurface),
                  ),
                ),
              ],
            ),
          ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            children: [
              Text(
                'Enter address',
                style: theme.textTheme.titleMedium?.copyWith(
                  color: cs.onSurface,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _receiverController,
                decoration: InputDecoration(
                  labelText: 'Receiver name',
                  prefixIcon: const Icon(Icons.person_outline),
                  filled: true,
                  fillColor: fieldFill,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: borderColor),
                  ),
                  labelStyle: TextStyle(color: cs.onSurfaceVariant),
                ),
                style: TextStyle(color: cs.onSurface),
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _searchController,
                onChanged: _onSearchChanged,
                decoration: InputDecoration(
                  hintText: 'Search for area, street name...',
                  prefixIcon: const Icon(Icons.search),
                  filled: true,
                  fillColor: fieldFill,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: borderColor),
                  ),
                ),
                style: TextStyle(color: cs.onSurface),
              ),
              if (_searching)
                const Padding(
                  padding: EdgeInsets.only(top: 8),
                  child: LinearProgressIndicator(minHeight: 2),
                ),
              if (_suggestions.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Material(
                    color: cs.surface,
                    borderRadius: BorderRadius.circular(12),
                    child: ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: _suggestions.length,
                      separatorBuilder: (_, __) => Divider(height: 1, color: cs.outline.withValues(alpha: 0.15)),
                      itemBuilder: (context, index) {
                        final item = _suggestions[index];
                        return ListTile(
                          title: Text(item, style: TextStyle(color: cs.onSurface)),
                          onTap: () => _selectSuggestion(item),
                        );
                      },
                    ),
                  ),
                ),
              const SizedBox(height: 14),
              TextField(
                controller: _labelController,
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.place_outlined),
                  labelText: 'Area / Landmark',
                  filled: true,
                  fillColor: fieldFill,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: borderColor),
                  ),
                  labelStyle: TextStyle(color: cs.onSurfaceVariant),
                ),
                style: TextStyle(color: cs.onSurface),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _detailsController,
                decoration: InputDecoration(
                  hintText: 'Full address (house no, street, city...)',
                  labelText: 'Address details',
                  filled: true,
                  fillColor: fieldFill,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: borderColor),
                  ),
                  hintStyle: TextStyle(color: cs.onSurfaceVariant.withValues(alpha: 0.7)),
                  labelStyle: TextStyle(color: cs.onSurfaceVariant),
                ),
                style: TextStyle(color: cs.onSurface),
                maxLines: 3,
              ),
              const SizedBox(height: 12),
              if ((_address ?? '').isNotEmpty)
                Text(
                  _address!,
                  style: TextStyle(color: cs.onSurfaceVariant),
                ),
              const SizedBox(height: 14),
              Text(
                'Save address as',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: cs.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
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
              const SizedBox(height: 18),
              PrimaryButton(
                text: 'Save address',
                onPressed: _confirmSelection,
              ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final mapFieldFill = colorScheme.surfaceContainerHighest;
    final mapFieldBorder = colorScheme.outline.withValues(alpha: 0.35);
    final mapFieldText = colorScheme.onSurface;

    return Scaffold(
      backgroundColor: colorScheme.surface,
      appBar: AppBar(
        backgroundColor: colorScheme.surface,
        foregroundColor: colorScheme.onSurface,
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
          : (_error != null || _center == null)
              ? _buildManualEntryBody(theme)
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
                              fillColor: mapFieldFill,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(color: mapFieldBorder),
                              ),
                            ),
                            style: TextStyle(color: mapFieldText),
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
                              backgroundColor: colorScheme.surface,
                              onMapReady: _onMapReady,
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
                                color: colorScheme.surfaceContainerHighest,
                                borderRadius: BorderRadius.circular(12),
                                elevation: 6,
                                child: ConstrainedBox(
                                  constraints: BoxConstraints(
                                    maxHeight: MediaQuery.of(context).size.height * 0.3,
                                  ),
                                  child: ListView.separated(
                                    shrinkWrap: true,
                                    itemCount: _suggestions.length,
                                    separatorBuilder: (_, __) => Divider(height: 1, color: colorScheme.outline.withValues(alpha: 0.2)),
                                    itemBuilder: (context, index) {
                                      final item = _suggestions[index];
                                      return ListTile(
                                        title: Text(item, style: TextStyle(color: colorScheme.onSurface)),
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
                                  color: colorScheme.surface,
                                  borderRadius: BorderRadius.circular(12),
                                  boxShadow: [
                                    BoxShadow(
                                      color: colorScheme.shadow.withValues(alpha: 0.2),
                                      blurRadius: 10,
                                    ),
                                  ],
                                ),
                                child: Text(
                                  'Move pin to your exact delivery location',
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    fontWeight: FontWeight.w600,
                                    color: colorScheme.onSurface,
                                  ),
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
                        color: colorScheme.surfaceContainerHigh,
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                        boxShadow: [
                          BoxShadow(
                            color: colorScheme.shadow.withValues(alpha: 0.3),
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
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: colorScheme.onSurface,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            controller: _receiverController,
                            decoration: InputDecoration(
                              prefixIcon: const Icon(Icons.person_outline),
                              labelText: 'Receiver name',
                              filled: true,
                              fillColor: mapFieldFill,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(color: mapFieldBorder),
                              ),
                              labelStyle: TextStyle(color: colorScheme.onSurfaceVariant),
                            ),
                            style: TextStyle(color: mapFieldText),
                            textInputAction: TextInputAction.next,
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            controller: _labelController,
                            decoration: InputDecoration(
                              prefixIcon: const Icon(Icons.place_outlined),
                              labelText: 'Area / Landmark',
                              filled: true,
                              fillColor: mapFieldFill,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(color: mapFieldBorder),
                              ),
                              labelStyle: TextStyle(color: colorScheme.onSurfaceVariant),
                            ),
                            style: TextStyle(color: mapFieldText),
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            controller: _detailsController,
                            decoration: InputDecoration(
                              hintText: 'E.g. Floor, House no.',
                              labelText: 'Address details',
                              filled: true,
                              fillColor: mapFieldFill,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(color: mapFieldBorder),
                              ),
                              hintStyle: TextStyle(color: colorScheme.onSurfaceVariant.withValues(alpha: 0.7)),
                              labelStyle: TextStyle(color: colorScheme.onSurfaceVariant),
                            ),
                            style: TextStyle(color: mapFieldText),
                            maxLines: 2,
                          ),
                          const SizedBox(height: 12),
                          if (_address != null)
                            Text(
                              _address!,
                              style: TextStyle(color: colorScheme.onSurfaceVariant),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          const SizedBox(height: 12),
                          Text(
                            'Save address as',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                              fontWeight: FontWeight.w600,
                            ),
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
    final cs = Theme.of(context).colorScheme;
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) {
        setState(() {
          _selectedType = label;
        });
      },
      selectedColor: Colors.redAccent,
      backgroundColor: cs.surfaceContainerHighest,
      labelStyle: TextStyle(
        color: selected ? Colors.white : cs.onSurfaceVariant,
        fontWeight: FontWeight.w600,
      ),
      shape: StadiumBorder(
        side: BorderSide(
          color: selected ? Colors.redAccent : cs.outline.withValues(alpha: 0.35),
        ),
      ),
    );
  }
}
