import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/firestore_category_repository.dart';
import '../../domain/models/main_category.dart';
import '../../domain/models/service.dart';
import '../../domain/models/sub_category.dart';
import '../../../discovery/data/repositories/service_discovery_repository.dart';
import '../../../../core/services/location_service.dart';

typedef ServiceHierarchy = ({
  MainCategory mainCategory,
  SubCategory subCategory,
  Service service,
});

final categoryRepositoryProvider = Provider<FirestoreCategoryRepository>((ref) {
  return FirestoreCategoryRepository();
});

final mainCategoriesProvider = StreamProvider<List<MainCategory>>((ref) {
  return ref.watch(categoryRepositoryProvider).watchMainCategories();
});

/// Filters categories based on service availability (Geo-fencing & Provider status)
final availableCategoriesProvider = FutureProvider<List<MainCategory>>((ref) async {
  final categories = await ref.watch(mainCategoriesProvider.future);
  final userPos = await ref.watch(userLocationProvider.future);
  final discoveryRepo = ref.read(serviceDiscoveryRepositoryProvider);

  String normalizeKey(String value) {
    final v = value.trim().toLowerCase();
    // Keep it forgiving: remove spaces/punctuation so "Fan Installation" matches "fan_installation".
    return v.replaceAll(RegExp(r'[^a-z0-9]+'), '');
  }

  if (userPos == null) {
    // If location denied or unavailable, maybe show limited services or all (fallback)?
    // Strategy: Show all but warn? Or hide?
    // Let's default to SHOW ALL for now if location is unknown, to avoid blocking users with GPS off.
    return categories;
  }

  // Batch Check
  final availableServices = await discoveryRepo.getAvailableServiceIds(
    userPos.latitude,
    userPos.longitude,
  );

  // Safety fallback: if discovery returns nothing, don't blank the home screen.
  // This can happen due to provider schema changes, network issues, or no online providers.
  if (availableServices.isEmpty) {
    return categories;
  }

  final normalizedAvailable = availableServices
      .map(normalizeKey)
      .where((k) => k.isNotEmpty)
      .toSet();

  // Filter Categories -> SubCategories -> Services
  final filteredCategories = <MainCategory>[];

  for (final category in categories) {
    final filteredSubCategories = <SubCategory>[];

    for (final sub in category.subCategories) {
      final filteredServices = <Service>[];

      for (final service in sub.services) {
        // Allow if service is available nearby OR is a remote service
        final matchesAvailability = normalizedAvailable.contains(normalizeKey(service.id)) ||
            normalizedAvailable.contains(normalizeKey(service.name));
        if (service.isRemote || matchesAvailability) {
          filteredServices.add(service);
        }
      }

      if (filteredServices.isNotEmpty) {
        filteredSubCategories.add(sub.copyWith(services: filteredServices));
      }
    }

    if (filteredSubCategories.isNotEmpty) {
      filteredCategories.add(category.copyWith(subCategories: filteredSubCategories));
    }
  }

  // Safety fallback: never let the Home screen go blank due to schema/key mismatches.
  if (filteredCategories.isEmpty) {
    return categories;
  }

  return filteredCategories;
});

final mainCategoryByIdProvider =
    Provider.family<AsyncValue<MainCategory?>, String>((ref, id) {
      return ref.watch(mainCategoriesProvider).whenData((categories) {
        for (final category in categories) {
          if (category.id == id) return category;
        }
        return null;
      });
    });

final subCategoryByIdProvider =
    Provider.family<AsyncValue<SubCategory?>, String>((ref, id) {
      return ref.watch(mainCategoriesProvider).whenData((categories) {
        for (final category in categories) {
          for (final subCategory in category.subCategories) {
            if (subCategory.id == id) return subCategory;
          }
        }
        return null;
      });
    });

final serviceByIdProvider = Provider.family<AsyncValue<Service?>, String>((
  ref,
  id,
) {
  return ref.watch(mainCategoriesProvider).whenData((categories) {
    for (final category in categories) {
      for (final subCategory in category.subCategories) {
        for (final service in subCategory.services) {
          if (service.id == id) return service;
        }
      }
    }
    return null;
  });
});

final serviceHierarchyProvider =
    Provider.family<AsyncValue<ServiceHierarchy?>, String>((ref, id) {
      return ref.watch(mainCategoriesProvider).whenData((categories) {
        for (final category in categories) {
          for (final subCategory in category.subCategories) {
            for (final service in subCategory.services) {
              if (service.id == id) {
                return (
                  mainCategory: category,
                  subCategory: subCategory,
                  service: service,
                );
              }
            }
          }
        }
        return null;
      });
    });

final popularServicesProvider = Provider<AsyncValue<List<Service>>>((ref) {
  return ref.watch(availableCategoriesProvider).whenData((categories) {
    final popular = <Service>[];
    for (final category in categories) {
      for (final subCategory in category.subCategories) {
        for (final service in subCategory.services) {
          if (service.isPopular) {
            popular.add(service);
          }
        }
      }
    }
    popular.sort((a, b) => b.rating.compareTo(a.rating));
    return popular;
  });
});
