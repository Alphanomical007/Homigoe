# Visual Subcategory Experience - Migration Checklist

Use this checklist to ensure a smooth migration from the old grid-based subcategory view to the new visual experience.

## 📋 Pre-Migration Checklist

### 1. Environment Setup
- [ ] Flutter SDK ≥ 3.0.0 installed
- [ ] Firebase project configured
- [ ] Firebase Storage enabled
- [ ] Firestore database set up
- [ ] Git branch created for this feature (e.g., `feature/visual-subcategory`)

### 2. Data Model Review
- [ ] Reviewed `SubCategory` model - confirms `imageUrl` field exists
- [ ] Reviewed `Service` model - confirms required fields exist
- [ ] Reviewed `MainCategory` model - confirms `subCategories` field exists
- [ ] Verified Firestore structure matches data models

### 3. Dependencies Check
- [ ] No new dependencies required (pure Flutter implementation) ✅
- [ ] Verified `flutter_riverpod` is available (for cart integration)
- [ ] Verified `AppSpacing` constants are defined
- [ ] Verified `HomigoHaptics` is available

## 🎨 Image Generation Phase

### 4. AI Image Generation
- [ ] Listed all subcategories that need images
- [ ] Selected AI tool (Midjourney / DALL-E / Stable Diffusion / Firefly)
- [ ] Generated images using prompts from `AI_IMAGE_GENERATION_GUIDE.md`
- [ ] Verified all images are 512x512px or 1024x1024px (square aspect ratio)
- [ ] Saved images in organized folder structure

**Subcategories to Generate** (example list - customize for your app):
- [ ] Plumbing
- [ ] Electrical
- [ ] Carpentry
- [ ] Painting
- [ ] AC Repair
- [ ] Haircuts
- [ ] Hair Coloring
- [ ] Facial Treatments
- [ ] Makeup Services
- [ ] Manicure & Pedicure
- [ ] Deep Cleaning
- [ ] Kitchen Cleaning
- [ ] Bathroom Cleaning
- [ ] (Add all your subcategories...)

### 5. Image Optimization
- [ ] Optimized all images to < 200KB using TinyPNG or ImageMagick
- [ ] Converted PNGs to JPG or WebP format
- [ ] Verified images have good gradient backgrounds (text overlay will be readable)
- [ ] Renamed images to match subcategory IDs (e.g., `plumbing.jpg`)

### 6. Firebase Storage Upload
**Choose one method:**

- [ ] **Option A**: Manual upload via Firebase Console
  - [ ] Created `subcategories/` folder in Storage
  - [ ] Uploaded all images with correct naming
  - [ ] Set public read permissions or appropriate security rules
  - [ ] Copied download URLs for each image

- [ ] **Option B**: Firebase CLI upload
  ```bash
  firebase storage:upload subcategories/*.jpg gs://your-bucket/subcategories/
  ```
  - [ ] Installed Firebase CLI (`npm install -g firebase-tools`)
  - [ ] Logged in (`firebase login`)
  - [ ] Uploaded all images
  - [ ] Verified upload success

- [ ] **Option C**: Automated script upload
  - [ ] Created upload script from `AI_IMAGE_GENERATION_GUIDE.md`
  - [ ] Ran script and verified all images uploaded
  - [ ] Checked Firebase Console to confirm

### 7. Firestore Data Update
**Choose one method:**

- [ ] **Option A**: Manual update via Firebase Console
  - [ ] Opened Firestore Console
  - [ ] For each subcategory document, added `imageUrl` field
  - [ ] Pasted correct Firebase Storage URLs
  - [ ] Verified all URLs work (open in browser)

- [ ] **Option B**: Automated update script
  - [ ] Created update script from `AI_IMAGE_GENERATION_GUIDE.md`
  - [ ] Updated `imageMapping` object with all subcategories
  - [ ] Ran script
  - [ ] Verified Firestore documents updated

- [ ] Double-checked: All subcategories now have valid `imageUrl` fields

## 💻 Code Integration Phase

### 8. File Integration
- [ ] Copied `visual_subcategory_page.dart` to correct location:
      `apps/customer_app/lib/features/categories/presentation/pages/`
- [ ] Verified file has no compilation errors (run `flutter analyze`)
- [ ] Imported necessary models and widgets
- [ ] Verified all imports resolve correctly

### 9. Navigation Update
**Choose your integration approach:**

- [ ] **Option A**: Direct replacement (recommended)
  - [ ] Found all `Navigator.push(SubCategoriesPage(...))` calls
  - [ ] Replaced with `Navigator.push(VisualSubcategoryPage(...))`
  - [ ] Updated imports
  - [ ] Tested navigation flow

- [ ] **Option B**: Feature flag
  - [ ] Created feature flag constant or remote config value
  - [ ] Wrapped navigation in conditional:
        ```dart
        if (useVisualExperience) {
          VisualSubcategoryPage(...)
        } else {
          SubCategoriesPage(...)
        }
        ```
  - [ ] Set flag to `false` initially for safe rollout

