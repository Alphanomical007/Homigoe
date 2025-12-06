import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../search/domain/models/service_provider.dart';
import '../../../favorites/data/favorites_service.dart';
import '../../../../shared/theme/design_tokens.dart';

class ProviderDetailsPage extends ConsumerStatefulWidget {
  final ServiceProvider provider;

  const ProviderDetailsPage({
    super.key,
    required this.provider,
  });

  @override
  ConsumerState<ProviderDetailsPage> createState() => _ProviderDetailsPageState();
}

class _ProviderDetailsPageState extends ConsumerState<ProviderDetailsPage> {
  bool _isFavorite = false;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _checkFavoriteStatus();
  }

  Future<void> _checkFavoriteStatus() async {
    final service = ref.read(favoritesServiceProvider);
    final isFav = await service.isFavorite(widget.provider.id);
    if (mounted) {
      setState(() {
        _isFavorite = isFav;
        _isLoading = false;
      });
    }
  }

  Future<void> _toggleFavorite() async {
    final service = ref.read(favoritesServiceProvider);
    try {
      await service.toggleFavorite(provider: widget.provider);
      if (mounted) {
        setState(() {
          _isFavorite = !_isFavorite;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_isFavorite 
              ? 'Added to favorites' 
              : 'Removed from favorites'),
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: DesignTokens.background,
      appBar: AppBar(
        title: Text(
          widget.provider.name,
          style: DesignTokens.headlineSmall.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        backgroundColor: DesignTokens.surface,
        elevation: 0,
        actions: [
          if (!_isLoading)
            IconButton(
              icon: Icon(
                _isFavorite ? Icons.favorite : Icons.favorite_border,
                color: _isFavorite ? DesignTokens.error : DesignTokens.textMedium,
              ),
              onPressed: _toggleFavorite,
            ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Provider Photo
            Container(
              width: double.infinity,
              height: 250,
              color: DesignTokens.surface,
              child: widget.provider.photoUrl != null
                  ? Image.network(
                      widget.provider.photoUrl!,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => _buildPlaceholder(),
                    )
                  : _buildPlaceholder(),
            ),
            
            // Provider Info
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          widget.provider.name,
                          style: DesignTokens.headlineMedium.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      if (widget.provider.isVerified)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: DesignTokens.success.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.verified,
                                size: 16,
                                color: DesignTokens.success,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                'Verified',
                                style: DesignTokens.labelSmall.copyWith(
                                  color: DesignTokens.success,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    widget.provider.category,
                    style: DesignTokens.titleMedium.copyWith(
                      color: DesignTokens.textMedium,
                    ),
                  ),
                  const SizedBox(height: 16),
                  
                  // Rating
                  Row(
                    children: [
                      Icon(Icons.star, color: DesignTokens.warning, size: 24),
                      const SizedBox(width: 8),
                      Text(
                        widget.provider.rating.toStringAsFixed(1),
                        style: DesignTokens.titleLarge.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '(${widget.provider.reviewCount} reviews)',
                        style: DesignTokens.bodyMedium.copyWith(
                          color: DesignTokens.textMedium,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  
                  // Availability
                  Row(
                    children: [
                      Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: widget.provider.isAvailable
                              ? DesignTokens.success
                              : DesignTokens.error,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        widget.provider.isAvailable ? 'Available' : 'Unavailable',
                        style: DesignTokens.bodyMedium.copyWith(
                          color: widget.provider.isAvailable
                              ? DesignTokens.success
                              : DesignTokens.error,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  
                  // Description
                  if (widget.provider.description != null) ...[
                    const SizedBox(height: 24),
                    Text(
                      'About',
                      style: DesignTokens.titleLarge.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      widget.provider.description!,
                      style: DesignTokens.bodyLarge.copyWith(
                        color: DesignTokens.textMedium,
                        height: 1.5,
                      ),
                    ),
                  ],
                  
                  // Services
                  if (widget.provider.services != null && 
                      widget.provider.services!.isNotEmpty) ...[
                    const SizedBox(height: 24),
                    Text(
                      'Services Offered',
                      style: DesignTokens.titleLarge.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: widget.provider.services!.map((service) {
                        return Chip(
                          label: Text(service),
                          backgroundColor: DesignTokens.primary.withValues(alpha: 0.1),
                          labelStyle: DesignTokens.bodySmall.copyWith(
                            color: DesignTokens.primary,
                          ),
                          side: BorderSide.none,
                        );
                      }).toList(),
                    ),
                  ],
                  
                  // Joined Date
                  if (widget.provider.joinedAt != null) ...[
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        Icon(
                          Icons.calendar_today,
                          size: 16,
                          color: DesignTokens.textMedium,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Member since ${_formatDate(widget.provider.joinedAt!)}',
                          style: DesignTokens.bodySmall.copyWith(
                            color: DesignTokens.textMedium,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlaceholder() {
    return Container(
      color: DesignTokens.primary.withValues(alpha: 0.1),
      child: Center(
        child: Icon(
          Icons.person,
          size: 80,
          color: DesignTokens.primary,
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    final months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${months[date.month - 1]} ${date.year}';
  }
}
