# UI Improvements - Implementation Guide

## Quick Integration Examples

### 1. Using EnhancedBookingCard in Your Page

```dart
import 'package:customer_app/shared/widgets/enhanced_booking_card.dart';

// In your ListView or Column
EnhancedBookingCard(
  bookingId: booking.id,
  serviceName: 'AC Repair',
  providerName: 'John Technician',
  status: 'confirmed',
  amount: 599.0,
  scheduledDate: DateTime.now().add(Duration(days: 2)),
  location: '123 Main St, Mumbai',
  onTap: () => Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => BookingDetailsPage(bookingId: booking.id),
    ),
  ),
  onReschedule: () => _showRescheduleDialog(context, booking),
  onCancel: () => _confirmCancelBooking(context, booking),
)
```

### 2. Using EnhancedServiceCard

```dart
import 'package:customer_app/shared/widgets/enhanced_booking_card.dart';

// In a GridView or horizontal ListView
EnhancedServiceCard(
  serviceName: 'Home Cleaning',
  providerName: 'CleanEasy Pro',
  rating: 4.8,
  reviewCount: 342,
  price: 499,
  imageUrl: 'https://example.com/cleaning.jpg',
  isPromoted: true,
  isFavorite: isFavorite,
  onTap: () => _navigateToServiceDetails(service),
  onFavorite: () => _toggleFavorite(service),
)
```

### 3. Using EnhancedPromotionalBanner

```dart
import 'package:customer_app/shared/widgets/enhanced_ui_components.dart';

// In home page or scrollable list
EnhancedPromotionalBanner(
  title: 'Summer Special Offer',
  subtitle: 'Get 30% off on all cleaning services',
  imageUrl: 'https://example.com/promo.jpg',
  primaryColor: Color(0xFF6200EA),
  secondaryColor: Color(0xFF03DAC6),
  onTap: () => _navigateToPromotion(),
  actionButton: SizedBox(
    height: 36,
    child: ElevatedButton(
      onPressed: () => _applyPromo(),
      child: Text('Use Coupon'),
    ),
  ),
)
```

### 4. Using EnhancedRatingBar

```dart
import 'package:customer_app/shared/widgets/enhanced_ui_components.dart';

EnhancedRatingBar(
  rating: 4.5,
  reviewCount: 128,
  size: 18,
  onTap: () => _navigateToReviews(),
)
```

### 5. Using ShimmerLoading for Loading States

```dart
import 'package:customer_app/shared/widgets/enhanced_ui_components.dart';

// Replace your loading state with shimmer
serviceAsync.when(
  data: (services) => ListView.builder(...),
  loading: () => ListView.builder(
    itemCount: 5,
    itemBuilder: (_, __) => ShimmerLoading(
      child: EnhancedServiceCard(
        serviceName: 'Loading...',
        providerName: 'Loading...',
        rating: 0,
        reviewCount: 0,
        price: 0,
        onTap: () {},
      ),
    ),
  ),
  error: (error, _) => ErrorWidget(error: error),
)
```

### 6. Using EnhancedProviderJobCard in Provider App

```dart
import 'package:provider_app/shared/widgets/enhanced_job_card.dart';

// In my_jobs_screen.dart
EnhancedProviderJobCard(
  jobId: job.id,
  serviceName: job.serviceName,
  customerName: job.customerName,
  budget: job.budget,
  scheduledDate: job.scheduledDate,
  location: job.location,
  status: 'available',
  rating: job.customerRating,
  reviewCount: job.reviewCount,
  customerImage: job.customerImageUrl,
  isHighPriority: job.isHighPriority,
  onTap: () => _viewJobDetails(job),
  onAccept: () => _acceptJob(job),
  onReject: () => _rejectJob(job),
)
```

### 7. Using EnhancedEarningsSummaryCard

```dart
import 'package:provider_app/shared/widgets/enhanced_job_card.dart';

EnhancedEarningsSummaryCard(
  totalEarnings: 45000,
  monthlyEarnings: 12000,
  weeklyEarnings: 3000,
  completedJobs: 156,
  acceptanceRate: 92.5,
  primaryColor: Color(0xFF6200EA),
)
```

