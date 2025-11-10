import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../shared/theme/app_text_styles.dart';
import '../../../../shared/widgets/states/empty_state_card_v2.dart';

class SettingsPage extends StatelessWidget{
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
      body: const SafeArea(
        child: Padding(
          padding: EdgeInsets.all(16.0),
          child: EmptyStateCardV2(
            icon: Icons.settings_outlined,
            title: 'Settings Coming Soon',
            message: 'App preferences and configuration options will be available here soon. Stay tuned!',
          ),
        ),
      ),
    );
  }
}