- [ ] **Option C**: A/B testing
  - [ ] Integrated Firebase Remote Config
  - [ ] Created experiment in Firebase Console
  - [ ] Added variant logic to navigation
  - [ ] Set up analytics tracking

### 10. Testing Setup
- [ ] Created test navigation path to reach Visual Subcategory Page
- [ ] Identified main category to use for testing
- [ ] Ensured test category has at least 3 subcategories with 2+ services each

## 🧪 Testing Phase

### 11. Visual Testing
- [ ] App builds successfully (`flutter build apk --debug`)
- [ ] Page loads without errors
- [ ] Hero image displays correctly
- [ ] Subcategory navigator appears (sticky header)
- [ ] All subcategory cards show images
- [ ] Text overlay on cards is readable
- [ ] Service cards render with correct layout
- [ ] ADD buttons are visible and styled correctly
- [ ] Breadcrumb navigation displays

### 12. Image Loading Testing
- [ ] Tested with fast WiFi - images load immediately
- [ ] Tested with slow 3G - shimmer placeholders appear
- [ ] Tested with airplane mode - error state shows gracefully
- [ ] Tested with broken image URL - fallback gradient appears
- [ ] Verified images are cached (second load is instant)

### 13. Scroll Synchronization Testing
**Critical testing area:**

- [ ] **Tap → Scroll**: Tap first subcategory card
  - [ ] Services section scrolls into view smoothly
  - [ ] Animation duration is ~300ms
  - [ ] Navigator card stays highlighted during scroll

- [ ] **Tap → Scroll**: Tap last subcategory card
  - [ ] Services section scrolls into view
  - [ ] No jank or stuttering
  - [ ] Navigator scrolls to center the selected card

- [ ] **Scroll → Update**: Manually scroll down through services
  - [ ] Navigator selection updates as sections come into view
  - [ ] Update happens smoothly (debounced, not jittery)
  - [ ] Navigator auto-scrolls to keep selected card visible

- [ ] **Edge case**: Rapid tapping of different subcategories
  - [ ] Doesn't cause infinite scroll loops
  - [ ] Settles on correct section
  - [ ] No crashes or errors

- [ ] **Edge case**: Subcategory with no services
  - [ ] Shows "Services coming soon" message
  - [ ] No scroll errors
  - [ ] Can still tap other subcategories

### 14. Animation Testing
- [ ] Subcategory card selection animation is smooth (200ms)
- [ ] Border appears on selected card
- [ ] Check icon overlay shows on selected card
- [ ] Scale animation feels natural (not jarring)
- [ ] Service cards fade in smoothly (400ms)
- [ ] Service cards slide up slightly on appear
- [ ] No animation stuttering or dropped frames

### 15. Interaction Testing
- [ ] Tap ADD button on service card
  - [ ] Haptic feedback triggers
  - [ ] Item added to cart
  - [ ] Snackbar appears with "View Cart" action
  - [ ] Tapping "View Cart" opens cart bottom sheet

- [ ] Tap service card (not ADD button)
  - [ ] Navigates to Service Overview Page
  - [ ] Can navigate back successfully

- [ ] Tap breadcrumb "Home"
  - [ ] Navigates back to home screen

- [ ] Pull-to-refresh (if implemented)
  - [ ] Data refreshes
  - [ ] Scroll position maintained

### 16. Performance Testing
- [ ] Scrolling is 60fps (use Performance Overlay)
- [ ] No jank during animations
- [ ] Memory usage is reasonable (< 100MB on page)
- [ ] CPU usage is low during idle
- [ ] Battery drain is minimal during use

