import 'package:flutter/material.dart';
import '../../theme/design_tokens.dart';

/// Modern elevated card with consistent styling
class ModernCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final VoidCallback? onTap;
  final Color? color;
  final double? elevation;
  
  const ModernCard({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.onTap,
    this.color,
    this.elevation,
  });
  
  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    final content = Padding(
      padding: padding ?? EdgeInsets.all(DesignTokens.spacing16),
      child: child,
    );

    return Card(
      elevation: elevation ?? 0,
      margin: margin ?? EdgeInsets.all(DesignTokens.spacing12),
      color: color ?? DesignTokens.surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        side: BorderSide(
          color: colorScheme.outlineVariant.withValues(alpha: 0.6),
        ),
        borderRadius: BorderRadius.circular(DesignTokens.radiusLg),
      ),
      clipBehavior: Clip.antiAlias,
      child: onTap == null
          ? content
          : InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(DesignTokens.radiusLg),
              splashColor: colorScheme.primary.withValues(alpha: 0.1),
              highlightColor: colorScheme.primary.withValues(alpha: 0.04),
              child: content,
            ),
    );
  }
}

/// Info card with icon
class InfoCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color? iconColor;
  final VoidCallback? onTap;
  
  const InfoCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    this.iconColor,
    this.onTap,
  });
  
  @override
  Widget build(BuildContext context) {
    return ModernCard(
      onTap: onTap,
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(DesignTokens.spacing12),
            decoration: BoxDecoration(
              color: (iconColor ?? DesignTokens.primary).withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
            ),
            child: Icon(
              icon,
              color: iconColor ?? DesignTokens.primary,
              size: 28,
            ),
          ),
          SizedBox(width: DesignTokens.spacing16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: DesignTokens.titleMedium.copyWith(
                    color: DesignTokens.textHigh,
                  ),
                ),
                SizedBox(height: DesignTokens.spacing4),
                Text(
                  subtitle,
                  style: DesignTokens.bodyMedium.copyWith(
                    color: DesignTokens.textMuted,
                  ),
                ),
              ],
            ),
          ),
          if (onTap != null)
            Icon(
              Icons.chevron_right,
              color: DesignTokens.textMuted,
            ),
        ],
      ),
    );
  }
}

/// Stat card with metric display
class StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color? color;
  final String? trend;
  final bool isPositiveTrend;
  final VoidCallback? onTap;
  
  const StatCard({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    this.color,
    this.trend,
    this.isPositiveTrend = true,
    this.onTap,
  });
  
  @override
  Widget build(BuildContext context) {
    final cardColor = color ?? DesignTokens.primary;
    
    return ModernCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final iconBadge = Container(
                padding: EdgeInsets.all(DesignTokens.spacing8),
                decoration: BoxDecoration(
                  color: cardColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(DesignTokens.radiusSm),
                ),
                child: Icon(
                  icon,
                  color: cardColor,
                  size: 20,
                ),
              );

              final trendBadge = trend == null
                  ? null
                  : Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: DesignTokens.spacing8,
                        vertical: DesignTokens.spacing4,
                      ),
                      decoration: BoxDecoration(
                        color: (isPositiveTrend ? DesignTokens.success : DesignTokens.error)
                            .withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(DesignTokens.radiusSm),
                      ),
                      child: Text.rich(
                        TextSpan(
                          style: DesignTokens.caption.copyWith(
                            color: isPositiveTrend
                                ? DesignTokens.success
                                : DesignTokens.error,
                            fontWeight: FontWeight.w600,
                          ),
                          children: [
                            WidgetSpan(
                              alignment: PlaceholderAlignment.middle,
                              child: Icon(
                                isPositiveTrend
                                    ? Icons.trending_up
                                    : Icons.trending_down,
                                size: 14,
                                color: isPositiveTrend
                                    ? DesignTokens.success
                                    : DesignTokens.error,
                              ),
                            ),
                            WidgetSpan(
                              child: SizedBox(width: DesignTokens.spacing4),
                            ),
                            TextSpan(text: trend!),
                          ],
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        softWrap: false,
                      ),
                    );

              return Wrap(
                spacing: DesignTokens.spacing12,
                runSpacing: DesignTokens.spacing8,
                alignment: WrapAlignment.start,
                runAlignment: WrapAlignment.start,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  iconBadge,
                  if (trendBadge != null) trendBadge,
                ],
              );
            },
          ),
          SizedBox(height: DesignTokens.spacing16),
          Text(
            value,
            style: DesignTokens.displayMedium.copyWith(
              color: DesignTokens.textHigh,
            ),
          ),
          SizedBox(height: DesignTokens.spacing4),
          Text(
            label,
            style: DesignTokens.bodyMedium.copyWith(
              color: DesignTokens.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}
