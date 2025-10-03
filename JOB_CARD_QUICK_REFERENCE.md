# JobCard Widget - Quick Reference

## 📦 Import

```dart
import 'package:provider_app/shared/widgets/job_card.dart';
```

---

## 🎯 Basic Usage

```dart
JobCard(
  job: providerJob,
  onTap: () => Navigator.push(...),
)
```

---

## 📋 Visual Design

### Card Layout

```
┌────────────────────────────────────────┐
│ [🔧] Service Name          [STATUS]   │
│      Description                       │
│                                        │
│ 📅 4 Oct 2025        🕐 10:00 AM     │
│                                        │
│ 👤 Customer Name            💰 ₹999  │
└────────────────────────────────────────┘
```

### Status Colors

| Status | Color | Hex |
|--------|-------|-----|
| 🟠 Pending | Orange | `#FF9800` |
| 🟢 Confirmed | Green | `#4CAF50` |
| 🔵 In Progress | Blue | `#2196F3` |
| 🟣 Completed | Purple | `#9C27B0` |
| 🔴 Cancelled | Red | `#F44336` |

---

## 🔧 Parameters

### JobCard

```dart
JobCard(
  job: providerJob,        // Required
  onTap: () {},            // Optional
  showCustomerName: true,  // Optional, default: true
  elevation: 2.0,          // Optional, uses cardTheme if null
)
```

### JobStatusTag

```dart
JobStatusTag(
  status: JobStatus.confirmed,     // Required
  statusText: 'CONFIRMED',         // Required
  statusColor: Colors.green,       // Required
  padding: EdgeInsets.all(8),      // Optional
)
```

---

## 💡 Common Patterns

### In ListView

```dart
ListView.builder(
  itemCount: jobs.length,
  itemBuilder: (context, index) => JobCard(
    job: jobs[index],
    onTap: () => _handleTap(jobs[index]),
  ),
)
```

### With Navigation

```dart
JobCard(
  job: job,
  onTap: () {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => JobDetailsScreen(job: job),
      ),
    );
  },
)
```

### Without Customer Name

```dart
JobCard(
  job: job,
  showCustomerName: false,
  onTap: () => _viewDetails(job),
)
```

### Custom Elevation

```dart
JobCard(
  job: job,
  elevation: 4.0,
  onTap: () => _handleTap(job),
)
```

### Status Tag Standalone

```dart
// Use the status tag separately anywhere
JobStatusTag(
  status: job.status,
  statusText: job.statusText,
  statusColor: job.statusColor,
)
```

---

## 🎨 Theme Integration

**Uses from Theme:**
- `cardTheme` → Card styling
- `colorScheme.primary` → Icon background
- `colorScheme.primaryContainer` → Price badge
- `textTheme.titleMedium` → Service title
- `textTheme.bodyMedium` → Date/time
- `textTheme.labelLarge` → Price

**Custom Colors:**
- Status colors from `ProviderJob.statusColor`
- Icon gradients with primary color
- Opacity variations for depth

---

## ✅ Checklist

**Card displays:**
- [x] Service icon with gradient
- [x] Service name and description
- [x] Date and time
- [x] Customer/partner name
- [x] Price in badge
- [x] Status tag with color

**Features:**
- [x] Tap callback
- [x] Theme integration
- [x] Text overflow handling
- [x] Responsive layout
- [x] Material ripple effect

---

## 📊 Data Required

**ProviderJob fields used:**
- `serviceName` → Header
- `serviceDescription` → Below title
- `serviceIconData` → Icon
- `formattedDate` → Date section
- `timeSlot` → Time section
- `customerName` → Footer
- `formattedPrice` → Price badge
- `status` → Status tag enum
- `statusText` → Status tag text
- `statusColor` → Status tag color

---

## 🚀 Quick Test

```dart
// Test data
final testJob = ProviderJob(
  id: 'test_1',
  customerId: 'cust_1',
  customerName: 'John Doe',
  customerPhone: '+91 1234567890',
  serviceName: 'AC Service',
  serviceDescription: 'Complete AC maintenance',
  serviceIcon: 'ac',
  scheduledDate: DateTime.now(),
  timeSlot: '10:00 AM - 11:00 AM',
  address: '123 Main St',
  price: 999.0,
  status: JobStatus.confirmed,
  createdAt: DateTime.now(),
);

// Use in widget
JobCard(
  job: testJob,
  onTap: () => print('Tapped!'),
)
```

---

## 📍 Location

```
apps/provider_app/lib/
└── shared/
    └── widgets/
        └── job_card.dart
```

---

## 🔗 Related

- **ServiceListItemCard** → Customer app service cards
- **LocationHeader** → Customer app location display
- **ProviderJob** → Job model definition

---

**Status:** ✅ Ready to Use | **Version:** 1.0.0
