import 'package:flutter/material.dart';

import '../../../search/domain/models/service_provider.dart';

/// Reusable bottom sheet for viewing a provider's full profile and booking.
class ProviderProfileSheet extends StatelessWidget {
  const ProviderProfileSheet({
    super.key,
    required this.provider,
    required this.themeColor,
    required this.categoryName,
    this.selectedServiceName,
    this.onBook,
  });

  final ServiceProvider provider;
  final Color themeColor;
  final String categoryName;
  final String? selectedServiceName;
  final VoidCallback? onBook;

  /// Show this sheet as a draggable modal bottom sheet.
  static void show(
    BuildContext context, {
    required ServiceProvider provider,
    required Color themeColor,
    required String categoryName,
    String? selectedServiceName,
    VoidCallback? onBook,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => DraggableScrollableSheet(
        initialChildSize: 0.85,
        maxChildSize: 0.95,
        minChildSize: 0.5,
        builder: (ctx, scrollCtrl) => ProviderProfileSheet(
          provider: provider,
          themeColor: themeColor,
          categoryName: categoryName,
          selectedServiceName: selectedServiceName,
          onBook: onBook,
        )._buildContent(ctx, scrollCtrl),
      ),
    );
  }

  Widget _buildContent(BuildContext context, ScrollController scrollCtrl) {
    final theme = Theme.of(context);
    final p = provider;
    final initials = _initials(p.name);

    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: ListView(
        controller: scrollCtrl,
        padding: const EdgeInsets.all(20),
        children: [
          // Handle
          Center(
            child: Container(
              width: 40, height: 4,
              margin: const EdgeInsets.only(bottom: 20),
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),

          // Header
          Row(children: [
            _avatar(initials, p.photoUrl, 36),
            const SizedBox(width: 16),
            Expanded(child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Flexible(child: Text(
                    p.name,
                    style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                  )),
                  if (p.isVerified) ...[
                    const SizedBox(width: 6),
                    Icon(Icons.verified, color: Colors.blue[600], size: 20),
                  ],
                ]),
                const SizedBox(height: 4),
                if (p.rating > 0)
                  Row(children: [
                    Icon(Icons.star, color: Colors.amber[700], size: 16),
                    Text(
                      ' ${p.rating.toStringAsFixed(1)} (${p.reviewCount} reviews)',
                      style: TextStyle(color: Colors.grey[600], fontWeight: FontWeight.w500),
                    ),
                  ]),
                Text(
                  p.category,
                  style: TextStyle(color: Colors.grey[500], fontSize: 12),
                ),
              ],
            )),
          ]),

          const SizedBox(height: 20),

          // Stats row
          Row(
            children: [
              _statCard(Icons.star_outline, p.rating > 0 ? p.rating.toStringAsFixed(1) : 'New', 'Rating'),
              const SizedBox(width: 12),
              _statCard(Icons.reviews_outlined, '${p.reviewCount}', 'Reviews'),
              const SizedBox(width: 12),
              _statCard(
                p.isAvailable ? Icons.circle : Icons.circle_outlined,
                p.isAvailable ? 'Online' : 'Offline',
                'Status',
              ),
            ].map((w) => Expanded(child: w)).toList(),
          ),

          // About
          if (p.description != null && p.description!.isNotEmpty) ...[
            const SizedBox(height: 20),
            Text('About', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Text(p.description!, style: TextStyle(color: Colors.grey[600], height: 1.5)),
          ],

          // Services offered
          if (p.services != null && p.services!.isNotEmpty) ...[
            const SizedBox(height: 20),
            Text('Services Offered', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8, runSpacing: 8,
              children: p.services!.map((s) => Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: themeColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: themeColor.withValues(alpha: 0.3)),
                ),
                child: Text(s, style: TextStyle(color: themeColor, fontWeight: FontWeight.w600, fontSize: 13)),
              )).toList(),
            ),
          ],

          const SizedBox(height: 24),

          // Booking card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: themeColor.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: themeColor.withValues(alpha: 0.2)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (selectedServiceName != null) ...[
                  Text('Service', style: TextStyle(color: Colors.grey[600], fontSize: 12)),
                  Text(selectedServiceName!, style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: themeColor)),
                  const SizedBox(height: 12),
                ],
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: p.isAvailable ? () {
                      Navigator.pop(context);
                      onBook?.call();
                    } : null,
                    icon: const Icon(Icons.calendar_today, size: 18),
                    label: Text(p.isAvailable ? 'Book Now' : 'Currently Unavailable'),
                    style: FilledButton.styleFrom(
                      backgroundColor: themeColor,
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                    ),
                  ),
                ),
              ],
            ),
          ),

          SizedBox(height: MediaQuery.of(context).padding.bottom + 16),
        ],
      ),
    );
  }

  Widget _avatar(String initials, String? photoUrl, double radius) {
    if (photoUrl != null && photoUrl.isNotEmpty) {
      return CircleAvatar(
        radius: radius,
        backgroundImage: NetworkImage(photoUrl),
        onBackgroundImageError: (_, __) {},
        child: Text(initials, style: TextStyle(color: themeColor, fontWeight: FontWeight.w800, fontSize: radius * 0.6)),
      );
    }
    return CircleAvatar(
      radius: radius,
      backgroundColor: themeColor.withValues(alpha: 0.15),
      child: Text(initials, style: TextStyle(color: themeColor, fontWeight: FontWeight.w800, fontSize: radius * 0.6)),
    );
  }

  Widget _statCard(IconData icon, String value, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Column(children: [
        Icon(icon, color: themeColor, size: 20),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
        Text(label, style: TextStyle(color: Colors.grey[500], fontSize: 10)),
      ]),
    );
  }

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.length >= 2) return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    if (parts.isNotEmpty && parts[0].isNotEmpty) return parts[0][0].toUpperCase();
    return '?';
  }

  @override
  Widget build(BuildContext context) {
    // Not used directly — use ProviderProfileSheet.show() instead.
    return const SizedBox.shrink();
  }
}