---

## Integration Patterns

### Pattern 1: List Integration
```dart
// Replace basic ListTile with enhanced card
ListView.builder(
  itemCount: bookings.length,
  itemBuilder: (context, index) => EnhancedBookingCard(
    // ... parameters
  ),
)
```

### Pattern 2: Grid Integration
```dart
// Use in responsive grid layout
GridView.builder(
  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
    crossAxisCount: 2,
    childAspectRatio: 0.85,
  ),
  itemBuilder: (context, index) => EnhancedServiceCard(
    // ... parameters
  ),
)
```

### Pattern 3: Horizontal Scroll
```dart
SingleChildScrollView(
  scrollDirection: Axis.horizontal,
  child: Row(
    children: [
      for (var service in services)
        SizedBox(
          width: 200,
          child: EnhancedServiceCard(
            // ... parameters
          ),
        ),
    ],
  ),
)
```

### Pattern 4: Async Data Loading
```dart
// Combine with Riverpod async value
bookingsAsync.when(
  data: (bookings) => ListView.builder(
    itemCount: bookings.length,
    itemBuilder: (_, i) => EnhancedBookingCard(
      // ... parameters
    ),
  ),
  loading: () => Center(child: CircularProgressIndicator()),
  error: (error, _) => ErrorWidget(error: error),
)
```

---

## Styling Customization

### Custom Colors
```dart
EnhancedBookingCard(
  // ... other params
  // Colors are automatic based on status, but you can override in implementation
)
```

### Custom Sizes
```dart
EnhancedRatingBar(
  rating: 4.5,
  reviewCount: 128,
  size: 24, // Customize star size
)

EnhancedPromotionalBanner(
  // ... other params
  // Banner is responsive by default
)
```

### Status Color Reference
```dart
// Status -> Color Mapping (automatic in components)
'completed' -> Colors.green
'cancelled' -> Colors.red
'pending' -> Colors.orange
'confirmed' -> colorScheme.primary
'in_progress' -> Colors.blue
'available' -> Colors.green
'accepted' -> colorScheme.primary
```

---

## Best Practices

### 1. Always Provide Callbacks
```dart
✅ GOOD - Handles all interactions
EnhancedBookingCard(
  // ... params
  onTap: () => handleTap(),
  onReschedule: () => handleReschedule(),
  onCancel: () => handleCancel(),
)

❌ BAD - Missing callbacks
EnhancedBookingCard(
  // ... params only
)
```

### 2. Use Proper Loading States
```dart
✅ GOOD - Shows skeleton while loading
serviceAsync.when(
  loading: () => ShimmerLoading(child: EnhancedServiceCard(...)),
  // ...
)

❌ BAD - Shows nothing while loading
serviceAsync.when(
  loading: () => CircularProgressIndicator(),
  // ...
)
```

### 3. Responsive Layout
```dart
✅ GOOD - Responsive grid
GridView.builder(
  gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
    maxCrossAxisExtent: 300,
  ),
  // ...
)

❌ BAD - Fixed layout
GridView.builder(
  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
    crossAxisCount: 2,
  ),
  // ...
)
```

### 4. Error Handling
```dart
✅ GOOD - Handles errors gracefully
imageUrl != null
    ? Image.network(imageUrl!, errorBuilder: (_, __, ___) => placeholder)
    : placeholder

❌ BAD - May crash on error
Image.network(imageUrl!)
```

---

## Performance Tips

### 1. Memoization with Riverpod
```dart
@riverpod
BookingList bookingList(BookingListRef ref) {
  return ref.watch(allBookingsProvider).when(
    data: (bookings) => bookings.where((b) => b.isUpcoming).toList(),
    loading: () => [],
    error: (_, __) => [],
  );
}
```

### 2. Image Caching
```dart
// Images are cached by default with Image.network
EnhancedServiceCard(
  imageUrl: 'https://example.com/service.jpg',
  // Network automatically caches images
)
```

### 3. Lazy Loading
```dart
ListView.builder(
  itemCount: items.length,
  itemBuilder: (_, i) {
    if (i == items.length - 1) {
      ref.read(bookingsProvider.notifier).loadMore();
    }
    return EnhancedBookingCard(...);
  },
)
```

