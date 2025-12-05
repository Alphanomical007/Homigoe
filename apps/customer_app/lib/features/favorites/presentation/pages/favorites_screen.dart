import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:homigo/features/favorites/data/favorites_service.dart';
import 'package:homigo/shared/theme/design_tokens.dart';
import 'package:homigo/features/search/domain/models/service_provider.dart';
import 'package:homigo/features/services/presentation/pages/provider_details_page.dart';

class FavoritesScreen extends ConsumerWidget {
  static const routeName = '/favorites';

  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favoritesAsync = ref.watch(favoritesStreamProvider);

    return Scaffold(
      backgroundColor: DesignTokens.background,
      appBar: AppBar(
        title: Text(
          'Favorite Providers',
          style: DesignTokens.headlineSmall.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        backgroundColor: DesignTokens.surface,
        elevation: 0,
        centerTitle: false,
      ),
      body: favoritesAsync.when(
        data: (favorites) {
          if (favorites.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.favorite_border,
                    size: 64,
                    color: DesignTokens.textDisabled,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No favorites yet',
                    style: DesignTokens.titleMedium.copyWith(
                      color: DesignTokens.textDisabled,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Save providers you love to find them here later',
                    style: DesignTokens.bodyMedium.copyWith(
                      color: DesignTokens.textDisabled,
                    ),
                  ),
                ],
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: favorites.length,
            separatorBuilder: (context, index) => const SizedBox(height: 16),
            itemBuilder: (context, index) {
              final favorite = favorites[index];
              return Card(
                elevation: 0,
                color: DesignTokens.surface,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(color: DesignTokens.border),
                ),
                child: InkWell(
                  onTap: () {
                    // Navigate to provider details
                    // We need to reconstruct a minimal ServiceProvider object or fetch it
                    // Ideally we should navigate by ID and let the details page fetch
                    // For now, let's create a minimal object since the details page might expect it
                    // Or better, update ProviderDetailsPage to accept ID.
                    // Assuming ProviderDetailsPage takes a ServiceProvider:
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ProviderDetailsPage(
                          provider: ServiceProvider(
                            id: favorite.providerId,
                            name: favorite.providerName,
                            category: favorite.serviceCategory,
                            photoUrl: favorite.providerPhoto,
                            rating: favorite.rating,
                            reviewCount: favorite.reviewCount,
                            // Defaults/Unknowns
                            description: '', 
                            hourlyRate: 0,
                            isOnline: false,
                            latitude: 0,
                            longitude: 0,
                          ),
                        ),
                      ),
                    );
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: favorite.providerPhoto != null
                              ? Image.network(
                                  favorite.providerPhoto!,
                                  width: 60,
                                  height: 60,
                                  fit: BoxFit.cover,
                                )
                              : Container(
                                  width: 60,
                                  height: 60,
                                  color: DesignTokens.primary.withOpacity(0.1),
                                  child: Icon(Icons.person, color: DesignTokens.primary),
                                ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                favorite.providerName,
                                style: DesignTokens.titleMedium,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                favorite.serviceCategory,
                                style: DesignTokens.bodySmall.copyWith(
                                  color: DesignTokens.textMedium,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  Icon(Icons.star, size: 16, color: DesignTokens.warning),
                                  const SizedBox(width: 4),
                                  Text(
                                    favorite.rating.toStringAsFixed(1),
                                    style: DesignTokens.labelSmall.copyWith(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    '(${favorite.reviewCount})',
                                    style: DesignTokens.labelSmall.copyWith(
                                      color: DesignTokens.textMedium,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        Icon(Icons.favorite, color: DesignTokens.error),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Error: $err')),
      );
    }
}
