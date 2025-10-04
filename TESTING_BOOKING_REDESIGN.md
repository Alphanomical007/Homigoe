# How to Test the Booking Redesign 🧪

## Quick Start

The booking redesign has been successfully implemented! Here's how to test all the new features.

---

## Prerequisites ✅

- App is running on emulator/device
- Demo mode enabled (should be automatic)
- At least one service category visible on home screen

---

## Test Plan: Complete Booking Flow

### Step 1: Add Items to Cart 🛒

1. **Navigate to Services**:
   - Open the app
   - Tap on any service category card (e.g., "Home Cleaning", "Plumbing")

2. **Add Services**:
   - Scroll through the sub-services list
   - Tap "Add" button on any service
   - **Expected Result**: 
     - ✅ Persistent cart bar animates in from bottom
     - ✅ Shows "1 item" and price
     - ✅ Bar has "View Cart" button

3. **Add More Items**:
   - Tap "Add" on another service
   - **Expected Result**:
     - ✅ Cart bar updates to "2 items"
     - ✅ Total price increases
     - ✅ Animation is smooth

4. **Test Quantity Controls (on service cards)**:
   - Tap "Add" on a service already in cart
   - **Expected Result**:
     - ✅ Button changes to quantity controls (-, count, +)
     - ✅ Quantity increments correctly
   - Tap the "-" button
   - **Expected Result**:
     - ✅ Quantity decrements
     - ✅ At quantity 1, shows delete icon instead of minus
   - Tap delete icon
   - **Expected Result**:
     - ✅ Item removed from cart
     - ✅ Cart bar updates

---

### Step 2: View Cart Modal 📋

1. **Open Cart Sheet**:
   - Tap "View Cart" button on the cart bar
   - **Expected Result**:
     - ✅ Modal bottom sheet slides up (covers 75% of screen)
     - ✅ Drag handle visible at top
     - ✅ "My Cart" header with close button
     - ✅ All cart items listed

2. **Verify Cart Contents**:
   - Check each item shows:
     - ✅ Service name (max 2 lines with ellipsis)
     - ✅ Price × quantity
     - ✅ Quantity controls (-, count, +)
     - ✅ Total price on right
     - ✅ "Remove" button

3. **Test Quantity Controls (in modal)**:
   - Tap "+" to increase quantity
   - **Expected Result**:
     - ✅ Quantity increases
     - ✅ Item total price updates
     - ✅ Grand total updates
   - Tap "-" to decrease
   - **Expected Result**:
     - ✅ Quantity decreases
     - ✅ At quantity 1, shows delete icon
   - Tap "Remove" button
   - **Expected Result**:
     - ✅ Item removed from list
     - ✅ Totals recalculate

4. **Verify Bill Breakdown**:
   - Scroll to bottom of modal
   - Check displays:
     - ✅ Item Total (sum of all items)
     - ✅ GST (18%)
     - ✅ Platform Fee (₹50)
     - ✅ Grand Total (bold, large, primary color)

5. **Test Empty Cart**:
   - Remove all items
   - **Expected Result**:
     - ✅ Empty state shows (cart icon + message)
     - ✅ "Your cart is empty" message
     - ✅ No checkout button visible

6. **Close Modal**:
   - Tap close (X) button
   - **Expected Result**:
     - ✅ Modal dismisses smoothly
   - Or drag down from top
   - **Expected Result**:
     - ✅ Modal dismisses

---

### Step 3: Checkout Flow - Address Selection 📍

1. **Start Checkout**:
   - Add items to cart again
   - Open cart modal
   - Tap "Select Address & Slot" button
   - **Expected Result**:
     - ✅ Navigates to checkout screen
     - ✅ Stepper shows at top (3 steps)
     - ✅ Step 1 (Address) is active

2. **View Addresses** (if you have saved addresses):
   - Check address list displays:
     - ✅ Radio button for selection
     - ✅ Address label (Home/Work/Other)
     - ✅ "Default" badge on default address (star icon)
     - ✅ Full address (line1, line2, city, state, postal code)
     - ✅ Border highlights selected address (primary color)

3. **Select Address**:
   - Tap on an address card
   - **Expected Result**:
     - ✅ Radio button fills
     - ✅ Card border changes to primary color
     - ✅ Selection persists

4. **Empty State** (if no addresses):
   - **Expected Result**:
     - ✅ Location icon displayed
     - ✅ "No saved addresses" message
     - ✅ "Add an address to continue with your booking"
     - ✅ "Add Address" button
   - Tap "Add Address"
   - **Expected Result**:
     - ✅ Navigates to Edit Profile screen

5. **Try to Continue Without Selection**:
   - Don't select any address
   - Tap "Continue" button
   - **Expected Result**:
     - ✅ Snackbar shows: "Please select a delivery address"
     - ✅ Stays on Step 1

