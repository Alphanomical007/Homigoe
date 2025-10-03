# 🎨 Prompt 5 Visual Component Guide

## Provider Verification Modal Layout

```
┌─────────────────────────────────────────────────────────────┐
│ Provider Verification                    [Pending] [X]       │
├─────────────────────────────────────────────────────────────┤
│ [Overview] [Documents] [History]                             │
├─────────────────────────────────────────────────────────────┤
│                                                               │
│  ┌──────────────────────────────────────────────────────┐  │
│  │ Overview Tab                                          │  │
│  │                                                       │  │
│  │  ┌────┐                                              │  │
│  │  │ 👤 │  John Smith                                  │  │
│  │  │    │  📧 john@example.com                         │  │
│  │  └────┘  📞 (555) 123-4567                           │  │
│  │          ⭐ 4.8 / 5.0                                 │  │
│  │                                                       │  │
│  │  ──────────────────────────────────────              │  │
│  │                                                       │  │
│  │  Service Type         Experience                     │  │
│  │  💼 Plumbing          🔧 5 years                     │  │
│  │                                                       │  │
│  │  Bio                                                  │  │
│  │  "Licensed plumber with extensive residential..."    │  │
│  │                                                       │  │
│  │  Applied On                                           │  │
│  │  Dec 15, 2024 03:45 PM                               │  │
│  │                                                       │  │
│  └──────────────────────────────────────────────────────┘  │
│                                                               │
│  ┌──────────────────────────────────────────────────────┐  │
│  │ Verification Decision                                 │  │
│  │                                                       │  │
│  │  Approval Notes (Optional)                           │  │
│  │  ┌─────────────────────────────────────────────┐    │  │
│  │  │ Add any notes about approval...             │    │  │
│  │  │                                              │    │  │
│  │  └─────────────────────────────────────────────┘    │  │
│  │                                                       │  │
│  │  ────────────────────────────────────────            │  │
│  │                                                       │  │
│  │  Rejection Reason                                     │  │
│  │  ┌─────────────────────────────────────────────┐    │  │
│  │  │ Select reason ▼                             │    │  │
│  │  └─────────────────────────────────────────────┘    │  │
│  │                                                       │  │
│  │  Additional Details                                   │  │
│  │  ┌─────────────────────────────────────────────┐    │  │
│  │  │ Provide detailed explanation...             │    │  │
│  │  │                                              │    │  │
│  │  └─────────────────────────────────────────────┘    │  │
│  └──────────────────────────────────────────────────────┘  │
│                                                               │
├─────────────────────────────────────────────────────────────┤
│             [Cancel]  [❌ Reject]  [✅ Approve]              │
└─────────────────────────────────────────────────────────────┘

Width: 900px  |  Height: Auto (min 600px)
```

## Documents Tab Layout

```
┌─────────────────────────────────────────────────────────────┐
│ [Overview] [Documents] [History]                             │
├─────────────────────────────────────────────────────────────┤
│                                                               │
│  ┌──────────────────────────────────────────────────────┐  │
│  │ 📄 Professional License                              │  │
│  │ Type: LICENSE • Uploaded: Dec 10, 2024              │  │
│  │                                      [🔍] [📥]       │  │
│  └──────────────────────────────────────────────────────┘  │
│                                                               │
│  ┌──────────────────────────────────────────────────────┐  │
│  │ 📄 Government ID                                     │  │
│  │ Type: ID • Uploaded: Dec 10, 2024                   │  │
│  │                                      [🔍] [📥]       │  │
│  └──────────────────────────────────────────────────────┘  │
│                                                               │
│  ┌──────────────────────────────────────────────────────┐  │
│  │ 📄 Trade Certificate                                 │  │
│  │ Type: CERTIFICATE • Uploaded: Dec 10, 2024          │  │
│  │                                      [🔍] [📥]       │  │
│  └──────────────────────────────────────────────────────┘  │
│                                                               │
│  ┌──────────────────────────────────────────────────────┐  │
│  │                                                       │  │
│  │              [Document Preview Area]                  │  │
│  │                                                       │  │
│  │                   (500px height)                      │  │
│  │                                                       │  │
│  └──────────────────────────────────────────────────────┘  │
│                                                               │
└─────────────────────────────────────────────────────────────┘
```

