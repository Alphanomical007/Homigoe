# Multi-Step Booking Flow

A comprehensive multi-step booking flow inspired by Urban Company's user-friendly process. This implementation provides a smooth and intuitive booking experience for home services.

## Features

### 🗓️ Step 1: Schedule Selection
- **Date Selection**: Horizontal scrollable date cards showing the next 7 days
- **Time Slot Selection**: Grid layout of available time slots (9 AM to 7 PM)
- **Service Information**: Displays selected service details and pricing
- **Visual Feedback**: Selected date and time are highlighted with primary colors
- **Validation**: Users cannot proceed without selecting both date and time

### 📍 Step 2: Address Selection
- **Search Functionality**: Search for addresses with real-time filtering
- **Saved Addresses**: Display previously saved addresses (Home, Office)
- **Address Types**: Different icons for home, work, and other address types
- **Google Places Integration Ready**: Structure prepared for Google Places API
- **Add New Address**: Option to add new addresses (placeholder for future implementation)
- **Current Location**: Location icon for GPS-based address selection

### ✅ Step 3: Confirmation & Details
- **Booking Summary**: Comprehensive review of all selected details
- **Service Details Card**: Service name, description, and icon
- **Schedule Card**: Selected date and time with clear formatting
- **Address Card**: Full address details
- **Instructions Field**: Multi-line text field for special instructions
- **Price Breakdown**: Detailed pricing with service charges and fees
- **Total Calculation**: Clear total amount display

## UI/UX Design Principles

### Visual Design
- **Consistent Theming**: Uses app-wide color scheme and typography
- **Card-Based Layout**: Clean card designs for better visual hierarchy
- **Progressive Disclosure**: Information revealed step-by-step
- **Visual Feedback**: Selected states clearly indicated
- **Proper Spacing**: Consistent margins and padding throughout

### User Experience
- **Progress Indicator**: Top progress bar showing current step and completion
- **Step Labels**: Clear labeling of each step (Schedule, Address, Confirmation)
- **Navigation Controls**: Back and Continue buttons for easy navigation
- **Validation**: Form validation prevents progression without required fields
- **Loading States**: Built-in support for loading indicators
- **Error Handling**: Graceful error handling and user feedback

### Accessibility
- **Screen Reader Support**: Proper semantic structure and labels
- **Touch Targets**: Adequate size for touch interactions
- **Contrast Ratios**: High contrast for text readability
- **Focus Management**: Proper focus handling for keyboard navigation

## Technical Implementation

### Architecture
```
lib/features/booking/
├── models/
│   └── booking_data.dart          # Data model for booking information
├── presentation/
│   ├── pages/
│   │   └── booking_flow_page.dart # Main booking flow controller
│   └── widgets/
│       ├── schedule_step.dart     # Step 1: Date and time selection
│       ├── address_step.dart      # Step 2: Address selection
│       └── confirmation_step.dart # Step 3: Booking confirmation
```

### State Management
- **Local State**: Each step manages its own state using StatefulWidget
- **Data Passing**: BookingData model passed between steps
- **Callbacks**: Parent-child communication via callback functions
- **Validation**: Real-time validation with visual feedback

### Navigation
- **PageView**: Smooth page transitions between steps
- **Controlled Navigation**: Prevents direct swiping, enforces step validation
- **Progress Tracking**: Visual progress indicator updates automatically
- **Back Navigation**: Proper back button handling

## Integration Points

### Google Maps Places API
The address step is structured to easily integrate with Google Places API:
```dart
// Ready for Google Places integration
class AddressStep extends StatefulWidget {
  // Current implementation uses mock data
  // Replace with actual Google Places API calls
}
```

### Payment Integration
The confirmation step provides a foundation for payment integration:
```dart
// Price breakdown ready for payment gateway
Widget _buildPriceBreakdownCard() {
  // Add payment method selection
  // Integrate with payment providers
}
```

### Backend Integration
The booking data model is ready for API integration:
```dart
class BookingData {
  // Convert to JSON for API calls
  Map<String, dynamic> toJson() {
    // Implementation for backend submission
  }
}
```

## Usage Example

```dart
// Navigate to booking flow from service selection
Navigator.push(
  context,
  MaterialPageRoute(
    builder: (context) => BookingFlowPage(
      serviceName: 'AC Service & Repair',
      serviceDescription: 'Professional AC maintenance and repair',
      servicePrice: 999.0,
    ),
  ),
);
```

## Customization

### Theming
The booking flow uses the app's theme system and can be customized by modifying:
- `AppColors` for color scheme
- `AppTextStyles` for typography
- Component-specific styling in each widget

### Time Slots
Modify available time slots in `ScheduleStep`:
```dart
final List<String> _availableTimeSlots = [
  '9:00 AM - 10:00 AM',
  // Add or modify time slots as needed
];
```

### Price Calculation
Customize pricing logic in `BookingData`:
```dart
double get totalPrice {
  // Add custom pricing logic
  // Service fees, taxes, discounts, etc.
  return servicePrice + additionalFees;
}
```

## Future Enhancements

1. **Real-time Availability**: Integration with service provider schedules
2. **Dynamic Pricing**: Time-based or demand-based pricing
3. **Multiple Service Selection**: Booking multiple services in one flow
4. **Recurring Bookings**: Support for recurring service bookings
5. **Service Provider Selection**: Choose specific service providers
6. **Real-time Tracking**: Track service provider location and ETA
7. **In-app Payments**: Complete payment integration
8. **Push Notifications**: Booking confirmations and reminders

## Dependencies

- **Flutter Material**: For UI components and theming
- **Custom Widgets**: App-specific button and text field components
- **State Management**: Local state with callback pattern

## Testing

The booking flow includes comprehensive validation and error handling:
- Form validation at each step
- Required field checking
- Data persistence across steps
- Navigation flow testing
- UI responsiveness testing

---

This booking flow provides a solid foundation for a production-ready booking system with room for customization and integration with various backend services and third-party APIs.