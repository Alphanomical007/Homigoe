import 'package:flutter/material.dart';
import '../../../../core/constants/app_spacing.dart';

/// Trust signals card to show provider credibility and social proof
class TrustSignalsCard extends StatelessWidget {
  final int totalBookings;
  final double averageRating;
  final int totalReviews;
  final String? memberSince;
  final List<String>? badges;

  const TrustSignalsCard({
    super.key,
    required this.totalBookings,
    required this.averageRating,
    required this.totalReviews,
    this.memberSince,
    this.badges,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      margin: EdgeInsets.symmetric(horizontal: AppSpacing.md),
      padding: EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: colorScheme.primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: colorScheme.primary.withValues(alpha: 0.2),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _TrustMetric(
                icon: Icons.shopping_bag_outlined,
                label: 'Bookings',
                value: totalBookings > 999
                    ? '${(totalBookings / 1000).toStringAsFixed(1)}k+'
                    : '$totalBookings',
              ),
              _TrustMetric(
                icon: Icons.star,
                label: 'Rating',
                value: averageRating.toStringAsFixed(1),
                color: Colors.amber,
              ),
              _TrustMetric(
                icon: Icons.people_outline,
                label: 'Reviews',
                value: totalReviews > 999
                    ? '${(totalReviews / 1000).toStringAsFixed(1)}k+'
                    : '$totalReviews',
              ),
            ],
          ),
          if (memberSince != null || (badges?.isNotEmpty ?? false)) ...[
            SizedBox(height: AppSpacing.md),
            Divider(
              color: colorScheme.outline.withValues(alpha: 0.2),
            ),
            SizedBox(height: AppSpacing.md),
            Row(
              children: [
                if (memberSince != null) ...[
                  Icon(
                    Icons.verified_user,
                    size: 16,
                    color: colorScheme.primary,
                  ),
                  SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      'Member since $memberSince',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurface.withValues(alpha: 0.7),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],
          if (badges?.isNotEmpty ?? false) ...[
            SizedBox(height: AppSpacing.md),
            Wrap(
              spacing: AppSpacing.sm,
              children: badges!.map((badge) {
                return Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm + AppSpacing.xs,
                    vertical: AppSpacing.xs / 2,
                  ),
                  decoration: BoxDecoration(
                    color: colorScheme.primary.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    badge,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: colorScheme.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ],
      ),
    );
  }
}

class _TrustMetric extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color? color;

  const _TrustMetric({
    required this.icon,
    required this.label,
    required this.value,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Column(
      children: [
        Icon(
          icon,
          size: 24,
          color: color ?? colorScheme.primary,
        ),
        SizedBox(height: AppSpacing.xs),
        Text(
          value,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: AppSpacing.xs / 2),
        Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: colorScheme.onSurface.withValues(alpha: 0.6),
          ),
        ),
      ],
    );
  }
}
