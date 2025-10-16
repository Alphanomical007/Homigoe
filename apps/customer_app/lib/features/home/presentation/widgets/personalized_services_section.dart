import 'package:flutter/material.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../categories/domain/models/service.dart';
import 'popular_service_preview_card.dart';

/// Personalized services section widget
class PersonalizedServicesSection extends StatelessWidget {
  final String title;
  final String subtitle;
  final List<Service> services;
  final VoidCallback? onViewAll;
  final Function(Service) onServiceTap;

  const PersonalizedServicesSection({
    super.key,
    required this.title,
    required this.subtitle,
    required this.services,
    required this.onServiceTap,
    this.onViewAll,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    if (services.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: AppSpacing.xl),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: AppSpacing.md),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: AppSpacing.xs),
                  Text(
                    subtitle,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSurface.withValues(alpha: 0.6),
                    ),
                  ),
                ],
              ),
              if (onViewAll != null)
                TextButton(
                  onPressed: onViewAll,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'View All',
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: colorScheme.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(width: AppSpacing.xs),
                      Icon(
                        Icons.arrow_forward_ios,
                        size: 14,
                        color: colorScheme.primary,
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        SizedBox(height: AppSpacing.lg),
        SizedBox(
          height: 280,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.md),
            itemCount: services.length,
            separatorBuilder: (_, __) => SizedBox(width: AppSpacing.lg),
            itemBuilder: (context, index) {
              return PopularServicePreviewCard(
                service: services[index],
                onTap: () => onServiceTap(services[index]),
              );
            },
          ),
        ),
      ],
    );
  }
}
