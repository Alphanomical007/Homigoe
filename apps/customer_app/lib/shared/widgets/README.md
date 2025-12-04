# Homigoe Shared Widgets

This directory contains the shared UI components used across both customer and provider apps in the Homigoe platform.

## Available Widgets

### 1. PrimaryButton

A custom ElevatedButton that follows the Homigoe design system.

#### Features:
- ✅ Consistent theming with primary colors
- ✅ Loading state with spinner
- ✅ Disabled state handling
- ✅ Customizable dimensions
- ✅ Accessibility support

#### Usage:

```dart
import '../../shared/widgets/widgets.dart';

// Basic usage
PrimaryButton(
  title: 'Sign In',
  onPressed: () {
    // Handle button press
  },
)

// With loading state
PrimaryButton(
  title: 'Please wait...',
  isLoading: true,
  onPressed: () {
    // This will be disabled when loading
  },
)

// Custom dimensions
### 1. PrimaryButton
PrimaryButton(
  title: 'Continue',
  leadingIcon: Icon(Icons.check, size: 18),
  trailingIcon: Icon(Icons.arrow_forward, size: 18),
  isLoading: false,
  onPressed: () {},
)
PrimaryButton(
  title: 'Processing...',
  isLoading: true,
  onPressed: null,
)
PrimaryButton(
  title: 'Pay Now',
  width: 220,
)
PrimaryButton(
  title: 'Book Service',
  height: 56,
)
├── primary_button.dart       # PrimaryButton & SecondaryButton (legacy import path)
- `height` (double?): Custom height (default: 50.0)

### 2. SecondaryButton

An outlined button variant for secondary actions.

#### Usage:

```dart
SecondaryButton(
  title: 'Cancel',
  onPressed: () {
    // Handle secondary action
  },
)
```

### 3. CustomTextField

A styled TextFormField that integrates with the Homigoe theme.

#### Features:
- ✅ Consistent styling with theme colors
- ✅ Focus state indicators
- ✅ Optional leading/trailing icons
- ✅ Password field support
- ✅ Validation support
- ✅ Label and hint text
- ✅ Error state handling
- ✅ Enabled/disabled states
- ✅ Multi-line support

#### Usage:

```dart
// Basic text field
CustomTextField(
  controller: _emailController,
  hintText: 'Enter your email',
  labelText: 'Email Address',
  leadingIcon: Icons.email,
  keyboardType: TextInputType.emailAddress,
)

// Password field
CustomTextField(
  controller: _passwordController,
  hintText: 'Enter password',
  labelText: 'Password',
  leadingIcon: Icons.lock,
  isPassword: true, // Auto-adds visibility toggle
)

// With validation
CustomTextField(
  controller: _emailController,
  hintText: 'Enter email',
  labelText: 'Email',
  validator: (value) {
    if (value?.isEmpty ?? true) {
      return 'Email is required';
    }
    return null;
  },
)

// Multi-line text area
CustomTextField(
  controller: _messageController,
  hintText: 'Type your message...',
  labelText: 'Message',
  maxLines: 4,
  minLines: 3,
)

// Disabled field
CustomTextField(
  controller: _controller,
  hintText: 'Read only',
  enabled: false,
)
```

#### Parameters:
- `controller` (TextEditingController, required): Text controller
- `hintText` (String, required): Placeholder text
- `labelText` (String?): Label above field
- `leadingIcon` (IconData?): Icon at start of field
- `trailingIcon` (IconData?): Icon at end of field
- `onTrailingIconTap` (VoidCallback?): Trailing icon tap handler
- `isPassword` (bool, default: false): Enable password mode
- `enabled` (bool, default: true): Enable/disable field
- `maxLines` (int?, default: 1): Maximum lines
- `minLines` (int?): Minimum lines
- `keyboardType` (TextInputType?): Keyboard type
- `textInputAction` (TextInputAction?): Input action
- `validator` (String? Function(String?)?): Validation function
- `onChanged` (void Function(String)?): Change callback
- `onSubmitted` (void Function(String)?): Submit callback
- `autofocus` (bool, default: false): Auto focus field

### 4. SearchTextField

A pre-configured search field with built-in search styling.

#### Usage:

```dart
SearchTextField(
  controller: _searchController,
  hintText: 'Search services...',
  onChanged: (value) {
    // Handle search input
  },
  onSubmitted: (value) {
    // Handle search submit
  },
)
```

## Importing Widgets

Use the barrel export for easy importing:

```dart
import '../../shared/widgets/widgets.dart';
```

Or import individual widgets:

```dart
import '../../shared/widgets/primary_button.dart';
import '../../shared/widgets/custom_text_field.dart';
```

## Design System Integration

All widgets automatically integrate with:
- **Theme Colors**: Primary teal (#008080) and accent amber (#FFBF00)
- **Typography**: Poppins font family with consistent text styles
- **Material Design 3**: Latest design patterns and accessibility features
- **Focus States**: Visual feedback for keyboard navigation
- **Error Handling**: Consistent error styling across components

## Demo Page

Both apps include a `WidgetShowcasePage` that demonstrates all widget variants and usage patterns. Access it through the demo feature or navigation.

## File Structure

```
shared/widgets/
├── widgets.dart              # Barrel export file
├── primary_button.dart       # PrimaryButton & SecondaryButton
└── custom_text_field.dart    # CustomTextField & SearchTextField
```

## Consistency Guidelines

1. **Always use these widgets** instead of raw Material widgets for consistent styling
2. **Follow the established color palette** - don't override theme colors
3. **Use appropriate text styles** from AppTextStyles
4. **Maintain accessibility** - ensure proper contrast and keyboard navigation
5. **Test all states** - normal, focused, disabled, error, loading

## Future Enhancements

Planned additions:
- CustomCard widget
- LoadingOverlay widget
- BottomSheet components
- Snackbar variants
- Dialog components