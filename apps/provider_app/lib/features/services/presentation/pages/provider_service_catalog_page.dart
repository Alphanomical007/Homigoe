
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../shared/theme/design_tokens.dart';
import '../../../authentication/domain/providers/auth_providers.dart';
import '../../../profile/presentation/providers/profile_providers.dart';

class ProviderServiceCatalogPage extends ConsumerStatefulWidget {
  const ProviderServiceCatalogPage({super.key});

  @override
  ConsumerState<ProviderServiceCatalogPage> createState() => _ProviderServiceCatalogPageState();
}

class _ProviderServiceCatalogPageState extends ConsumerState<ProviderServiceCatalogPage> {
  // Predefined list of services matching strict IDs from seed data
  final Map<String, String> _availableServices = {
    'cleaning': 'Home Cleaning',
    'pest_control': 'Pest Control',
    'plumbing': 'Plumbing',
    'electrical': 'Electrical',
    'painting': 'Painting',
    'carpentry': 'Carpentry',
    'ac_repair': 'AC Repair',
    'appliance_repair': 'Appliance Repair',
    'salon_at_home': 'Salon at Home',
  };

  Set<String> _selectedServices = {};
  Set<String> _initialServices = {};
  bool _isLoading = false;
  final TextEditingController _searchController = TextEditingController();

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
    final profile = ref.read(providerProfileStreamProvider).valueOrNull;
    if (profile != null) {
      setState(() {
        _selectedServices = Set.from(profile.services);
        _initialServices = Set.from(profile.services);
      });
    }
  }

  Future<void> _saveChanges() async {
    setState(() => _isLoading = true);
    final providerId = ref.read(currentProviderIdProvider);
    
    try {
      if (providerId.isEmpty) throw 'Provider ID not found';
      
      final servicesList = _selectedServices.toList();
      
      await ref.read(providerProfileServiceProvider).updateProfile(
        providerId: providerId,
        services: servicesList,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Services updated successfully'),
            backgroundColor: DesignTokens.success,
          ),
        );
        Navigator.pop(context);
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
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Watch profile just in case it updates elsewhere
    final profileAsync = ref.watch(providerProfileStreamProvider);
    final bool hasChanges =
      _selectedServices.length != _initialServices.length ||
      !_selectedServices.containsAll(_initialServices);
    final String searchQuery = _searchController.text.trim().toLowerCase();
    final filteredServices = _availableServices.entries
      .where((entry) => searchQuery.isEmpty || entry.value.toLowerCase().contains(searchQuery))
      .toList(growable: false);

    return Scaffold(
      backgroundColor: DesignTokens.background,
      appBar: AppBar(
        title: const Text('Service Catalog'),
        backgroundColor: DesignTokens.surface,
        scrolledUnderElevation: 0,
      ),
      body: profileAsync.when(
        data: (profile) {
            // Re-sync logical selection if needed (optional strategy)
            // For now, we rely on local state initialized once to allow editing
            
            return Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  color: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
                  child: Row(
                    children: [
                      Icon(Icons.info_outline, color: Theme.of(context).colorScheme.primary),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Select the services you offer. Customers will see these on your profile.',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                  child: TextField(
                    controller: _searchController,
                    onChanged: (_) => setState(() {}),
                    textInputAction: TextInputAction.search,
                    decoration: InputDecoration(
                      hintText: 'Search services',
                      prefixIcon: const Icon(Icons.search_rounded),
                      suffixIcon: _searchController.text.trim().isEmpty
                          ? null
                          : IconButton(
                              onPressed: () {
                                _searchController.clear();
                                setState(() {});
                              },
                              icon: const Icon(Icons.clear),
                            ),
                      filled: true,
                      fillColor: Theme.of(context).colorScheme.surface,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                  child: Row(
                    children: [
                      Text(
                        '${_selectedServices.length} selected',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const Spacer(),
                      TextButton(
                        onPressed: _selectedServices.isEmpty
                            ? null
                            : () => setState(() => _selectedServices.clear()),
                        child: const Text('Clear all'),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: filteredServices.isEmpty
                      ? Center(
                          child: Text(
                            'No services match your search',
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: Theme.of(context).colorScheme.onSurfaceVariant,
                            ),
                          ),
                        )
                      : ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: filteredServices.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final entry = filteredServices[index];
                      final serviceKey = entry.key;
                      final serviceName = entry.value;
                      final isSelected = _selectedServices.contains(serviceKey);

                      return InkWell(
                        onTap: () {
                          setState(() {
                            if (isSelected) {
                              _selectedServices.remove(serviceKey);
                            } else {
                              _selectedServices.add(serviceKey);
                            }
                          });
                        },
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          decoration: BoxDecoration(
                            color: isSelected 
                                ? Theme.of(context).colorScheme.primaryContainer.withValues(alpha: 0.2)
                                : Theme.of(context).colorScheme.surface,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isSelected
                                  ? Theme.of(context).colorScheme.primary
                                  : Theme.of(context).colorScheme.outlineVariant,
                              width: isSelected ? 1.5 : 1,
                            ),
                          ),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.1)
                                      : Theme.of(context).colorScheme.surfaceContainerHighest,
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  // Simplified icon mapping logic could be added here
                                  Icons.handyman_outlined, 
                                  size: 20,
                                  color: isSelected 
                                      ? Theme.of(context).colorScheme.primary
                                      : Theme.of(context).colorScheme.onSurfaceVariant,
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Text(
                                  serviceName,
                                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                  ),
                                ),
                              ),
                              if (isSelected)
                                Icon(
                                  Icons.check_circle,
                                  color: Theme.of(context).colorScheme.primary,
                                ),
                            ],
                          ),
                        ),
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
        padding: const EdgeInsets.all(16),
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
              onPressed: (_isLoading || !hasChanges) ? null : _saveChanges,
              style: ElevatedButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.primary,
                foregroundColor: Theme.of(context).colorScheme.onPrimary,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: _isLoading 
                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                : Text(hasChanges ? 'Save Changes' : 'No Changes'),
            ),
          ),
        ),
      ),
    );
  }
}
