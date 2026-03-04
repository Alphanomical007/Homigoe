
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../shared/theme/design_tokens.dart';
import '../../../authentication/domain/providers/auth_providers.dart';
import '../../../profile/presentation/providers/profile_providers.dart';

class ProviderServiceCatalogPage extends ConsumerStatefulWidget {
  const ProviderServiceCatalogPage({super.key});

  @override
  ConsumerState<ProviderServiceCatalogPage> createState() => _ProviderServiceCatalogPageState();
}

class _ProviderServiceCatalogPageState extends ConsumerState<ProviderServiceCatalogPage> {
  static const double _cardRadius = 12;
  static const EdgeInsets _screenPadding = EdgeInsets.all(16);
  static const EdgeInsets _searchPadding = EdgeInsets.fromLTRB(16, 12, 16, 8);
  static const EdgeInsets _actionChipsPadding = EdgeInsets.fromLTRB(16, 12, 16, 2);
  static const EdgeInsets _selectionSummaryPadding = EdgeInsets.fromLTRB(16, 0, 16, 8);
  static const double _tileSpacing = 12;
  static const double _tileLeadingGap = 16;

  // Canonical category IDs aligned with customer taxonomy
  final Map<String, String> _availableServices = {
    'cleaning': 'Home Cleaning',
    'appliance': 'Appliance Services',
    'electrician': 'Electrical',
    'plumber': 'Plumbing',
    'carpentry': 'Carpentry',
    'painting': 'Painting',
    'beauty': 'Beauty & Salon',
    'laundry': 'Laundry',
    'moving': 'Moving & Packing',
    'auto-care': 'Auto Care',
    'food-delivery': 'Food Delivery',
    'grocery': 'Grocery & Convenience',
    'medicine': 'Medicine & Pharmacy',
    'travel': 'Hotel & Travel',
    'mobility': 'Taxi & Ride',
    'entertainment': 'Movies & Leisure',
  };

  final Map<String, String> _serviceAliases = {
    'appliance-repair': 'appliance',
    'appliance_repair': 'appliance',
    'ac_repair': 'appliance',
    'electrical': 'electrician',
    'plumbing': 'plumber',
    'home_cleaning': 'cleaning',
    'salon_at_home': 'beauty',
    'beauty_salon': 'beauty',
    'dry_cleaning': 'laundry',
    'packers_movers': 'moving',
    'car_wash': 'auto-care',
    'food': 'food-delivery',
    'takeaway': 'food-delivery',
    'insta_grocery': 'grocery',
    'pharmacy': 'medicine',
    'hotel_booking': 'travel',
    'taxi': 'mobility',
    'movie_tickets': 'entertainment',
  };

  final List<String> _featuredQuickPicks = const <String>[
    'cleaning',
    'appliance',
    'beauty',
    'food-delivery',
    'grocery',
    'mobility',
  ];

  final Map<String, IconData> _serviceIcons = const <String, IconData>{
    'cleaning': Icons.cleaning_services_outlined,
    'appliance': Icons.kitchen_outlined,
    'electrician': Icons.electrical_services_outlined,
    'plumber': Icons.plumbing_outlined,
    'carpentry': Icons.handyman_outlined,
    'painting': Icons.format_paint_outlined,
    'beauty': Icons.face_retouching_natural_outlined,
    'laundry': Icons.local_laundry_service_outlined,
    'moving': Icons.local_shipping_outlined,
    'auto-care': Icons.directions_car_outlined,
    'food-delivery': Icons.restaurant_outlined,
    'grocery': Icons.shopping_basket_outlined,
    'medicine': Icons.local_pharmacy_outlined,
    'travel': Icons.hotel_outlined,
    'mobility': Icons.local_taxi_outlined,
    'entertainment': Icons.movie_outlined,
  };

  late final List<MapEntry<String, String>> _sortedServiceEntries =
      _availableServices.entries.toList()
        ..sort((a, b) => a.value.compareTo(b.value));

  Set<String> _selectedServices = {};
  Set<String> _initialServices = {};
  bool _isSubmittingVerification = false;
  Map<String, dynamic>? _pendingVerification;
  final TextEditingController _searchController = TextEditingController();
  bool _showSelectedOnly = false;

