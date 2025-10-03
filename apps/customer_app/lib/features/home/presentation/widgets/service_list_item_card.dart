import 'package:flutter/material.dart';

/// Data model for services
class ServiceData {
  const ServiceData({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.estimatedTime,
    this.suggestedAddress,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final String estimatedTime;
  final String? suggestedAddress;
}

/// A reusable card widget for displaying service items in the home page.
/// 
/// Uses the Material 3 cardTheme from the app's ThemeData for consistent styling.
/// Each card displays service information with an icon, title, subtitle,
/// estimated time, and a booking button.
class ServiceListItemCard extends StatelessWidget {
  const ServiceListItemCard({
    super.key,
    required this.service,
    required this.onTap,
  });

  final ServiceData service;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;

    return Card(
      // Card automatically uses cardTheme from ThemeData
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              // Service icon with gradient background
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: <Color>[
                      colorScheme.primary.withValues(alpha: 0.12),
                      colorScheme.primary.withValues(alpha: 0.05),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Icon(
                  service.icon,
                  color: colorScheme.primary,
                  size: 26,
                ),
              ),
              const SizedBox(width: 16),
              
              // Service details
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    // Service title (uses theme typography)
                    Text(
                      service.title,
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 6),
                    
                    // Service subtitle/description
                    Text(
                      service.subtitle,
                      style: textTheme.bodyMedium?.copyWith(
                        color: textTheme.bodyMedium?.color?.withValues(alpha: 0.75),
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 12),
                    
                    // Estimated time and book button
                    Row(
                      children: <Widget>[
                        Icon(
                          Icons.schedule,
                          size: 16,
                          color: colorScheme.primary,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          service.estimatedTime,
                          style: textTheme.bodySmall,
                        ),
                        const Spacer(),
                        FilledButton.tonal(
                          onPressed: onTap,
                          style: FilledButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 10,
                            ),
                          ),
                          child: const Text('Book'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
