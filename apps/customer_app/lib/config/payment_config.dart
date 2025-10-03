/// Configuration values for payment integrations.
///
/// These values default to obvious placeholders so the app can run in
/// development/demo mode without accidentally attempting live transactions.
/// Provide real keys at build time via `--dart-define` when running the
/// customer app:
///
/// ```
/// flutter run \
///   --dart-define=STRIPE_PUBLISHABLE_KEY=pk_test_12345 \
///   --dart-define=STRIPE_MERCHANT_DISPLAY_NAME=Homigo
/// ```
///
/// The publishable key must be a Stripe **test** key during development.
class PaymentConfig {
  PaymentConfig._();

  /// Stripe publishable key injected from the build environment. The default
  /// placeholder keeps the runtime in demo mode when a real key is not
  /// provided.
  static const String stripePublishableKey =
      String.fromEnvironment('STRIPE_PUBLISHABLE_KEY',
          defaultValue: 'pk_test_REPLACE_WITH_YOUR_KEY');

  /// Optional merchant name for the native payment sheet / card form.
  static const String merchantDisplayName =
      String.fromEnvironment('STRIPE_MERCHANT_DISPLAY_NAME',
          defaultValue: 'Homigo Test Store');

  /// ISO currency code used across the booking flow.
  static const String currency =
      String.fromEnvironment('BOOKING_CURRENCY', defaultValue: 'inr');

  /// Convenience flag that indicates whether Stripe can be initialised.
  static bool get isStripeConfigured =>
      stripePublishableKey.startsWith('pk_') &&
      !stripePublishableKey.contains('REPLACE_WITH_YOUR_KEY');
}
