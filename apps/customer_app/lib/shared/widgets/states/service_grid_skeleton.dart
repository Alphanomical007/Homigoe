import 'package:flutter/material.dart';
import '../../../../core/constants/app_spacing.dart';
import 'skeleton.dart';

class ServiceGridSkeleton extends StatelessWidget {
  const ServiceGridSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      itemCount: 4,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 16,
        crossAxisSpacing: 16,
        childAspectRatio: 0.85,
      ),
      itemBuilder: (context, index) {
        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.grey.shade200),
          ),
          padding: EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Skeleton(width: 60, height: 60, borderRadius: 12),
              SizedBox(height: AppSpacing.md),
              const Skeleton(width: double.infinity, height: 16),
              SizedBox(height: AppSpacing.xs),
              const Skeleton(width: 80, height: 14),
              const Spacer(),
              const Skeleton(width: 40, height: 20),
            ],
          ),
        );
      },
    );
  }
}
