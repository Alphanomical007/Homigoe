# UI Component Integration Guide

**Version:** 1.0  
**Last Updated:** November 10, 2025  
**Status:** Ready for Integration

---

## 🎯 Overview

This guide provides step-by-step instructions for integrating the new design system components into existing Homigo screens. Follow the gradual migration strategy to avoid breaking changes.

---

## 📋 Table of Contents

1. [Prerequisites](#prerequisites)
2. [Import Strategy](#import-strategy)
3. [Component Migration Examples](#component-migration-examples)
4. [Screen-by-Screen Integration](#screen-by-screen-integration)
5. [Testing Checklist](#testing-checklist)
6. [Rollback Plan](#rollback-plan)

---

## Prerequisites

### ✅ Before You Start

1. **Verify Component Installation**
   ```bash
   # Check that all components exist
   flutter analyze --no-pub
   # Should show: "No issues found!" for customer_app
   ```

2. **Review Design Tokens**
   - Location: `lib/shared/theme/design_tokens.dart`
   - Contains: Colors, spacing, typography, shadows

3. **Check Component Showcase**
   - Run: `ComponentShowcaseScreen` to see all components
   - Test: Interactive demos of buttons, cards, states

---

## Import Strategy

### Standard Import Pattern

```dart
// Design tokens (use everywhere)
import 'package:customer_app/shared/theme/design_tokens.dart';

// New button components
import 'package:customer_app/shared/widgets/buttons/primary_button_v2.dart';

// State components
import 'package:customer_app/shared/widgets/states/empty_state_card_v2.dart';
import 'package:customer_app/shared/widgets/states/error_card_v2.dart';

// Card components
import 'package:customer_app/shared/widgets/cards/modern_card.dart';
```

### Path Shortcuts (for nested files)

```dart
// From features/home/presentation/pages/home_page.dart
import '../../../../shared/theme/design_tokens.dart';
import '../../../../shared/widgets/buttons/primary_button_v2.dart';
```

---

## Component Migration Examples

### 1. Buttons Migration

#### ❌ Before (Legacy)
```dart
ElevatedButton(
  onPressed: () => handleBooking(),
  style: ElevatedButton.styleFrom(
    backgroundColor: Colors.blue,
    padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
  ),
  child: Text('Book Now'),
)
```

#### ✅ After (New Design System)
```dart
PrimaryButtonV2(
  label: 'Book Now',
  onPressed: () => handleBooking(),
  // Optional: add loading state
  loading: isBooking,
  // Optional: add icon
  icon: Icons.calendar_today,
)
```

#### Benefits:
- ✅ Consistent styling via DesignTokens
- ✅ Built-in loading state
- ✅ Automatic accessibility
- ✅ Haptic feedback ready

---

### 2. Empty States Migration

#### ❌ Before (Legacy)
```dart
Center(
  child: Column(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      Icon(Icons.inbox, size: 64, color: Colors.grey),
      SizedBox(height: 16),
      Text('No bookings found'),
      SizedBox(height: 8),
      ElevatedButton(
        onPressed: () => navigateToServices(),
        child: Text('Browse Services'),
      ),
    ],
  ),
)
```

#### ✅ After (New Design System)
```dart
EmptyStateCardV2(
  icon: Icons.inbox,
  title: 'No Bookings Yet',
  message: 'Start by browsing our services',
  actionLabel: 'Browse Services',
  onAction: () => navigateToServices(),
)
```

#### Benefits:
- ✅ Consistent layout and spacing
- ✅ Professional design
- ✅ Less code (60% reduction)
- ✅ Built-in responsive design

---

### 3. Error Handling Migration

#### ❌ Before (Legacy)
```dart
if (state.hasError) {
  return Container(
    padding: EdgeInsets.all(16),
    color: Colors.red.shade50,
    child: Column(
      children: [
        Icon(Icons.error, color: Colors.red),
        Text('Error loading data'),
        TextButton(
          onPressed: () => retry(),
          child: Text('Retry'),
        ),
      ],
    ),
  );
}
```

#### ✅ After (New Design System)
```dart
if (state.hasError) {
  return ErrorCardV2(
    title: 'Unable to Load Data',
    description: state.error?.message ?? 'Something went wrong',
    onRetry: () => retry(),
  );
}
```

#### Benefits:
- ✅ Semantic error colors
- ✅ Better UX with clear messaging
- ✅ Consistent error handling
- ✅ Built-in retry pattern

---

### 4. Success Messages Migration

#### ❌ Before (Legacy)
```dart
ScaffoldMessenger.of(context).showSnackBar(
  SnackBar(
    content: Text('Booking confirmed!'),
    backgroundColor: Colors.green,
  ),
);
```

#### ✅ After (New Design System)
```dart
// Option 1: Use SuccessCard for in-screen display
SuccessCard(
  title: 'Booking Confirmed!',
  description: 'You will receive a confirmation shortly',
)

// Option 2: Still use SnackBar but with design tokens
ScaffoldMessenger.of(context).showSnackBar(
  SnackBar(
    content: Text('Booking confirmed!'),
    backgroundColor: DesignTokens.success,
    behavior: SnackBarBehavior.floating,
  ),
);
```

---

### 5. Card Layout Migration

#### ❌ Before (Legacy)
```dart
Container(
  padding: EdgeInsets.all(16),
  decoration: BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(12),
    boxShadow: [
      BoxShadow(
        color: Colors.black.withOpacity(0.1),
        blurRadius: 8,
      ),
    ],
  ),
  child: Row(
    children: [
      Icon(Icons.info),
      SizedBox(width: 12),
      Text('Important information'),
    ],
  ),
)
```

#### ✅ After (New Design System)
```dart
InfoCard(
  icon: Icons.info,
  title: 'Important Information',
  subtitle: 'Please read carefully',
  onTap: () => showDetails(),
)
```

---

### 6. Stat Cards Migration

#### ❌ Before (Legacy)
```dart
Card(
  child: Padding(
    padding: EdgeInsets.all(16),
    child: Column(
      children: [
        Text('Total Revenue', style: TextStyle(fontSize: 12)),
        Text('\$12,450', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
        Text('+12%', style: TextStyle(color: Colors.green)),
      ],
    ),
  ),
)
```

#### ✅ After (New Design System)
```dart
StatCard(
  label: 'Total Revenue',
  value: '\$12,450',
  icon: Icons.attach_money,
  trend: '+12%',
  isPositiveTrend: true,
)
```

---

## Screen-by-Screen Integration

### Priority 1: High-Traffic Screens

#### 1. Home Page (`home_page.dart`)

**Components to Integrate:**
- [ ] Replace promotional banner with `ModernCard`
- [ ] Use `InfoCard` for service categories
- [ ] Add `EmptyStateCardV2` for no services
- [ ] Replace search button with `SecondaryButton`

**Estimated Time:** 2-3 hours  
**Risk Level:** Medium (high visibility)

**Integration Steps:**
```dart
// Step 1: Import new components
import '../../../../shared/theme/design_tokens.dart';
import '../../../../shared/widgets/cards/modern_card.dart';

// Step 2: Replace category cards gradually
// Old: MainCategoryCard
// New: ModernCard with InfoCard inside

ModernCard(
  child: InfoCard(
    icon: category.icon,
    title: category.name,
    subtitle: '${category.serviceCount} services',
    onTap: () => navigateToCategory(category),
  ),
)
```

---

#### 2. Booking Screen (`booking_details_page.dart`)

**Components to Integrate:**
- [ ] Replace "Book Now" button with `PrimaryButtonV2`
- [ ] Add loading state during booking
- [ ] Use `ErrorCardV2` for booking errors
- [ ] Use `SuccessCard` for confirmation

**Estimated Time:** 1-2 hours  
**Risk Level:** Low

**Integration Steps:**
```dart
// Replace booking button
PrimaryButtonV2(
  label: 'Confirm Booking',
  icon: Icons.check_circle,
  loading: bookingState.isLoading,
  onPressed: bookingState.canBook ? () => confirmBooking() : null,
)

// Add error handling
if (bookingState.hasError) {
  ErrorCardV2(
    title: 'Booking Failed',
    description: bookingState.errorMessage,
    onRetry: () => retryBooking(),
  )
}
```

---

#### 3. Profile Page (`profile_page.dart`)

**Components to Integrate:**
- [ ] Use `StatCard` for user statistics
- [ ] Replace edit buttons with `SecondaryButton`
- [ ] Use `InfoCard` for profile sections
- [ ] Add `EmptyStateCardV2` for no bookings

**Estimated Time:** 2 hours  
**Risk Level:** Low

---

#### 4. Service Listing (`services_listing_page.dart`)

**Components to Integrate:**
- [ ] Use `EmptyStateCardV2` when no services
- [ ] Use `ErrorCardV2` for load errors
- [ ] Replace filter buttons with `SecondaryButton`
- [ ] Use `ModernCard` for service cards

**Estimated Time:** 2-3 hours  
**Risk Level:** Medium

---

### Priority 2: Medium-Traffic Screens

#### 5. Search Screen (`search_screen.dart`)
**Time:** 1-2 hours | **Risk:** Low

#### 6. Booking History (`booking_history_page.dart`)
**Time:** 1-2 hours | **Risk:** Low

#### 7. Settings Screen (`settings_page.dart`)
**Time:** 1 hour | **Risk:** Low

---

### Priority 3: Low-Traffic Screens

#### 8. About Page
**Time:** 30 min | **Risk:** Very Low

#### 9. Help/Support
**Time:** 30 min | **Risk:** Very Low

---

## Testing Checklist

### Per-Screen Testing

After integrating components in each screen, verify:

- [ ] **Visual Consistency**
  - Colors match DesignTokens
  - Spacing is consistent
  - Typography follows design system
  
- [ ] **Functionality**
  - All buttons work correctly
  - Loading states display properly
  - Error handling works as expected
  
- [ ] **Accessibility**
  - Tap targets are adequate (44x44 minimum)
  - Text contrast meets WCAG standards
  - Screen reader friendly
  
- [ ] **Performance**
  - No frame drops
  - Smooth animations
  - Fast load times
  
- [ ] **Responsive Design**
  - Works on small screens (320px)
  - Works on large screens (tablets)
  - Landscape mode supported

---

## Integration Examples by File

### Example 1: Update Home Page Banner

**File:** `apps/customer_app/lib/features/home/presentation/widgets/promotional_banner_card.dart`

```dart
// Add import at top
import '../../../shared/theme/design_tokens.dart';
import '../../../shared/widgets/cards/modern_card.dart';

// Wrap existing banner in ModernCard
@override
Widget build(BuildContext context) {
  return ModernCard(
    onTap: () => _handleBannerTap(banner),
    child: Container(
      height: 160,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            DesignTokens.primary,
            DesignTokens.primary.withValues(alpha: 0.7),
          ],
        ),
        borderRadius: BorderRadius.circular(DesignTokens.radiusLg),
      ),
      // ... existing banner content
    ),
  );
}
```

---

### Example 2: Update Empty Service List

**File:** `apps/customer_app/lib/features/home/presentation/widgets/service_grid.dart`

```dart
// Add import
import '../../../shared/widgets/states/empty_state_card_v2.dart';

// Replace empty state
if (services.isEmpty) {
  return SliverFillRemaining(
    child: EmptyStateCardV2(
      icon: Icons.search_off,
      title: 'No Services Found',
      message: 'Try adjusting your filters or search terms',
      actionLabel: 'Clear Filters',
      onAction: () => clearFilters(),
    ),
  );
}
```

---

### Example 3: Update Booking Button

**File:** `apps/customer_app/lib/features/booking/presentation/pages/booking_details_page.dart`

```dart
// Add import
import '../../../shared/widgets/buttons/primary_button_v2.dart';

// Replace booking button
PrimaryButtonV2(
  label: 'Confirm Booking - ${formatCurrency(total)}',
  icon: Icons.check_circle_outline,
  loading: ref.watch(bookingStateProvider).isLoading,
  onPressed: canBook ? () => _confirmBooking() : null,
  fullWidth: true,
)
```

---

## Rollback Plan

### If Issues Arise

1. **Component-Level Rollback**
   ```dart
   // Simply revert to old component
   // ElevatedButton instead of PrimaryButtonV2
   ```

2. **File-Level Rollback**
   ```bash
   git checkout origin/ui -- path/to/file.dart
   ```

3. **Full Rollback**
   ```bash
   git revert <commit-hash>
   ```

### Monitoring Points

- Monitor analytics for drop in engagement
- Watch for increased error rates
- Check performance metrics
- Review user feedback

---

## Progressive Enhancement Strategy

### Week 1: Foundation
- ✅ Design tokens available
- ✅ Components created
- ✅ Documentation complete
- ✅ Showcase screen ready

### Week 2: High-Priority Screens
- [ ] Home page integration
- [ ] Booking flow integration
- [ ] Run user acceptance testing

### Week 3: Medium-Priority Screens
- [ ] Profile integration
- [ ] Search integration
- [ ] Service listing integration

### Week 4: Polish & Optimization
- [ ] Fix legacy warnings
- [ ] Performance optimization
- [ ] Final QA review
- [ ] Production deployment

---

## Best Practices

### DO ✅
- Import DesignTokens in every new file
- Use component showcase for reference
- Test on multiple devices
- Add loading states to all async operations
- Use semantic colors (success, error, warning)
- Follow V2 naming convention

### DON'T ❌
- Don't modify DesignTokens without team approval
- Don't create custom colors outside DesignTokens
- Don't skip accessibility testing
- Don't deploy without QA review
- Don't remove V2 suffix from components

---

## Support & Resources

### Documentation
- **Design Tokens:** `lib/shared/theme/design_tokens.dart`
- **Component Showcase:** Run `ComponentShowcaseScreen`
- **QA Checklist:** `qa/UI_MODERNIZATION_CHECKLIST.md`
- **PR Template:** `qa/UI_MODERNIZATION_PR_TEMPLATE.md`

### Code Examples
- See `component_showcase_screen.dart` for working examples
- Check `UI_MODERNIZATION_SUMMARY.md` for usage patterns

### Getting Help
- Review component source code for parameters
- Check inline documentation (doc comments)
- Run `flutter analyze` to catch issues early

---

## Success Metrics

Track these metrics to measure integration success:

1. **Code Quality**
   - Zero analyzer warnings in new code
   - Consistent use of DesignTokens
   - Proper component usage

2. **Performance**
   - No increase in build times
   - Smooth 60fps animations
   - Fast component render times

3. **User Experience**
   - Improved visual consistency
   - Better error handling
   - Clearer user feedback

4. **Developer Experience**
   - Faster feature development
   - Less custom styling code
   - Easier maintenance

---

## Next Steps

1. **Review this guide** with the development team
2. **Start with Priority 1 screens**
3. **Create feature branches** for each screen
4. **Submit PRs** using the provided template
5. **Monitor metrics** after each deployment

---

**Ready to transform Homigo's UI! 🚀**

*For questions or issues, refer to the component source code or create an issue in the repository.*