## History Tab Layout

```
┌─────────────────────────────────────────────────────────────┐
│ [Overview] [Documents] [History]                             │
├─────────────────────────────────────────────────────────────┤
│                                                               │
│  ┌──────────────────────────────────────────────────────┐  │
│  │ [REJECTED]                Dec 14, 2024 02:30 PM      │  │
│  │ By: Admin Mike                                        │  │
│  │ Reason: Invalid Credentials                           │  │
│  │ Notes: License number could not be verified...       │  │
│  └──────────────────────────────────────────────────────┘  │
│                                                               │
│  ┌──────────────────────────────────────────────────────┐  │
│  │ [REQUESTED CHANGES]       Dec 12, 2024 10:15 AM      │  │
│  │ By: Admin Sarah                                       │  │
│  │ Notes: Please upload a clearer photo of license...   │  │
│  └──────────────────────────────────────────────────────┘  │
│                                                               │
└─────────────────────────────────────────────────────────────┘
```

## Booking Detail Drawer Layout

```
┌───────────────────────────────────────────┐
│  Booking Details          [Confirmed] [X]  │ ← Blue Header
│  ID: BK-2024-12345                         │
├───────────────────────────────────────────┤
│                                            │
│  ┌──────────────────────────────────────┐ │
│  │ 💼 Plumbing Service                  │ │
│  │                                      │ │
│  │  Scheduled Date      Time            │ │
│  │  Dec 20, 2024        10:00 AM       │ │
│  │                                      │ │
│  │  💰 $150.00                          │ │
│  └──────────────────────────────────────┘ │
│                                            │
│  ┌──────────────────────────────────────┐ │
│  │ Customer Information                 │ │
│  │                                      │ │
│  │  ┌───┐                               │ │
│  │  │ 👤│  Jane Doe                     │ │
│  │  └───┘  📧 jane@example.com          │ │
│  │         📞 (555) 987-6543            │ │
│  │         📍 123 Main St, NYC          │ │
│  └──────────────────────────────────────┘ │
│                                            │
│  ┌──────────────────────────────────────┐ │
│  │ Provider Information                 │ │
│  │                                      │ │
│  │  ┌───┐                               │ │
│  │  │ 👤│  John Smith  ⭐ 4.8           │ │
│  │  └───┘  Plumbing                     │ │
│  │         📧 john@example.com          │ │
│  │         📞 (555) 123-4567            │ │
│  └──────────────────────────────────────┘ │
│                                            │
│  ┌──────────────────────────────────────┐ │
│  │ 📍 Job Location                      │ │
│  │ 123 Main St, New York, NY            │ │
│  │                                      │ │
│  │  ┌────────────────────────────────┐ │ │
│  │  │                                │ │ │
│  │  │      [Google Maps Embed]       │ │ │
│  │  │         📍 marker              │ │ │
│  │  │                                │ │ │
│  │  └────────────────────────────────┘ │ │
│  └──────────────────────────────────────┘ │
│                                            │
│  ┌──────────────────────────────────────┐ │
│  │ ⏰ Status Timeline                   │ │
│  │                                      │ │
│  │  ● Booking Created                   │ │
│  │  │ Dec 15, 2024 09:00 AM            │ │
│  │  │ Customer submitted request        │ │
│  │  │                                   │ │
│  │  ● Confirmed                         │ │
│  │  │ Dec 15, 2024 09:30 AM            │ │
│  │  │ By: System                        │ │
│  │  │                                   │ │
│  │  ○ In Progress                       │ │
│  │    Dec 20, 2024 10:00 AM            │ │
│  └──────────────────────────────────────┘ │
│                                            │
│  ┌──────────────────────────────────────┐ │
│  │ 📝 Admin Notes                       │ │
│  │                                      │ │
│  │  ┌───┐                               │ │
│  │  │ A │  Admin Sarah                  │ │
│  │  └───┘  Customer requested early...  │ │
│  │         Dec 15, 2024 10:00 AM        │ │
│  │                                      │ │
│  │  ──────────────────────────────      │ │
│  │                                      │ │
│  │  ┌─────────────────────────────┐    │ │
│  │  │ Add a note...               │    │ │
│  │  └─────────────────────────────┘    │ │
│  │                           [✉️ Add]   │ │
│  └──────────────────────────────────────┘ │
│                                            │
│  ┌──────────────────────────────────────┐ │
│  │ ⚠️ Dispute Open  [Open]              │ │ ← Red Border
│  │                                      │ │
│  │  Reason: Service Quality Issue       │ │
│  │  "The job was not completed as..."   │ │
│  │  Filed by customer on Dec 16, 2024   │ │
│  │                                      │ │
│  │  ┌─────────────────────────────┐    │ │
│  │  │ Enter resolution details... │    │ │
│  │  │                             │    │ │
│  │  └─────────────────────────────┘    │ │
│  │                                      │ │
│  │      [Mark as Resolved]              │ │
│  └──────────────────────────────────────┘ │
│                                            │
│  ┌──────────────────────────────────────┐ │
│  │ 🔄 Update Status                     │ │
│  │                                      │ │
│  │  [In Progress ▼]      [Update]      │ │
│  └──────────────────────────────────────┘ │
│                                            │
└───────────────────────────────────────────┘

Width: 600px  |  Height: calc(100vh - 80px)
Anchor: right  |  Scrollable: Yes
```

