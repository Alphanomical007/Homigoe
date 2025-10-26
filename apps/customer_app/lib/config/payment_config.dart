/// Configuration values for payment integrations.
///
/// These values default to obvious placeholders so the app can run in
/// development/demo mode without accidentally attempting live transactions.
class PaymentConfig {
  PaymentConfig._();

  /// Optional merchant name for the payment sheet / card form.
  static const String merchantDisplayName =
      String.fromEnvironment('MERCHANT_DISPLAY_NAME',
          defaultValue: 'Homigo');

  /// ISO currency code used across the booking flow.
  static const String currency =
      String.fromEnvironment('BOOKING_CURRENCY', defaultValue: 'inr');
}
