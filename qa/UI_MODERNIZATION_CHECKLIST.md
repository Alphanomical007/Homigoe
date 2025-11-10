# UI/UX Modernization QA Checklist

## Design Tokens ✅
- [ ] DesignTokens class created in both apps
- [ ] Colors are consistent across apps
- [ ] Spacing values match design system
- [ ] Border radius values are correct
- [ ] Typography scales are implemented
- [ ] Shadow definitions work as expected

## Universal Components ✅
- [ ] PrimaryButtonV2 renders correctly
- [ ] Loading state works in buttons
- [ ] Button icons display properly
- [ ] SecondaryButton styling is correct
- [ ] TextButtonV2 works as expected
- [ ] EmptyStateCardV2 displays centered
- [ ] Empty state actions work
- [ ] ErrorCardV2 shows error styling
- [ ] Success card displays correctly
- [ ] Modern card components work

## Theme Integration
- [ ] Customer app theme uses DesignTokens
- [ ] Provider app theme uses DesignTokens  
- [ ] Light theme works correctly
- [ ] Dark theme works correctly (if implemented)
- [ ] Color scheme is consistent
- [ ] Typography is readable
- [ ] Button themes are applied
- [ ] Card themes are applied

## Customer App Screens
- [ ] Home page uses new components
- [ ] Profile page is modernized
- [ ] Booking screens use new buttons
- [ ] Checkout flow uses new UI
- [ ] Empty states are user-friendly
- [ ] Error states are informative
- [ ] Success animations work

## Provider App Screens  
- [ ] Dashboard uses new components
- [ ] Job screens are modernized
- [ ] Earnings page uses stat cards
- [ ] Profile page is consistent
- [ ] Schedule UI is clean
- [ ] Empty states are helpful
- [ ] Error handling is graceful

## Accessibility
- [ ] Touch targets are 44x44pt minimum
- [ ] Color contrast meets WCAG AA
- [ ] Semantic labels are present
- [ ] Screen reader support works
- [ ] Focus indicators are visible
- [ ] Text is scalable

## Performance
- [ ] No jank during animations
- [ ] Smooth scrolling
- [ ] Fast button responses
- [ ] No memory leaks
- [ ] Images load efficiently

## Cross-Platform
- [ ] iOS rendering is correct
- [ ] Android rendering is correct
- [ ] Web rendering is correct (if applicable)
- [ ] Safe areas are respected
- [ ] Platform conventions followed

## Testing
- [ ] All unit tests pass
- [ ] Widget tests pass
- [ ] Integration tests pass
- [ ] Manual testing completed
- [ ] No analyzer warnings
- [ ] No linter errors

## Documentation
- [ ] Code is documented
- [ ] README updated
- [ ] Migration guide created
- [ ] Examples provided
- [ ] Changelog updated

## Final Checks
- [ ] No console errors
- [ ] No breaking changes to logic
- [ ] Backwards compatible where needed
- [ ] Performance metrics acceptable
- [ ] Ready for code review
- [ ] Ready for production

---

## Testing Instructions

### Manual Testing Flow

1. **Launch both apps in emulator mode**
   ```bash
   # Customer app
   cd apps/customer_app
   flutter run -t lib/main_emulator.dart
   
   # Provider app  
   cd apps/provider_app
   flutter run -t lib/main_emulator.dart
   ```

2. **Test new components in isolation**
   - Navigate to demo/showcase screens
   - Verify button states (normal, loading, disabled)
   - Check empty states
   - Trigger error states
   - Test success flows

3. **Test real user flows**
   - Customer: Browse → Book → Checkout → Complete
   - Provider: View jobs → Accept → Complete → Earn
   - Test error scenarios
   - Test offline scenarios
   - Test slow network

4. **Accessibility testing**
   - Enable TalkBack/VoiceOver
   - Navigate using keyboard only
   - Test with large text sizes
   - Check color contrast

5. **Performance testing**
   - Profile with DevTools
   - Check build times
   - Monitor memory usage
   - Test on low-end devices

### Automated Testing

```bash
# Run all tests
flutter test

# Run specific test file
flutter test test/widgets/primary_button_v2_test.dart

# Run with coverage
flutter test --coverage

# Analyze code
flutter analyze
```

---

## Issues Template

If you find issues, report using this format:

**Component**: [e.g., PrimaryButtonV2]  
**Severity**: [Critical/High/Medium/Low]  
**Platform**: [iOS/Android/Web]  
**Description**: [What's wrong]  
**Steps to Reproduce**:  
1. Step 1
2. Step 2
3. Step 3

**Expected**: [What should happen]  
**Actual**: [What actually happens]  
**Screenshots**: [Attach if relevant]  
**Logs**: [Paste error logs]

---

## Sign-off

- [ ] QA Lead approval
- [ ] Design approval  
- [ ] Engineering approval
- [ ] Product approval
- [ ] Ready to merge
