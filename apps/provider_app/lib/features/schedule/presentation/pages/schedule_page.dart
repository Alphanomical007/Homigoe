import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../shared/theme/app_text_styles.dart';

class SchedulePage extends StatelessWidget {
  static const routeName = '/schedule';
  const SchedulePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.textPrimary,
        title: Text('Schedule', style: AppTextStyles.h6.copyWith(fontWeight: FontWeight.w600)),
        elevation: 0,
      ),
      body: SafeArea(
        child: Center(
          child: Text('Manage your availability (coming soon)', style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary)),
        ),
      ),
    );
  }
}
