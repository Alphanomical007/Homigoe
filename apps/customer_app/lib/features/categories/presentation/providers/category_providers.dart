import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/firestore_category_repository.dart';
import '../../domain/models/main_category.dart';
import '../../domain/models/service.dart';
import '../../domain/models/sub_category.dart';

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
  return ref.watch(mainCategoriesProvider).whenData((categories) {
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