  @override
  void initState() {
    super.initState();
    // Initialize selection after build to access ref
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadCurrentServices();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadCurrentServices() async {
    final providerId = ref.read(currentProviderIdProvider).trim();
    final profile = ref.read(providerProfileStreamProvider).valueOrNull;
    if (profile != null) {
      final normalized = profile.services
          .map(_normalizeServiceId)
          .where((serviceId) => _availableServices.containsKey(serviceId))
          .toSet();
      setState(() {
        _selectedServices = normalized;
        _initialServices = normalized;
      });
    }

    if (providerId.isNotEmpty) {
      final query = await FirebaseFirestore.instance
          .collection('provider_service_verification_requests')
          .where('providerId', isEqualTo: providerId)
          .where('status', isEqualTo: 'pending')
          .limit(1)
          .get();
      if (!mounted) return;
      setState(() {
        _pendingVerification = query.docs.isEmpty
            ? null
            : query.docs.first.data();
      });
    }
  }

  String _normalizeServiceId(String rawValue) {
    final normalized = rawValue.trim().toLowerCase().replaceAll(' ', '_');
    if (_availableServices.containsKey(normalized)) {
      return normalized;
    }
    return _serviceAliases[normalized] ?? normalized;
  }

  Future<void> _saveChanges() async {
    setState(() => _isSubmittingVerification = true);
    final providerId = ref.read(currentProviderIdProvider);
    final profile = ref.read(providerProfileStreamProvider).valueOrNull;
    
    try {
      if (providerId.isEmpty) throw 'Provider ID not found';
      
      final requestedServices = _selectedServices.toList()..sort();
      final approvedServices = _initialServices.toList()..sort();
      final addedServices = requestedServices
          .where((service) => !approvedServices.contains(service))
          .toList(growable: false);
      final removedServices = approvedServices
          .where((service) => !requestedServices.contains(service))
          .toList(growable: false);

      await FirebaseFirestore.instance
          .collection('provider_service_verification_requests')
          .doc(providerId)
          .set({
        'providerId': providerId,
        'providerName': profile?.name ?? 'Provider',
        'providerPhone': profile?.phone,
        'requestedServices': requestedServices,
        'approvedServicesSnapshot': approvedServices,
        'addedServices': addedServices,
        'removedServices': removedServices,
        'status': 'pending',
        'requestNote': 'Provider requested service catalog update',
        'updatedAt': FieldValue.serverTimestamp(),
        'createdAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Verification request submitted. Services will update after admin approval.'),
            backgroundColor: DesignTokens.success,
          ),
        );
        _loadCurrentServices();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to update services: $e'),
            backgroundColor: DesignTokens.error,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmittingVerification = false);
    }
  }

  void _toggleQuickPicks() {
    final quickSet = _featuredQuickPicks.toSet();
    setState(() {
      final hasAllQuick = _areAllSelected(quickSet);
      _applySelectionForKeys(quickSet, select: !hasAllQuick);
    });
  }

  void _toggleServiceSelection(String serviceKey) {
    setState(() {
      if (_selectedServices.contains(serviceKey)) {
        _selectedServices.remove(serviceKey);
      } else {
        _selectedServices.add(serviceKey);
      }
    });
  }

  void _toggleVisibleSelection(List<MapEntry<String, String>> visibleServices) {
    final visibleKeys = visibleServices.map((entry) => entry.key).toList(growable: false);
    setState(() {
      final hasAllVisible = _areAllSelected(visibleKeys);
      _applySelectionForKeys(visibleKeys, select: !hasAllVisible);
    });
  }

  void _clearSelectedServices() {
    if (_selectedServices.isEmpty) return;
    setState(() => _selectedServices.clear());
  }

  void _onSearchChanged() {
    setState(() {});
  }

  void _clearSearch() {
    if (_searchController.text.trim().isEmpty) return;
    _searchController.clear();
    _onSearchChanged();
  }

  bool _areAllSelected(Iterable<String> keys) {
    bool hasAny = false;
    for (final key in keys) {
      hasAny = true;
      if (!_selectedServices.contains(key)) return false;
    }
    return hasAny;
  }

  void _applySelectionForKeys(Iterable<String> keys, {required bool select}) {
    if (select) {
      _selectedServices.addAll(keys);
      return;
    }
    _selectedServices.removeAll(keys);
  }

  IconData _iconForService(String serviceKey) {
    return _serviceIcons[serviceKey] ?? Icons.handyman_outlined;
  }

  bool _matchesSearch(MapEntry<String, String> entry, String searchQuery) {
    if (searchQuery.isEmpty) return true;
    final keyLabel = entry.key.replaceAll('-', ' ').replaceAll('_', ' ');
    return entry.value.toLowerCase().contains(searchQuery) || keyLabel.contains(searchQuery);
  }

  List<MapEntry<String, String>> _buildFilteredServices(String searchQuery) {
    Iterable<MapEntry<String, String>> entries = _sortedServiceEntries;
    if (_showSelectedOnly) {
      entries = entries.where((entry) => _selectedServices.contains(entry.key));
    }
    if (searchQuery.isNotEmpty) {
      entries = entries.where((entry) => _matchesSearch(entry, searchQuery));
    }
    return entries.toList(growable: false);
  }

  Widget _buildServiceTile({
    required String serviceKey,
    required String serviceName,
    required bool isSelected,
    required bool readOnly,
    required ColorScheme colorScheme,
    required TextTheme textTheme,
  }) {
    return InkWell(
      key: ValueKey(serviceKey),
      onTap: readOnly ? null : () => _toggleServiceSelection(serviceKey),
      borderRadius: BorderRadius.circular(_cardRadius),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected
              ? colorScheme.primaryContainer.withValues(alpha: 0.2)
              : colorScheme.surface,
          borderRadius: BorderRadius.circular(_cardRadius),
          border: Border.all(
            color: isSelected ? colorScheme.primary : colorScheme.outlineVariant,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: isSelected
                    ? colorScheme.primary.withValues(alpha: 0.1)
                    : colorScheme.surfaceContainerHighest,
                shape: BoxShape.circle,
              ),
              child: Icon(
                _iconForService(serviceKey),
                size: 20,
                color: isSelected ? colorScheme.primary : colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(width: _tileLeadingGap),
            Expanded(
              child: Text(
                serviceName,
                style: textTheme.titleMedium?.copyWith(
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ),
            if (isSelected)
              Icon(
                Icons.check_circle,
                color: colorScheme.primary,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoBanner({
    required ColorScheme colorScheme,
    required TextTheme textTheme,
  }) {
    return Container(
      padding: _screenPadding,
      color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
      child: Row(
        children: [
          Icon(Icons.info_outline, color: colorScheme.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Select services you provide. Featured quick picks help you request popular categories faster.',
              style: textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionChips({
    required bool hasAllQuickPicks,
    required bool hasAllVisible,
    required List<MapEntry<String, String>> filteredServices,
    required ColorScheme colorScheme,
  }) {
    return Padding(
      padding: _actionChipsPadding,
      child: Align(
        alignment: Alignment.centerLeft,
        child: Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            ActionChip(
              label: Text(hasAllQuickPicks ? 'Remove Quick Picks' : 'Apply Quick Picks'),
              avatar: Icon(
                hasAllQuickPicks ? Icons.remove_circle_outline : Icons.flash_on_rounded,
                size: 18,
                color: colorScheme.primary,
              ),
              onPressed: _toggleQuickPicks,
            ),
            ActionChip(
              label: Text(hasAllVisible ? 'Remove Visible' : 'Select Visible'),
              avatar: const Icon(Icons.done_all_rounded, size: 18),
              onPressed: filteredServices.isEmpty
                  ? null
                  : () => _toggleVisibleSelection(filteredServices),
            ),
            ChoiceChip(
              label: const Text('Selected only'),
              avatar: const Icon(Icons.checklist_rounded, size: 18),
              selected: _showSelectedOnly,
              onSelected: (value) {
                setState(() => _showSelectedOnly = value);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchField({required ColorScheme colorScheme}) {
    return Padding(
      padding: _searchPadding,
      child: TextField(
        controller: _searchController,
        onChanged: (_) => _onSearchChanged(),
        textInputAction: TextInputAction.search,
        decoration: InputDecoration(
          hintText: 'Search services',
          prefixIcon: const Icon(Icons.search_rounded),
          suffixIcon: _searchController.text.trim().isEmpty
              ? null
              : IconButton(
                  onPressed: _clearSearch,
                  icon: const Icon(Icons.clear),
                ),
          filled: true,
          fillColor: colorScheme.surface,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(_cardRadius),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }

  Widget _buildSelectionSummary({
    required int visibleCount,
    required ColorScheme colorScheme,
    required TextTheme textTheme,
  }) {
    return Padding(
      padding: _selectionSummaryPadding,
      child: Row(
        children: [
          Text(
            '${_selectedServices.length} selected • $visibleCount visible',
            style: textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
          ),
          const Spacer(),
          TextButton(
            onPressed: _selectedServices.isEmpty ? null : _clearSelectedServices,
            child: const Text('Clear all'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    // Watch profile just in case it updates elsewhere
    final profileAsync = ref.watch(providerProfileStreamProvider);
    final bool hasChanges =
      _selectedServices.length != _initialServices.length ||
      !_selectedServices.containsAll(_initialServices);
    final bool hasPendingVerification = _pendingVerification != null;
    final String searchQuery = _searchController.text.trim().toLowerCase();
    final filteredServices = _buildFilteredServices(searchQuery);
    final bool hasAllQuickPicks = _areAllSelected(_featuredQuickPicks);
    final bool hasAllVisible = _areAllSelected(filteredServices.map((entry) => entry.key));

    return Scaffold(
      backgroundColor: DesignTokens.background,
      appBar: AppBar(
        title: const Text('Service Catalog'),
        backgroundColor: DesignTokens.surface,
        scrolledUnderElevation: 0,
      ),
      body: profileAsync.when(
        data: (_) {
            return Column(
              children: [
                _buildInfoBanner(colorScheme: colorScheme, textTheme: textTheme),
                if (hasPendingVerification)
                  Container(
                    width: double.infinity,
                    margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: DesignTokens.warning.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(_cardRadius),
                      border: Border.all(
                        color: DesignTokens.warning.withValues(alpha: 0.4),
                      ),
                    ),
                    child: Text(
                      'A verification request is pending admin approval. New service changes are locked until reviewed.',
                      style: textTheme.bodySmall?.copyWith(
                        color: DesignTokens.textHigh,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                _buildActionChips(
                  hasAllQuickPicks: hasAllQuickPicks,
                  hasAllVisible: hasAllVisible,
                  filteredServices: filteredServices,
                  colorScheme: colorScheme,
                ),
                _buildSearchField(colorScheme: colorScheme),
                _buildSelectionSummary(
                  visibleCount: filteredServices.length,
                  colorScheme: colorScheme,
                  textTheme: textTheme,
                ),
                Expanded(
                  child: filteredServices.isEmpty
                      ? Center(
                          child: Text(
                            'No services match your search',
                            style: textTheme.bodyMedium?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                        )
                      : ListView.separated(
                    padding: _screenPadding,
                    itemCount: filteredServices.length,
                    separatorBuilder: (_, __) => const SizedBox(height: _tileSpacing),
                    itemBuilder: (context, index) {
                      final entry = filteredServices[index];
                      final serviceKey = entry.key;
                      final serviceName = entry.value;
                      final isSelected = _selectedServices.contains(serviceKey);

                      return _buildServiceTile(
                        serviceKey: serviceKey,
                        serviceName: serviceName,
                        isSelected: isSelected,
                        readOnly: hasPendingVerification,
                        colorScheme: colorScheme,
                        textTheme: textTheme,
                      );
                    },
                  ),
                ),
              ],
            );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error loading profile: $e')),
      ),
      bottomNavigationBar: Container(
        padding: _screenPadding,
        decoration: BoxDecoration(
          color: DesignTokens.surface,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: SafeArea(
          child: SizedBox(
            height: 48,
            child: ElevatedButton(
              onPressed: (_isSubmittingVerification || !hasChanges || hasPendingVerification)
                  ? null
                  : _saveChanges,
              style: ElevatedButton.styleFrom(
                backgroundColor: colorScheme.primary,
                foregroundColor: colorScheme.onPrimary,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(_cardRadius)),
              ),
              child: _isSubmittingVerification
                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                : Text(
                    hasPendingVerification
                        ? 'Verification Pending'
                        : (hasChanges ? 'Request Verification' : 'No Changes'),
                  ),
            ),
          ),
        ),
      ),
    );
  }
}