6. **Continue to Next Step**:
   - Select an address
   - Tap "Continue"
   - **Expected Result**:
     - ✅ Advances to Step 2 (Schedule)
     - ✅ Stepper shows Step 1 as complete (checkmark)

---

### Step 4: Checkout Flow - Schedule Selection 📅

1. **View Calendar**:
   - Check calendar displays:
     - ✅ Current month and year at top
     - ✅ Today is highlighted (light primary color)
     - ✅ Past dates are greyed out (not selectable)
     - ✅ Next 30 days are selectable
     - ✅ Left/right arrows to change month

2. **Select Date**:
   - Tap on a future date
   - **Expected Result**:
     - ✅ Date highlights (primary color, circle)
     - ✅ Time slots section appears below

3. **View Time Slots**:
   - Check time slots display:
     - ✅ 6 time slots shown as chips
     - ✅ Available slots are selectable
     - ✅ Unavailable slots are greyed out (e.g., "12:00 PM - 2:00 PM")
     - ✅ Format: "8:00 AM - 10:00 AM"

4. **Select Time Slot**:
   - Tap on an available time slot
   - **Expected Result**:
     - ✅ Chip fills with primary color
     - ✅ Checkmark appears
     - ✅ Selection persists

5. **Change Date**:
   - Select a different date
   - **Expected Result**:
     - ✅ Time slot selection clears
     - ✅ Must reselect time slot

6. **Try to Continue Without Date**:
   - Don't select a date
   - Tap "Continue"
   - **Expected Result**:
     - ✅ Snackbar: "Please select a date"

7. **Try to Continue Without Time Slot**:
   - Select date but no time slot
   - Tap "Continue"
   - **Expected Result**:
     - ✅ Snackbar: "Please select a time slot"

8. **Back Button**:
   - Tap "Back" button
   - **Expected Result**:
     - ✅ Returns to Step 1 (Address)
     - ✅ Address selection preserved

9. **Continue to Next Step**:
   - Select both date and time slot
   - Tap "Continue"
   - **Expected Result**:
     - ✅ Advances to Step 3 (Confirm)
     - ✅ Stepper shows Steps 1 & 2 as complete

---

### Step 5: Checkout Flow - Final Confirmation ✔️

1. **Review Services Summary**:
   - Check services card shows:
     - ✅ Icon: cleaning_services
     - ✅ Title: "Services"
     - ✅ Each service: "Name × quantity" = "₹price"
     - ✅ All items from cart listed

2. **Review Address Summary**:
   - Check address card shows:
     - ✅ Icon: location_on
     - ✅ Title: "Delivery Address"
     - ✅ Address label (bold)
     - ✅ Full address details

3. **Review Schedule Summary**:
   - Check schedule card shows:
     - ✅ Icon: calendar_today
     - ✅ Title: "Schedule"
     - ✅ Date: "Monday, January 15, 2024" (formatted nicely)
     - ✅ Time: "8:00 AM - 10:00 AM"

4. **Review Price Breakdown**:
   - Check price card shows:
     - ✅ Icon: receipt_long
     - ✅ Title: "Price Breakdown"
     - ✅ Item Total
     - ✅ GST (18%)
     - ✅ Platform Fee
     - ✅ Grand Total (bold, large, primary)
     - ✅ All amounts match cart

5. **Terms & Conditions**:
   - Check checkbox displays:
     - ✅ Unchecked by default
     - ✅ Text: "I agree to the terms and conditions"
   - Tap checkbox
   - **Expected Result**:
     - ✅ Checkbox fills
     - ✅ Can be toggled

6. **Back Button**:
   - Tap "Back" button
   - **Expected Result**:
     - ✅ Returns to Step 2 (Schedule)
     - ✅ Date and time selections preserved

7. **Proceed to Payment**:
   - Check all details are correct
   - Ensure checkbox is checked
   - Tap "Proceed to Pay" button
   - **Expected Result**:
     - ✅ Snackbar: "Booking confirmed! Proceeding to payment..."
     - ✅ After 2 seconds, navigates back to home
     - ⚠️ (TODO: Navigate to payment screen instead)

---

## Test Cases: Edge Cases & Errors

### Overflow Testing 📱

1. **Small Screen Simulation**:
   - Reduce window size (if testing on desktop)
   - Check all screens:
     - ✅ No pixel overflow errors
     - ✅ Text truncates with ellipsis
     - ✅ Buttons remain accessible

2. **Long Service Names**:
   - Services with long names should:
     - ✅ Truncate to 2 lines max
     - ✅ Show ellipsis (...)
     - ✅ Not cause layout issues

3. **Long Addresses**:
   - Addresses with many lines should:
     - ✅ Truncate appropriately
     - ✅ Not overflow card bounds

