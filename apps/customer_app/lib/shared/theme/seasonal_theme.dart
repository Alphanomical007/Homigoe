import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/material.dart';
// import '../services/remote_config_service.dart'; // Unused

enum SeasonalTheme {
  standard,
  christmas,
}

class SeasonalThemeConfig {
  final SeasonalTheme theme;
  final bool enableSnow;
  final bool showGarland;
  final Color? primaryGradientStart;
  final Color? primaryGradientEnd;

  const SeasonalThemeConfig({
    required this.theme,
    this.enableSnow = false,
    this.showGarland = false,
    this.primaryGradientStart,
    this.primaryGradientEnd,
  });

  factory SeasonalThemeConfig.standard() {
    return const SeasonalThemeConfig(theme: SeasonalTheme.standard);
  }

  factory SeasonalThemeConfig.christmas() {
    return const SeasonalThemeConfig(
      theme: SeasonalTheme.christmas,
      enableSnow: true,
      showGarland: true,
      // Blinkit-style festive red gradient
      primaryGradientStart: Color(0xFFD32F2F), // Red 700
      primaryGradientEnd: Color(0xFFB71C1C),   // Red 900
    );
  }
}





// ... (keep class definitions)

final seasonalThemeProvider = StreamProvider<SeasonalThemeConfig>((ref) {
  // Always fallback to standard to disable Christmas theme for now
  return Stream.value(SeasonalThemeConfig.standard());
});

// Deprecated: synchronous access via Remote Config (legacy)
// We keep this for now if needed, but the UI should assume AsyncValue handling
// or we can make a computed provider that gives a default if loading.
final seasonalConfigProvider = Provider<SeasonalThemeConfig>((ref) {
  final asyncConfig = ref.watch(seasonalThemeProvider);
  return asyncConfig.when(
    data: (config) => config,
    loading: () => SeasonalThemeConfig.standard(),
    error: (_, __) => SeasonalThemeConfig.standard(),
  );
});
