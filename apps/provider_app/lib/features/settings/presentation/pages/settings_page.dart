import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../shared/theme/app_text_styles.dart';

class SettingsPage extends StatelessWidget {
  static const routeName = '/settings';
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.textPrimary,
        title: Text('Settings', style: AppTextStyles.h6.copyWith(fontWeight: FontWeight.w600)),
        elevation: 0,
      ),
      body: SafeArea(
        child: Center(
          child: Text('App preferences (coming soon)', style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary)),
        ),
      ),
    );
  }
}