### Navigation Testing 🔄

1. **Back Button Behavior**:
   - From each step, tap "Back"
   - **Expected**: Previous step, data preserved

2. **System Back Button** (Android):
   - Tap device/system back button
   - **Expected**: Goes back one screen

3. **Modal Dismissal**:
   - Tap outside modal (on backdrop)
   - **Expected**: Modal closes
   - Drag modal down from top
   - **Expected**: Modal closes

### State Persistence 💾

1. **Step Navigation**:
   - Select address → Continue → Back
   - **Expected**: Address still selected

2. **Data Retention**:
   - Go through all steps
   - Go back to Step 1
   - Go forward again
   - **Expected**: All selections preserved

---

## Known Issues / TODO 📝

### Current Limitations:

1. **Payment Integration**: 
   - "Proceed to Pay" currently just shows message and returns home
   - TODO: Navigate to actual payment screen

2. **Booking Creation**:
   - No Firestore document created yet
   - TODO: Save booking to `/bookings/{bookingId}`

3. **Time Slot API**:
   - Uses mock data (hardcoded 6 time slots)
   - TODO: Fetch from backend based on selected date

4. **Address Management**:
   - "Add New Address" navigates to full Edit Profile screen
   - TODO: Consider inline address form in checkout

5. **Table Calendar Warning**:
   - IDE may show import error until restart
   - Package is installed correctly (v3.1.3)
   - Compiles and runs without issues

---

## Performance Checks ⚡

### Smooth Animations:
- ✅ Cart bar slide in/out (300ms)
- ✅ Modal bottom sheet open/close
- ✅ Stepper transitions
- ✅ Card selection highlights

### No Lag:
- ✅ Quantity controls respond instantly
- ✅ Price updates are immediate
- ✅ No frame drops during scrolling

---

## Success Criteria ✨

All tests pass if:

- [x] Cart bar appears/disappears smoothly
- [x] Modal opens with all items displayed
- [x] Quantity controls work correctly
- [x] Bill breakdown calculates accurately
- [x] All 3 checkout steps navigate properly
- [x] Validations prevent proceeding without selection
- [x] Final summary shows all correct details
- [x] No pixel overflow on any screen
- [x] State persists when navigating back
- [x] Empty states display correctly

---

## Quick Debug Commands

### If Cart Doesn't Appear:
```dart
// Check if cartProvider has items
print('Cart items: ${ref.read(cartProvider).items.length}');
print('Cart total: ${ref.read(cartProvider).total}');
```

### If Modal Doesn't Open:
```dart
// Verify showModalBottomSheet is called
showModalBottomSheet(
  context: context,
  isScrollControlled: true,
  backgroundColor: Colors.transparent,
  builder: (context) => const CartBottomSheet(),
);
```

### If Checkout Crashes:
```dart
// Check address model
print('Has addresses: ${profile?.addresses.length}');
print('Default address: ${profile?.defaultAddress}');
```

---

## Testing Checklist

Copy and mark as you test:

```
Cart System:
- [ ] Cart bar appears when first item added
- [ ] Cart bar shows correct count and total
- [ ] "View Cart" button opens modal
- [ ] Modal shows all cart items
- [ ] Quantity controls work (+, -, delete)
- [ ] Bill breakdown displays correctly
- [ ] Empty cart state shows

Checkout Flow:
- [ ] "Select Address & Slot" navigates to checkout
- [ ] Stepper shows 3 steps
- [ ] Address selection works
- [ ] Default address indicated
- [ ] Validation prevents empty selection
- [ ] Calendar shows next 30 days
- [ ] Time slots display as chips
- [ ] Date + time validation works
- [ ] Final summary shows all details
- [ ] Back button preserves state
- [ ] "Proceed to Pay" completes flow

Polish:
- [ ] No pixel overflow anywhere
- [ ] Animations are smooth
- [ ] Text truncates properly
- [ ] SafeArea handled correctly
- [ ] Works on small screens

Edge Cases:
- [ ] Empty cart handled
- [ ] No addresses handled
- [ ] Long names truncate
- [ ] System back button works
- [ ] Modal dismissal works
```

---

## Need Help?

### Common Issues:

**Q: Cart bar not showing?**
A: Make sure you've added at least one item to cart. Check cart item count > 0.

**Q: "Add Address" button does nothing?**
A: It navigates to Edit Profile screen where you can manage addresses.

**Q: Time slots don't load?**
A: They're using mock data. Select a date first to see them appear.

**Q: Payment screen doesn't show?**
A: Not implemented yet. Currently shows message and returns home.

**Q: IDE shows table_calendar error?**
A: Restart VS Code or run `flutter pub get` again. Package is installed.

---

*Happy Testing! 🎉*

Report any issues or bugs you find during testing.