## Color Legend

### Provider Verification Modal
- **Header Background:** Primary Blue (#2563eb)
- **Approve Button:** Success Green (#2e7d32)
- **Reject Button:** Error Red (#d32f2f)
- **Status Chips:**
  - Pending: Warning Orange (#ed6c02)
  - Active: Success Green
  - Rejected: Error Red
  - Suspended: Grey

### Booking Detail Drawer
- **Header Background:** Primary Blue (#2563eb)
- **Money Amount:** Success Green
- **Dispute Border:** Error Red (2px)
- **Completed Steps:** Check mark (Green)
- **Current Step:** Dot (Blue)
- **Status Chips:**
  - Completed: Green
  - In Progress: Blue
  - Pending: Orange
  - Cancelled: Red

## Responsive Breakpoints

### Provider Verification Modal
- **Desktop (>960px):** 900px width, centered
- **Tablet (600-960px):** 90% width, centered
- **Mobile (<600px):** 95% width, centered

### Booking Detail Drawer
- **Desktop (>600px):** 600px width, slide from right
- **Mobile (<600px):** 100% width (full screen)

## Interactive Elements

### Provider Verification Modal
1. **Tab Navigation:** Click to switch between Overview, Documents, History
2. **Document Cards:** Hover shows elevation, click previews in iframe
3. **Zoom Icon:** Opens document in new tab
4. **Download Icon:** Downloads document file
5. **Rejection Dropdown:** Enables/disables details textarea
6. **Action Buttons:** Show loading spinner during API calls

### Booking Detail Drawer
1. **Header Close Button:** Closes drawer
2. **Map:** Interactive Google Map with zoom/pan
3. **Add Note Form:** Textarea with send button
4. **Dispute Resolution:** Textarea with resolve button
5. **Status Dropdown:** Updates booking status
6. **Timeline:** Vertical stepper showing progression

## Animation & Transitions

- **Modal:** Fade in (300ms) with scale transform
- **Drawer:** Slide from right (225ms cubic-bezier)
- **Document Cards:** Hover elevation + translateY(-2px)
- **Buttons:** Ripple effect on click
- **Loading States:** Circular progress spinner
- **Alerts:** Slide down from top with auto-dismiss

## Accessibility Features

- ✅ ARIA labels on all interactive elements
- ✅ Keyboard navigation support (Tab, Enter, Escape)
- ✅ Focus indicators on form inputs
- ✅ Screen reader friendly
- ✅ Color contrast ratios meet WCAG AA
- ✅ Alt text for icons
- ✅ Semantic HTML structure

## Best Practices Implemented

1. **State Management:** React hooks (useState, useEffect)
2. **Error Handling:** Try-catch blocks with user-friendly messages
3. **Loading States:** Disabled buttons + spinners during API calls
4. **Validation:** Required fields enforced before submission
5. **Feedback:** Success/error Snackbar notifications
6. **Performance:** Conditional rendering to minimize DOM nodes
7. **Type Safety:** Full TypeScript interfaces for all props
8. **Reusability:** Standalone components with clear APIs
