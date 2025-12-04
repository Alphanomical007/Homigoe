import 'package:flutter/material.dart';

import '../../../../config/ui_toggle.dart';
import '../../domain/models/main_category.dart';
import '../../domain/models/service.dart';
import '../../domain/models/sub_category.dart';
import 'services_listing_page.dart' as modern;

/// Wrapper that lets us flip between the modern service listing page and a
/// simplified legacy-friendly view through the global `USE_V2_UI` toggle.
class ServicesListingWrapper extends StatelessWidget {
  final MainCategory mainCategory;
  final SubCategory subCategory;

  const ServicesListingWrapper({
    super.key,
    required this.mainCategory,
    required this.subCategory,
  });

  @override
  Widget build(BuildContext context) {
    debugPrint('ServicesListingWrapper: USE_V2_UI=$USE_V2_UI (subcategory: ${subCategory.name})');

    if (USE_V2_UI) {
      return modern.ServicesListingPage(
        mainCategory: mainCategory,
        subCategory: subCategory,
      );
    }

    return _LegacyServicesListingPage(
      mainCategory: mainCategory,
      subCategory: subCategory,
    );
  }
}

class _LegacyServicesListingPage extends StatelessWidget {
  final MainCategory mainCategory;
  final SubCategory subCategory;

  const _LegacyServicesListingPage({
    required this.mainCategory,
    required this.subCategory,
  });

  @override
  Widget build(BuildContext context) {
    final services = List<Service>.from(subCategory.services)
      ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));

    return Scaffold(
      appBar: AppBar(
        title: Text(subCategory.name),
      ),
      body: services.isEmpty
          ? const _LegacyEmptyState()
          : ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
              itemBuilder: (context, index) {
                final service = services[index];
                return ListTile(
                  contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                  title: Text(service.name, style: Theme.of(context).textTheme.titleMedium),
                  subtitle: Text(
                    service.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text('₹${service.basePrice.toStringAsFixed(0)}'),
                      if (service.durationMinutes > 0)
                        Text(
                          '${service.durationMinutes} mins',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                    ],
                  ),
                  onTap: () => _openLegacyDetail(context, service),
                );
              },
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemCount: services.length,
            ),
    );
  }

  void _openLegacyDetail(BuildContext context, Service service) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => _LegacyServiceDetailPage(
          mainCategory: mainCategory,
          subCategory: subCategory,
          service: service,
        ),
      ),
    );
  }
}

class _LegacyEmptyState extends StatelessWidget {
  const _LegacyEmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.home_repair_service_outlined, size: 48),
            const SizedBox(height: 16),
            Text(
              'Services coming soon',
              style: Theme.of(context).textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'We\'re updating this subcategory. Switch the feature flag back on when ready.',
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _LegacyServiceDetailPage extends StatelessWidget {
  final MainCategory mainCategory;
  final SubCategory subCategory;
  final Service service;

  const _LegacyServiceDetailPage({
    required this.mainCategory,
    required this.subCategory,
    required this.service,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(service.name),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: mainCategory.gradient,
                borderRadius: BorderRadius.circular(16),
              ),
              child: SizedBox(
                height: 140,
                width: double.infinity,
                child: Icon(
                  mainCategory.icon,
                  color: Colors.white.withValues(alpha: 0.85),
                  size: 64,
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              subCategory.name,
              style: Theme.of(context).textTheme.labelLarge,
            ),
            const SizedBox(height: 12),
            Text(
              service.name,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Text(service.description),
            const SizedBox(height: 16),
            Text(
              'Starts at ₹${service.basePrice.toStringAsFixed(0)}',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            if (service.durationMinutes > 0) ...[
              const SizedBox(height: 8),
              Text('Duration: ${service.durationMinutes} minutes'),
            ],
          ],
        ),
      ),
    );
  }
}