---

## Troubleshooting

### Issue: Card not responding to taps
**Solution**: Ensure `onTap` callback is provided
```dart
EnhancedBookingCard(
  // ... params
  onTap: () => Navigator.push(...), // Add this
)
```

### Issue: Images not loading
**Solution**: Check image URL and add error handler
```dart
imageUrl: 'https://valid-url.com/image.jpg',
// Component has built-in error handling
```

### Issue: Shimmer not animating smoothly
**Solution**: Ensure duration is appropriate
```dart
ShimmerLoading(
  duration: Duration(milliseconds: 1500), // Adjust if needed
  child: EnhancedServiceCard(...),
)
```

### Issue: Status colors not showing
**Solution**: Use lowercase status strings
```dart
status: 'completed', // Use lowercase
// Not: 'Completed' or 'COMPLETED'
```

---

## Testing Examples

### Unit Test
```dart
testWidgets('EnhancedBookingCard displays booking info', (tester) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: EnhancedBookingCard(
          bookingId: '123',
          serviceName: 'Test Service',
          providerName: 'Test Provider',
          status: 'confirmed',
          amount: 500,
          scheduledDate: DateTime.now(),
          location: 'Test Location',
          onTap: () {},
        ),
      ),
    ),
  );
  
  expect(find.text('Test Service'), findsOneWidget);
  expect(find.text('Test Provider'), findsOneWidget);
  expect(find.text('₹500'), findsOneWidget);
});
```

### Integration Test
```dart
// Test full user interaction
testWidgets('User can interact with booking card', (tester) async {
  // ... setup widget
  
  await tester.tap(find.byType(EnhancedBookingCard));
  await tester.pumpAndSettle();
  
  expect(find.byType(BookingDetailsPage), findsOneWidget);
});
```

---

## Migration Guide from Old Components

### From Basic ListTile to EnhancedBookingCard
```dart
// OLD
ListTile(
  title: Text(booking.serviceName),
  subtitle: Text(booking.providerName),
  trailing: Text('₹${booking.amount}'),
  onTap: () => showBookingDetails(),
)

// NEW
EnhancedBookingCard(
  bookingId: booking.id,
  serviceName: booking.serviceName,
  providerName: booking.providerName,
  amount: booking.amount,
  status: booking.status,
  scheduledDate: booking.date,
  location: booking.location,
  onTap: () => showBookingDetails(),
)
```

### From Basic Card to EnhancedServiceCard
```dart
// OLD
Card(
  child: Column(
    children: [
      Image.network(service.imageUrl),
      Text(service.name),
      Text('₹${service.price}'),
    ],
  ),
)

// NEW
EnhancedServiceCard(
  serviceName: service.name,
  providerName: service.providerName,
  rating: service.rating,
  reviewCount: service.reviewCount,
  price: service.price,
  imageUrl: service.imageUrl,
  onTap: () => showServiceDetails(),
)
```

---

## Component Matrix

| Component | App | Type | Purpose | LOC |
|-----------|-----|------|---------|-----|
| EnhancedBookingCard | Customer | Widget | Booking display | 120 |
| EnhancedServiceCard | Customer | Widget | Service listing | 150 |
| EnhancedTransactionCard | Customer | Widget | Transaction history | 140 |
| EnhancedPromotionalBanner | Customer | Widget | Promotions | 80 |
| EnhancedCategoryCard | Customer | Widget | Category grid | 60 |
| ShimmerLoading | Customer | Widget | Loading skeleton | 40 |
| EnhancedQuickAction | Customer | Widget | Action buttons | 50 |
| EnhancedRatingBar | Customer | Widget | Star ratings | 60 |
| EnhancedMessageOverlay | Customer | Widget | Message display | 50 |
| EnhancedProviderJobCard | Provider | Widget | Job listing | 180 |
| EnhancedEarningsSummaryCard | Provider | Widget | Earnings display | 100 |
| Dashboard Components | Admin | React | Analytics | 380 |

---

**Last Updated**: 2025-10-18
**Version**: 1.0 - Production Ready
