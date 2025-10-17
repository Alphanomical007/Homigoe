# Quick Reference - UI Components

## 🎯 Quick Start

### Customer App - Enhanced Booking Card
```dart
import 'package:customer_app/shared/widgets/enhanced_booking_card.dart';

EnhancedBookingCard(
  bookingId: '123',
  serviceName: 'AC Repair',
  providerName: 'John Tech',
  status: 'confirmed',
  amount: 599.0,
  scheduledDate: DateTime.now().add(Duration(days: 2)),
  location: '123 Main St',
  onTap: () => Navigator.push(...),
  onReschedule: () => reschedule(),
  onCancel: () => cancelBooking(),
)
```

### Provider App - Enhanced Job Card
```dart
import 'package:provider_app/shared/widgets/enhanced_job_card.dart';

EnhancedProviderJobCard(
  jobId: 'job123',
  serviceName: 'Plumbing',
  customerName: 'Rahul',
  budget: 1500,
  scheduledDate: DateTime.now(),
  location: 'Bangalore',
  status: 'available',
  isHighPriority: true,
  onAccept: () => acceptJob(),
  onReject: () => rejectJob(),
)
```

### Admin App - Metric Card
```tsx
import { EnhancedMetricCard } from '@/components/dashboard/EnhancedDashboardComponents';

<EnhancedMetricCard
  title="Total Bookings"
  value="1,234"
  description="This month"
  icon={<Calendar className="w-5 h-5" />}
  trend="up"
  trendValue="+12%"
/>
```

---

## 📁 File Locations

### Customer App
- `lib/shared/widgets/enhanced_booking_card.dart` - Booking cards (408 lines)
- `lib/shared/widgets/enhanced_ui_components.dart` - UI utilities (468 lines)
- `lib/features/checkout/presentation/services/receipt_service.dart` - Receipt handling

### Provider App
- `lib/shared/widgets/enhanced_job_card.dart` - Job & earnings cards (463 lines)
- `lib/features/jobs/presentation/widgets/job_filter_widget.dart` - Filtering

### Admin App
- `src/components/dashboard/EnhancedDashboardComponents.tsx` - Dashboard (380 lines)

---

## 🎨 Component List

| Component | File | Purpose | Status |
|-----------|------|---------|--------|
| EnhancedBookingCard | enhanced_booking_card.dart | Booking display | ✅ |
| EnhancedServiceCard | enhanced_booking_card.dart | Service listing | ✅ |
| EnhancedTransactionCard | enhanced_booking_card.dart | Transaction history | ✅ |
| EnhancedPromotionalBanner | enhanced_ui_components.dart | Promotions | ✅ |
| EnhancedCategoryCard | enhanced_ui_components.dart | Categories | ✅ |
| ShimmerLoading | enhanced_ui_components.dart | Loading skeleton | ✅ |
| EnhancedQuickAction | enhanced_ui_components.dart | Action buttons | ✅ |
| EnhancedRatingBar | enhanced_ui_components.dart | Star ratings | ✅ |
| EnhancedMessageOverlay | enhanced_ui_components.dart | Messages | ✅ |
| EnhancedProviderJobCard | enhanced_job_card.dart | Job listing | ✅ |
| EnhancedEarningsSummaryCard | enhanced_job_card.dart | Earnings | ✅ |
| EnhancedMetricCard | EnhancedDashboardComponents.tsx | KPI metrics | ✅ |

---

## 🚀 Common Patterns

### List Integration
```dart
ListView.builder(
  itemCount: items.length,
  itemBuilder: (_, i) => EnhancedBookingCard(...),
)
```

### Grid Integration
```dart
GridView.builder(
  gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(maxCrossAxisExtent: 300),
  itemBuilder: (_, i) => EnhancedServiceCard(...),
)
```

### Async Loading
```dart
bookingsAsync.when(
  loading: () => ShimmerLoading(child: EnhancedBookingCard(...)),
  data: (data) => ListView.builder(...),
  error: (e, _) => ErrorWidget(error: e),
)
```

---

## 🔍 Status Color Reference

**Booking Statuses:**
- `completed` → Green ✅
- `cancelled` → Red ❌
- `pending` → Orange ⏳
- `confirmed` → Primary Color ✔️
- `in_progress` → Blue 🔄

**Job Statuses:**
- `available` → Green 📋
- `accepted` → Primary Color ✔️
- `completed` → Blue ✅
- `cancelled` → Red ❌

---

## 📚 Documentation Links

1. **UI_IMPROVEMENTS_SESSION_SUMMARY.md** - Complete overview
2. **UI_IMPLEMENTATION_GUIDE.md** - Detailed examples & best practices
3. **FINAL_SESSION_REPORT.md** - Executive summary
4. **In-code comments** - Implementation details

---

## ⚡ Performance Tips

- Images are auto-cached by Flutter
- Use ShimmerLoading for better UX
- Lazy load large lists
- Memoize Riverpod providers
- Use const constructors

---

## 🐛 Troubleshooting

| Issue | Solution |
|-------|----------|
| Card not responding | Add `onTap` callback |
| Image not loading | Check URL validity |
| Shimmer not animating | Adjust duration |
| Status not showing | Use lowercase status |
| Colors not appearing | Verify status string |

---

## ✅ Pre-Integration Checklist

- [ ] Read UI_IMPLEMENTATION_GUIDE.md
- [ ] Understand component props
- [ ] Check status color reference
- [ ] Test in widget
- [ ] Verify callbacks working
- [ ] Check responsive layout
- [ ] Test on different screen sizes
- [ ] Verify error states

---

**Last Updated**: 2025-10-18
**Version**: 1.0
**Status**: Production Ready ✅
