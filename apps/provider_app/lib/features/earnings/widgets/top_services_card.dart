import 'package:flutter/material.dart';
import '../models/earnings_model.dart';
import '../../../shared/theme/design_tokens.dart';

/// Top services card showing service-wise earnings breakdown
class TopServicesCard extends StatelessWidget {
  final EarningsModel earnings;

  const TopServicesCard({
    super.key,
    required this.earnings,
  });

  @override
  Widget build(BuildContext context) {
    final services = earnings.serviceBreakdown.take(5).toList();
    
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: DesignTokens.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: DesignTokens.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Top Performing Services',
            style: DesignTokens.titleLarge.copyWith(
              color: DesignTokens.textHigh,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 16),
          if (services.isEmpty) ...[
            Center(
              child: Text(
                'No services data yet',
                style: DesignTokens.bodyMedium.copyWith(
                  color: DesignTokens.textMedium,
                ),
              ),
            ),
          ] else ...[
            ...services.map((service) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          service.serviceName,
                          style: DesignTokens.bodyMedium.copyWith(
                            color: DesignTokens.textHigh,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        Text(
                          '${service.jobsCompleted} jobs',
                          style: DesignTokens.bodySmall.copyWith(
                            color: DesignTokens.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    service.formattedEarnings,
                    style: DesignTokens.bodyMedium.copyWith(
                      color: DesignTokens.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            )),
          ],
        ],
      ),
    );
  }
}
