# Homigo Design System

This document describes the comprehensive design system implemented for the Homigo Flutter applications.

## Overview

The Homigo design system provides a modern, professional, and consistent visual identity across both customer and provider applications. It emphasizes trust, reliability, and warmth - perfect for a service platform.

## Brand Colors

### Primary Color - Teal (#008080)
- **Meaning**: Trust, professionalism, and reliability
- **Usage**: Primary buttons, app bars, focus states, and key interactive elements
- **Variants**: 
  - Light Teal (#4DB6AC) for containers and light backgrounds
  - Dark Teal (#00695C) for hover states and emphasis

### Accent Color - Amber (#FFBF00)
- **Meaning**: Warmth, energy, and approachability
- **Usage**: Floating action buttons, highlights, and call-to-action elements
- **Variants**:
  - Light Amber (#FFD54F) for subtle highlights
  - Dark Amber (#FF8F00) for active states

### Neutral Colors
- **Background**: Light Grey (#F5F5F5) - Clean, modern backdrop
- **Surface**: White (#FFFFFF) - Clean content areas
- **Text Primary**: Dark Graphite (#2C2C2C) - Excellent readability
- **Text Secondary**: Medium Grey (#6C6C6C) - Supporting text
- **Borders**: Light Grey (#E0E0E0) - Subtle divisions

## Typography

### Font Family: Poppins
Poppins is a modern, geometric sans-serif font that provides:
- Excellent readability across all sizes
- Professional yet friendly appearance
- Great multilingual support
- Optimized for mobile interfaces

### Text Styles

#### Headlines
- **H1**: 32px, Bold (700) - Main page titles
- **H2**: 28px, Bold (700) - Section headers
- **H3**: 24px, SemiBold (600) - Subsection headers
- **H4**: 20px, SemiBold (600) - Card titles
- **H5**: 18px, Medium (500) - App bar titles
- **H6**: 16px, Medium (500) - Small headers

#### Body Text
- **Body Large**: 16px, Regular (400) - Main content
- **Body Medium**: 14px, Regular (400) - Secondary content
- **Body Small**: 12px, Regular (400) - Captions and small text

#### Interactive Elements
- **Button Large**: 16px, SemiBold (600) - Primary buttons
- **Button Medium**: 14px, Medium (500) - Secondary buttons
- **Labels**: 14px, Medium (500) - Form labels and tags
- **Links**: 14px, Medium (500) - Underlined links

## Component Styling

### Buttons

#### Elevated Buttons
- **Background**: Primary Teal (#008080)
- **Text**: White
- **Border Radius**: 12px
- **Padding**: 24px horizontal, 16px vertical
- **Elevation**: 2px
- **Minimum Size**: 120x48px

#### Outlined Buttons
- **Border**: 1.5px Primary Teal
- **Text**: Primary Teal
- **Background**: Transparent
- **Border Radius**: 12px
- **Same padding as elevated buttons**

#### Text Buttons
- **Text**: Primary Teal
- **Background**: Transparent
- **Border Radius**: 8px
- **Padding**: 16px horizontal, 12px vertical

### Form Fields

#### Text Input Fields
- **Background**: White with light grey fill
- **Border**: 1px light grey (#E0E0E0)
- **Focused Border**: 2px Primary Teal (#008080)
- **Border Radius**: 12px
- **Padding**: 16px all around
- **Label Style**: Medium grey, 14px
- **Error Border**: Red (#F44336)

### Cards
- **Background**: White
- **Border Radius**: 16px
- **Elevation**: 2px with subtle shadow
- **Margin**: 8px all around
- **Surface Tint**: Transparent (flat design)

### App Bar
- **Background**: White
- **Elevation**: 0 (flat design)
- **Title**: Poppins Medium 18px, centered
- **Icons**: Dark graphite (#2C2C2C), 24px

### Navigation
- **Bottom Navigation Background**: White
- **Selected Item**: Primary Teal
- **Unselected Item**: Medium Grey
- **Labels**: 12px Poppins Medium/Regular

## Material Design 3 Integration

The theme is fully compatible with Material Design 3, including:
- **Color Scheme**: Properly mapped to Material 3 color roles
- **Typography**: Uses Material 3 text theme structure
- **Component Theming**: All major Material components are styled
- **State Handling**: Proper hover, focus, and pressed states
- **Accessibility**: High contrast ratios and proper touch targets

## File Structure

```
lib/
  shared/
    theme/
      app_colors.dart      # Color definitions
      app_text_styles.dart # Typography styles
      app_dimensions.dart  # Spacing and sizing
      theme.dart          # Main theme configuration
```

## Usage

### In main.dart
```dart
import 'shared/theme/theme.dart';

MaterialApp(
  title: 'Homigo App',
  theme: HomigoTheme.lightTheme,
  // ... rest of app configuration
)
```

### Accessing Colors
```dart
import 'shared/theme/app_colors.dart';

Container(
  color: AppColors.primary,
  child: Text(
    'Hello',
    style: TextStyle(color: AppColors.textOnPrimary),
  ),
)
```

### Accessing Text Styles
```dart
import 'shared/theme/app_text_styles.dart';

Text(
  'Welcome to Homigo',
  style: AppTextStyles.h1,
)
```

### Using Theme Context
```dart
Text(
  'Themed text',
  style: Theme.of(context).textTheme.headlineMedium,
)

ElevatedButton(
  // Automatically uses theme styling
  onPressed: () {},
  child: Text('Themed Button'),
)
```

## Dependencies

Add these to your `pubspec.yaml`:

```yaml
dependencies:
  google_fonts: ^6.2.1  # For Poppins font family
```

## Best Practices

1. **Consistency**: Always use theme colors and text styles instead of hardcoded values
2. **Accessibility**: Ensure sufficient color contrast (4.5:1 for normal text, 3:1 for large text)
3. **Touch Targets**: Maintain minimum 48px touch targets for interactive elements
4. **Typography Hierarchy**: Use appropriate text styles to create clear information hierarchy
5. **Color Usage**: Use primary color sparingly for maximum impact
6. **Component Theming**: Leverage Material 3 component theming for consistency

## Future Considerations

- **Dark Mode**: The theme structure supports adding a dark theme variant
- **Accessibility**: Can be extended with high contrast color variants
- **Branding**: Colors can be easily adjusted for different brand requirements
- **Platform Adaptation**: Theme can be adapted for web and desktop platforms

This design system ensures a professional, trustworthy, and user-friendly experience across all Homigo applications while maintaining consistency and scalability.