import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../authentication/domain/providers/auth_providers.dart';
import '../../../profile/data/services/provider_profile_service.dart';
import '../../../profile/domain/models/provider_profile.dart';
import '../../../profile/domain/models/provider_service_offering.dart';

/// Provider for the current provider's profile
final providerProfileStreamProvider = StreamProvider.autoDispose<ProviderProfile?>((ref) {
  final providerId = ref.watch(currentProviderIdProvider);
  if (providerId.isEmpty) return Stream.value(null);
  return ProviderProfileService().watchProfile(providerId: providerId);
});

class ServicesManagementPage extends ConsumerStatefulWidget {
  static const routeName = '/services';

  const ServicesManagementPage({super.key});

  @override
  ConsumerState<ServicesManagementPage> createState() => _ServicesManagementPageState();
}

class _ServicesManagementPageState extends ConsumerState<ServicesManagementPage> {
  final ProviderProfileService _profileService = ProviderProfileService();

  @override
  Widget build(BuildContext context) {
    final profileAsync = ref.watch(providerProfileStreamProvider);
    final providerId = ref.watch(currentProviderIdProvider);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      backgroundColor: colorScheme.surface,
      appBar: AppBar(
        backgroundColor: colorScheme.surface,
        foregroundColor: colorScheme.onSurface,
        elevation: 0,
        title: Text(
          'Services',
          style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: IconButton(
              icon: const Icon(Icons.add_circle_outline),
              onPressed: () {
                if (providerId.isNotEmpty) {
                  _showAddServiceDialog(context, providerId);
                }
              },
              tooltip: 'Add new service',
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: profileAsync.when(
          data: (profile) {
            if (profile == null) {
              return const Center(child: Text('Profile not found'));
            }


            final services = profile.serviceCatalog;

            if (services.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.handyman_outlined,
                      size: 72,
                      color: colorScheme.onSurfaceVariant.withValues(alpha: 0.4),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'No services added yet',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton.icon(
                      onPressed: () => _showAddServiceDialog(context, providerId),
                      icon: const Icon(Icons.add),
                      label: const Text('Add Your First Service'),
                    ),
                  ],
                ),
              );
            }

            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: services.length,
              itemBuilder: (context, index) {
                final service = services[index];
                return _ServiceCard(
                  service: service,
                  onToggleAvailability: () => _toggleServiceAvailability(providerId, profile, service),
                  onEdit: () => _showEditServiceDialog(context, providerId, profile, service),
                  onDelete: () => _showDeleteConfirmation(context, providerId, profile, service),
                );
              },
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stack) => Center(child: Text('Error: $error')),
        ),
      ),
    );
  }

  Future<void> _toggleServiceAvailability(
    String providerId,
    ProviderProfile profile,
    ProviderServiceOffering service,
  ) async {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Availability toggling not supported yet')),
    );
  }

  void _showAddServiceDialog(BuildContext context, String providerId) {
    showDialog(
      context: context,
      builder: (dialogContext) => _ServiceFormDialog(
        onSave: (name, description, rate, duration, isPackage, includedItems) async {
          final newService = ProviderServiceOffering(
            id: DateTime.now().millisecondsSinceEpoch.toString(),
            name: name,
            description: description,
            basePrice: double.parse(rate),
            durationMinutes: int.tryParse(duration) ?? 60,
            category: 'General', // Default category
            createdAt: DateTime.now(),
            isPackage: isPackage,
            includedItems: includedItems,
          );
          
          try {
            await _profileService.addServiceOffering(offering: newService, providerId: providerId);
            if (!context.mounted) return;
            Navigator.pop(dialogContext);
          } catch (e) {
            if (!context.mounted) return;
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Failed to add service: $e')),
            );
          }
        },
      ),
    );
  }

  void _showEditServiceDialog(
    BuildContext context,
    String providerId,
    ProviderProfile profile,
    ProviderServiceOffering service,
  ) {
    showDialog(
      context: context,
      builder: (dialogContext) => _ServiceFormDialog(
        initialName: service.name,
        initialDescription: service.description,
        initialRate: service.basePrice?.toString() ?? '',
        initialDuration: service.durationMinutes?.toString() ?? '60',
        initialIsPackage: service.isPackage,
        initialIncludedItems: service.includedItems,
        onSave: (name, description, rate, duration, isPackage, includedItems) async {
          final updatedService = service.copyWith(
            name: name,
            description: description,
            basePrice: double.tryParse(rate) ?? 0.0,
            durationMinutes: int.tryParse(duration) ?? 60,
            isPackage: isPackage,
            includedItems: includedItems,
          );
          
          final updatedCatalog = profile.serviceCatalog.map((s) {
            return s.id == service.id ? updatedService : s;
          }).toList();

          try {
            await _profileService.updateProfile(
              providerId: providerId,
              serviceCatalog: updatedCatalog,
            );
            if (context.mounted) Navigator.pop(dialogContext);
          } catch (e) {
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Failed to update service: $e')),
              );
            }
          }
        },
      ),
    );
  }

  void _showDeleteConfirmation(
    BuildContext context,
    String providerId,
    ProviderProfile profile,
    ProviderServiceOffering service,
  ) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Service'),
        content: Text('Are you sure you want to delete "${service.name}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Cancel')),
          TextButton(
            onPressed: () async {
              final updatedCatalog = profile.serviceCatalog.where((s) => s.id != service.id).toList();
              try {
                await _profileService.updateProfile(
                  providerId: providerId,
                  serviceCatalog: updatedCatalog,
                );
                if (context.mounted) Navigator.pop(dialogContext);
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Failed to delete service: $e')),
                  );
                }
              }
            },
            child: Text('Delete', style: TextStyle(color: Theme.of(context).colorScheme.error)),
          ),
        ],
      ),
    );
  }
}

