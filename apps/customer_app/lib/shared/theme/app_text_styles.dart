import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_colors.dart';

/// Text styles for consistent typography throughout the app using Poppins font
class AppTextStyles {
  // Poppins font family base style
  static TextStyle get _poppinsBase => GoogleFonts.poppins();

  // Headlines with Poppins
  static TextStyle get h1 => _poppinsBase.copyWith(
    fontSize: 32,
    fontWeight: FontWeight.w700, // Bold
    color: AppColors.textPrimary,
    height: 1.2,
    letterSpacing: -0.5,
  );
  
  static TextStyle get h2 => _poppinsBase.copyWith(
    fontSize: 28,
    fontWeight: FontWeight.w700, // Bold
    color: AppColors.textPrimary,
    height: 1.2,
    letterSpacing: -0.25,
  );
  
  static TextStyle get h3 => _poppinsBase.copyWith(
    fontSize: 24,
    fontWeight: FontWeight.w600, // SemiBold
    color: AppColors.textPrimary,
    height: 1.3,
  );
  
  static TextStyle get h4 => _poppinsBase.copyWith(
    fontSize: 20,
    fontWeight: FontWeight.w600, // SemiBold
    color: AppColors.textPrimary,
    height: 1.3,
  );
  
  static TextStyle get h5 => _poppinsBase.copyWith(
    fontSize: 18,
    fontWeight: FontWeight.w500, // Medium
    color: AppColors.textPrimary,
    height: 1.4,
  );
  
  static TextStyle get h6 => _poppinsBase.copyWith(
    fontSize: 16,
    fontWeight: FontWeight.w500, // Medium
    color: AppColors.textPrimary,
    height: 1.4,
  );
  
  // Body Text with Poppins
  static TextStyle get bodyLarge => _poppinsBase.copyWith(
    fontSize: 16,
    fontWeight: FontWeight.w400, // Regular
    color: AppColors.textPrimary,
    height: 1.5,
  );
  
  static TextStyle get bodyMedium => _poppinsBase.copyWith(
    fontSize: 14,
    fontWeight: FontWeight.w400, // Regular
    color: AppColors.textPrimary,
    height: 1.5,
  );
  
  static TextStyle get bodySmall => _poppinsBase.copyWith(
    fontSize: 12,
    fontWeight: FontWeight.w400, // Regular
    color: AppColors.textSecondary,
    height: 1.4,
  );
  
  // Button Text with Poppins
  static TextStyle get buttonLarge => _poppinsBase.copyWith(
    fontSize: 16,
    fontWeight: FontWeight.w600, // SemiBold
    color: AppColors.textOnPrimary,
    letterSpacing: 0.5,
  );
  
  static TextStyle get buttonMedium => _poppinsBase.copyWith(
    fontSize: 14,
    fontWeight: FontWeight.w500, // Medium
    color: AppColors.textOnPrimary,
    letterSpacing: 0.25,
  );
  
  static TextStyle get buttonSmall => _poppinsBase.copyWith(
    fontSize: 12,
    fontWeight: FontWeight.w500, // Medium
    color: AppColors.textOnPrimary,
    letterSpacing: 0.25,
  );
  
  // Caption and Labels with Poppins
  static TextStyle get caption => _poppinsBase.copyWith(
    fontSize: 12,
    fontWeight: FontWeight.w400, // Regular
    color: AppColors.textSecondary,
    height: 1.3,
  );
  
  static TextStyle get label => _poppinsBase.copyWith(
    fontSize: 14,
    fontWeight: FontWeight.w500, // Medium
    color: AppColors.textPrimary,
    height: 1.3,
  );
  
  // Link Text with Poppins
  static TextStyle get link => _poppinsBase.copyWith(
    fontSize: 14,
    fontWeight: FontWeight.w500, // Medium
    color: AppColors.primary,
    decoration: TextDecoration.underline,
  );
  
  // Error Text with Poppins
  static TextStyle get error => _poppinsBase.copyWith(
    fontSize: 12,
    fontWeight: FontWeight.w400, // Regular
    color: AppColors.error,
  );

  // Additional Material Design 3 compatible styles
  static TextStyle get labelLarge => _poppinsBase.copyWith(
    fontSize: 14,
    fontWeight: FontWeight.w500, // Medium
    color: AppColors.textPrimary,
  );

  static TextStyle get labelMedium => _poppinsBase.copyWith(
    fontSize: 12,
    fontWeight: FontWeight.w500, // Medium
    color: AppColors.textPrimary,
  );

  static TextStyle get labelSmall => _poppinsBase.copyWith(
    fontSize: 11,
    fontWeight: FontWeight.w500, // Medium
    color: AppColors.textSecondary,
  );

  // --- NEW: Blinkit-Style Header Styles ---

  // The Big "8 minutes" text
  static TextStyle get heroDeliveryTime => _poppinsBase.copyWith(
    fontSize: 34,
    fontWeight: FontWeight.w800, // ExtraBold
    color: Colors.white,
    height: 1.1,
    letterSpacing: -0.5,
  );

  // "Services in" label above time
  static TextStyle get heroLabel => _poppinsBase.copyWith(
    fontSize: 13,
    fontWeight: FontWeight.w600, // SemiBold
    color: Colors.white.withValues(alpha: 0.9),
    letterSpacing: 0.5,
    height: 1.2,
  );

  // Location Row Text
  static TextStyle get headerLocation => _poppinsBase.copyWith(
    fontSize: 13,
    fontWeight: FontWeight.w600,
    color: Colors.white,
    height: 1.2,
  );
}
