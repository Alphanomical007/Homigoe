/// Route names for navigation in the Customer App
class RouteConstants {
  // Authentication Routes
  static const String login = '/login';
  static const String register = '/register';
  static const String forgotPassword = '/forgot-password';
  static const String splash = '/splash';
  
  // Main App Routes
  static const String home = '/home';
  static const String search = '/search';
  static const String profile = '/profile';
  
  // Booking Routes
  static const String bookings = '/bookings';
  static const String activeOrders = '/active-orders';
  static const String bookingDetails = '/booking-details';
  static const String createBooking = '/create-booking';
  static const String bookingConfirmation = '/booking-confirmation';
  static const String chatRoom = '/job-chat';
  
  // Payment Routes
  static const String checkout = '/checkout';
  static const String paymentSuccess = '/payment-success';
  static const String paymentFailure = '/payment-failure';
  static const String transactionHistory = '/transaction-history';
  
  // Service Routes
  static const String serviceDetails = '/service-details';
  static const String serviceReviews = '/service-reviews';
  
  // Settings Routes
  static const String settings = '/settings';
  static const String editProfile = '/edit-profile';
  static const String notifications = '/notifications';
  static const String help = '/help';
  static const String about = '/about';

  // Feature Routes
  static const String wallet = '/wallet';
  static const String referral = '/referral';
  static const String addressList = '/address-list';
  static const String addAddress = '/add-address';
  static const String favorites = '/favorites';
  static const String cart = '/cart';
  static const String locationPicker = '/location-picker';
}