/// Service card widget
class _ServiceCard extends StatelessWidget {
  final ProviderServiceOffering service;
  final VoidCallback onToggleAvailability;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _ServiceCard({
    required this.service,
    required this.onToggleAvailability,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      color: colorScheme.surfaceContainer,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: colorScheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header: Name
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    service.name,
                    style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),

            // Package Badge
            if (service.isPackage)
              Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  'Package',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: colorScheme.onPrimaryContainer,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

             // Included Items
             if (service.isPackage && service.includedItems.isNotEmpty)
               Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: service.includedItems.map((item) => Padding(
                    padding: const EdgeInsets.only(bottom: 2),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('• ', style: TextStyle(fontWeight: FontWeight.bold)),
                        Expanded(child: Text(item, style: theme.textTheme.bodySmall)),
                      ],
                    ),
                  )).toList(),
                ),
               ),

            // Description
            if (service.description != null)
              Text(
                service.description!,
                style: theme.textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant),
              ),
            const SizedBox(height: 12),

            // Rate and actions
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '\$${service.basePrice?.toStringAsFixed(2) ?? '0.00'}',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: colorScheme.primary,
                      ),
                    ),
                    Text(
                      '${service.durationMinutes ?? 60} min',
                      style: theme.textTheme.labelSmall?.copyWith(color: colorScheme.onSurfaceVariant),
                    ),
                  ],
                ),
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit_outlined),
                      onPressed: onEdit,
                      tooltip: 'Edit service',
                      iconSize: 20,
                      color: colorScheme.onSurfaceVariant,
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline),
                      onPressed: onDelete,
                      tooltip: 'Delete service',
                      iconSize: 20,
                      color: colorScheme.error,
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

/// Service form dialog for adding/editing
class _ServiceFormDialog extends StatefulWidget {
  final String? initialName;
  final String? initialDescription;
  final String? initialRate;
  final String? initialDuration;
  final bool initialIsPackage;
  final List<String> initialIncludedItems;
  final Function(
    String name,
    String description,
    String rate,
    String duration,
    bool isPackage,
    List<String> includedItems,
  ) onSave;

  const _ServiceFormDialog({
    this.initialName,
    this.initialDescription,
    this.initialRate,
    this.initialDuration,
    this.initialIsPackage = false,
    this.initialIncludedItems = const [],
    required this.onSave,
  });

  @override
  State<_ServiceFormDialog> createState() => _ServiceFormDialogState();
}

class _ServiceFormDialogState extends State<_ServiceFormDialog> {
  late TextEditingController nameController;
  late TextEditingController descriptionController;
  late TextEditingController rateController;
  late TextEditingController durationController;
  late TextEditingController includedItemsController;
  late bool isPackage;

  @override
  void initState() {
    super.initState();
    nameController = TextEditingController(text: widget.initialName ?? '');
    descriptionController = TextEditingController(text: widget.initialDescription ?? '');
    rateController = TextEditingController(text: widget.initialRate ?? '');
    durationController = TextEditingController(text: widget.initialDuration ?? '60');
    isPackage = widget.initialIsPackage;
    
    // Join items with newline for editing
    includedItemsController = TextEditingController(
      text: widget.initialIncludedItems.join('\n'),
    );
  }

  @override
  void dispose() {
    nameController.dispose();
    descriptionController.dispose();
    rateController.dispose();
    durationController.dispose();
    includedItemsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.initialName == null ? 'Add Service' : 'Edit Service'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
             Row(
              children: [
                Checkbox(
                  value: isPackage,
                  onChanged: (val) {
                    setState(() {
                      isPackage = val ?? false;
                    });
                  },
                ),
                const Text('Is this a Package?'),
              ],
            ),
            const Divider(),
            TextField(
              controller: nameController,
              decoration: InputDecoration(
                labelText: isPackage ? 'Package Name' : 'Service Name',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: descriptionController,
              decoration: InputDecoration(
                labelText: 'Description',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              ),
              maxLines: 2,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: rateController,
                    decoration: InputDecoration(
                      labelText: 'Price (\$)',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: durationController,
                    decoration: InputDecoration(
                      labelText: 'Duration (min)',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    keyboardType: TextInputType.number,
                  ),
                ),
              ],
            ),
            if (isPackage) ...[
              const SizedBox(height: 12),
              const Text('Included Items (One per line):'),
              const SizedBox(height: 8),
              TextField(
                controller: includedItemsController,
                decoration: InputDecoration(
                  hintText: '- Kitchen Deep Clean\n- Bathroom Sanitization',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                ),
                maxLines: 4,
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            if (nameController.text.isNotEmpty && rateController.text.isNotEmpty) {
              final items = isPackage
                  ? includedItemsController.text
                      .split('\n')
                      .where((s) => s.trim().isNotEmpty)
                      .toList()
                  : <String>[];
                  
              widget.onSave(
                nameController.text,
                descriptionController.text,
                rateController.text,
                durationController.text,
                isPackage,
                items,
              );
            }
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}