### 17. Responsive Testing
- [ ] Tested on small phone (5" screen)
- [ ] Tested on large phone (6.5" screen)
- [ ] Tested on tablet (10" screen)
- [ ] Tested on landscape orientation
- [ ] Subcategory cards are readable on all sizes
- [ ] Service cards adapt to screen width
- [ ] No horizontal overflow

### 18. Accessibility Testing
- [ ] Screen reader can read subcategory names
- [ ] Screen reader can read service details
- [ ] Buttons have semantic labels
- [ ] Contrast ratios meet WCAG standards
- [ ] Text is readable at system font scale = 2x

## 📊 Analytics & Monitoring

### 19. Analytics Setup
- [ ] Added `subcategory_selected` event (track tap interactions)
- [ ] Added `subcategory_viewed` event (track scroll views)
- [ ] Added `add_to_cart` event with source = 'visual_subcategory_page'
- [ ] Added `subcategory_image_loaded` event (track load times)
- [ ] Added `subcategory_image_error` event (track failures)

### 20. Error Monitoring
- [ ] Set up error tracking (Firebase Crashlytics / Sentry)
- [ ] Added try-catch blocks around critical code
- [ ] Verified errors are logged with context
- [ ] Set up alerts for high error rates

## 🚀 Pre-Production Checklist

### 21. Code Review
- [ ] Conducted peer code review
- [ ] Addressed all review comments
- [ ] Verified no TODO/FIXME comments remain
- [ ] Ran linter (`flutter analyze`) - no warnings
- [ ] Ran formatter (`flutter format .`)

### 22. Documentation Review
- [ ] Updated README with new page information
- [ ] Added inline code comments where necessary
- [ ] Verified all documentation files are accurate
- [ ] Created internal team guide if needed

### 23. Security Review
- [ ] Firebase Storage rules allow public read for subcategory images
- [ ] No sensitive data exposed in image URLs
- [ ] Verified image URLs use HTTPS
- [ ] Checked for XSS vulnerabilities (none expected with Flutter)

### 24. Rollout Strategy
**Choose your rollout approach:**

- [ ] **Option A**: Immediate full rollout
  - [ ] Merge feature branch to main
  - [ ] Deploy to production
  - [ ] Monitor analytics for issues

- [ ] **Option B**: Gradual rollout (recommended)
  - [ ] Deploy with feature flag = OFF
  - [ ] Enable for 10% of users
  - [ ] Monitor for 24 hours
  - [ ] If stable, increase to 50%
  - [ ] Monitor for 48 hours
  - [ ] If stable, enable for 100%

- [ ] **Option C**: A/B test (for optimization)
  - [ ] Run experiment for 2 weeks
  - [ ] Compare metrics: engagement, conversion, cart adds
  - [ ] Analyze results
  - [ ] Choose winning variant

### 25. Monitoring Post-Launch
- [ ] Set up dashboard to monitor key metrics:
  - [ ] Page view count
  - [ ] Average time on page
  - [ ] Subcategory tap rate
  - [ ] Service add-to-cart rate
  - [ ] Image load failures
  - [ ] Crash rate on page

- [ ] Schedule check-ins:
  - [ ] 1 hour post-launch
  - [ ] 24 hours post-launch
  - [ ] 1 week post-launch

## 🎉 Post-Launch Tasks

### 26. Success Validation
- [ ] Verified image load times < 1 second (90th percentile)
- [ ] Verified scroll synchronization works for 95%+ users
- [ ] No significant increase in crashes
- [ ] No significant increase in ANRs (Application Not Responding)
- [ ] User engagement metrics improved or stable

### 27. Optimization (if needed)
- [ ] If image load times are slow:
  - [ ] Enable Firebase Storage CDN
  - [ ] Further compress images
  - [ ] Consider WebP format

- [ ] If scroll sync is laggy:
  - [ ] Increase debounce time (from 100ms to 150ms)
  - [ ] Profile with Flutter DevTools
  - [ ] Add RepaintBoundary on service cards

- [ ] If animations stutter:
  - [ ] Reduce animation duration
  - [ ] Simplify animation curves
  - [ ] Check for expensive build operations

### 28. Cleanup (Optional)
- [ ] If fully replacing old page:
  - [ ] Remove `SubCategoriesPage` file
  - [ ] Remove unused imports
  - [ ] Update any remaining references

- [ ] If keeping both pages:
  - [ ] Document when to use each
  - [ ] Add feature flag documentation

### 29. Documentation
- [ ] Updated app documentation
- [ ] Created team training materials (if needed)
- [ ] Added to onboarding guide for new developers
- [ ] Archived design decisions and trade-offs

### 30. Celebration 🎊
- [ ] Shared success with team
- [ ] Collected user feedback
- [ ] Identified potential improvements for v2
- [ ] Retrospective meeting to discuss lessons learned

---

## 🆘 Troubleshooting Common Issues

### Issue: Images not loading
**Solutions:**
1. Check Firebase Storage rules allow public read
2. Verify image URLs are correct in Firestore
3. Test image URLs directly in browser
4. Check for network connectivity issues

### Issue: Scroll sync not working
**Solutions:**
1. Verify GlobalKeys are initialized for all subcategories
2. Check that `_isProgrammaticScroll` flag is being set/reset
3. Add debug prints in `_updateSelectedSubcategoryFromScroll()`
4. Verify subcategories have at least one service each

### Issue: Animations choppy
**Solutions:**
1. Run with Performance Overlay enabled (`flutter run --profile`)
2. Check for expensive operations in build methods
3. Add RepaintBoundary widgets
4. Reduce animation complexity

### Issue: Memory leak
**Solutions:**
1. Verify all AnimationControllers are disposed
2. Check ScrollControllers are disposed
3. Cancel timers in dispose()
4. Profile with Flutter DevTools Memory tab

---

## 📞 Support

**Need help?** Check documentation files:
- `VISUAL_SUBCATEGORY_IMPLEMENTATION.md` - Complete implementation guide
- `VISUAL_SUBCATEGORY_ARCHITECTURE.md` - Technical architecture diagrams
- `AI_IMAGE_GENERATION_GUIDE.md` - Image creation and upload guide
- `visual_subcategory_integration_examples.dart` - Code examples

**Still stuck?** Contact:
- Homigo Development Team
- File an issue in repository
- Check internal team Slack channel

---

**Last Updated**: 2025-10-27  
**Checklist Version**: 1.0.0  
**Estimated Time to Complete**: 4-6 hours (including image generation)
