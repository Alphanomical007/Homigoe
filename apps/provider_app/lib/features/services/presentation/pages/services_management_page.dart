import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../shared/theme/app_text_styles.dart';

/// Service model for display
class ServiceModel {
  final String id;
  final String name;
  final String description;
  final double hourlyRate;
  final bool isAvailable;
  final String category;

  const ServiceModel({
    required this.id,
    required this.name,
    required this.description,
    required this.hourlyRate,
    required this.isAvailable,
    required this.category,
  });

  ServiceModel copyWith({
    String? id,
    String? name,
    String? description,
    double? hourlyRate,
    bool? isAvailable,
    String? category,
  }) {
    return ServiceModel(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      hourlyRate: hourlyRate ?? this.hourlyRate,
      isAvailable: isAvailable ?? this.isAvailable,
      category: category ?? this.category,
    );
  }
}

/// Riverpod provider for services list
final servicesListProvider = StateProvider<List<ServiceModel>>((ref) {
  return [
    ServiceModel(
      id: '1',
      name: 'Plumbing Repairs',
      description: 'General plumbing maintenance and repairs',
      hourlyRate: 45.00,
      isAvailable: true,
      category: 'Plumbing',
    ),
    ServiceModel(
      id: '2',
      name: 'Electrical Work',
      description: 'Wiring, installation, troubleshooting',
      hourlyRate: 55.00,
      isAvailable: true,
      category: 'Electrical',
    ),
    ServiceModel(
      id: '3',
      name: 'Cleaning Service',
      description: 'House and office cleaning',
      hourlyRate: 30.00,
      isAvailable: false,
      category: 'Cleaning',
    ),
  ];
});

/// Provider to toggle service availability
final toggleServiceProvider = Provider<Function>((ref) {
  return (ServiceModel service) {
    final services = ref.read(servicesListProvider);
    final index = services.indexWhere((s) => s.id == service.id);
    if (index != -1) {
      final updated = services[index].copyWith(isAvailable: !services[index].isAvailable);
      final newList = [...services];
      newList[index] = updated;
      ref.read(servicesListProvider.notifier).state = newList;
    }
  };
});

class ServicesManagementPage extends ConsumerWidget {
  static const routeName = '/services';

  const ServicesManagementPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final services = ref.watch(servicesListProvider);
    final toggleService = ref.watch(toggleServiceProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        title: Text('Services', style: AppTextStyles.h6.copyWith(fontWeight: FontWeight.w600)),
        actions: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: IconButton(
              icon: const Icon(Icons.add_circle_outline),
              onPressed: () {
                // Add service dialog
                _showAddServiceDialog(context, ref);
              },
              tooltip: 'Add new service',
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: services.isEmpty
            ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.handyman_outlined, size: 72, color: AppColors.textSecondary.withValues(alpha: 0.4)),
                    const SizedBox(height: 12),
                    Text('No services added yet', style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary)),
                    const SizedBox(height: 24),
                    ElevatedButton.icon(
                      onPressed: () => _showAddServiceDialog(context, ref),
                      icon: const Icon(Icons.add),
                      label: const Text('Add Your First Service'),
                    ),
                  ],
                ),
              )
            : ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: services.length,
                itemBuilder: (context, index) {
                  final service = services[index];
                  return _ServiceCard(
                    service: service,
                    onToggleAvailability: () => toggleService(service),
                    onEdit: () => _showEditServiceDialog(context, ref, service),
                    onDelete: () => _showDeleteConfirmation(context, ref, service),
                  );
                },
              ),
      ),
    );
  }

  void _showAddServiceDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => _ServiceFormDialog(
        onSave: (name, description, rate) {
          final newService = ServiceModel(
            id: DateTime.now().millisecondsSinceEpoch.toString(),
            name: name,
            description: description,
            hourlyRate: double.parse(rate),
            isAvailable: true,
            category: 'General',
          );
          final services = ref.read(servicesListProvider);
          ref.read(servicesListProvider.notifier).state = [...services, newService];
          Navigator.pop(context);
        },
      ),
    );
  }

  void _showEditServiceDialog(BuildContext context, WidgetRef ref, ServiceModel service) {
    showDialog(
      context: context,
      builder: (context) => _ServiceFormDialog(
        initialName: service.name,
        initialDescription: service.description,
        initialRate: service.hourlyRate.toString(),
        onSave: (name, description, rate) {
          final updated = service.copyWith(
            name: name,
            description: description,
            hourlyRate: double.parse(rate),
          );
          final services = ref.read(servicesListProvider);
          final index = services.indexWhere((s) => s.id == service.id);
          if (index != -1) {
            final newList = [...services];
            newList[index] = updated;
            ref.read(servicesListProvider.notifier).state = newList;
          }
          Navigator.pop(context);
        },
      ),
    );
  }

  void _showDeleteConfirmation(BuildContext context, WidgetRef ref, ServiceModel service) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Service'),
        content: Text('Are you sure you want to delete "${service.name}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              final services = ref.read(servicesListProvider);
              ref.read(servicesListProvider.notifier).state = services.where((s) => s.id != service.id).toList();
              Navigator.pop(context);
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}

/// Service card widget with availability toggle
class _ServiceCard extends StatelessWidget {
  final ServiceModel service;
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
    return Card(
      color: AppColors.surface,
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header: Name and availability toggle
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    service.name,
                    style: AppTextStyles.bodyLarge.copyWith(fontWeight: FontWeight.w600),
                  ),
                ),
                GestureDetector(
                  onTap: onToggleAvailability,
                  child: Semantics(
                    button: true,
                    enabled: true,
                    label: 'Toggle ${service.name} availability',
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: service.isAvailable ? AppColors.success.withValues(alpha: 0.2) : AppColors.error.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: service.isAvailable ? AppColors.success : AppColors.error,
                        ),
                      ),
                      child: Text(
                        service.isAvailable ? 'Available' : 'Unavailable',
                        style: AppTextStyles.bodySmall.copyWith(
                          fontWeight: FontWeight.w600,
                          color: service.isAvailable ? AppColors.success : AppColors.error,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),

            // Description
            Text(
              service.description,
              style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 12),

            // Rate and actions
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '\$${service.hourlyRate.toStringAsFixed(2)}/hr',
                  style: AppTextStyles.bodyLarge.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                ),
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit_outlined),
                      onPressed: onEdit,
                      tooltip: 'Edit service',
                      iconSize: 20,
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline),
                      onPressed: onDelete,
                      tooltip: 'Delete service',
                      iconSize: 20,
                      color: AppColors.error,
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
  final Function(String name, String description, String rate) onSave;

  const _ServiceFormDialog({
    this.initialName,
    this.initialDescription,
    this.initialRate,
    required this.onSave,
  });

  @override
  State<_ServiceFormDialog> createState() => _ServiceFormDialogState();
}

class _ServiceFormDialogState extends State<_ServiceFormDialog> {
  late TextEditingController nameController;
  late TextEditingController descriptionController;
  late TextEditingController rateController;

  @override
  void initState() {
    super.initState();
    nameController = TextEditingController(text: widget.initialName ?? '');
    descriptionController = TextEditingController(text: widget.initialDescription ?? '');
    rateController = TextEditingController(text: widget.initialRate ?? '');
  }

  @override
  void dispose() {
    nameController.dispose();
    descriptionController.dispose();
    rateController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.initialName == null ? 'Add Service' : 'Edit Service'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: InputDecoration(
                labelText: 'Service Name',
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
            TextField(
              controller: rateController,
              decoration: InputDecoration(
                labelText: 'Hourly Rate (\$)',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              ),
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
            ),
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
              widget.onSave(
                nameController.text,
                descriptionController.text,
                rateController.text,
              );
            }
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}
