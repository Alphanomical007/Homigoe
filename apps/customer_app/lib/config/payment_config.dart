/// Configuration values for payment integrations.
///
/// Defaults are intentionally obvious placeholders so the app can operate in
/// development mode without reaching live gateways. Provide real keys at
/// build time via `--dart-define` when running the customer app.
class PaymentConfig {
    PaymentConfig._();

    /// Stripe publishable key injected from the build environment.
    /// Uses a placeholder so the runtime stays in a non-transactional state
    /// unless an explicit key is supplied (recommended to use Stripe **test** keys during dev).
    static const String stripePublishableKey =
            String.fromEnvironment(
        'STRIPE_PUBLISHABLE_KEY',
        defaultValue: 'pk_test_REPLACE_WITH_YOUR_KEY',
    );

    /// Optional merchant name surfaced on native payment sheets.
    static const String merchantDisplayName = String.fromEnvironment(
        'STRIPE_MERCHANT_DISPLAY_NAME',
        defaultValue: 'Homigoe Test Store',
    );

    /// Razorpay credentials injected via dart-define when enabled.
    static const String razorpayKeyId = String.fromEnvironment(
        'RAZORPAY_KEY_ID',
        defaultValue: 'rzp_test_REPLACE_WITH_YOUR_KEY',
    );

    static const String razorpayKeySecret = String.fromEnvironment(
        'RAZORPAY_KEY_SECRET',
        defaultValue: '',
    );

    /// ISO currency code used for monetary calculations within the app.
    static const String currency = String.fromEnvironment(
        'BOOKING_CURRENCY',
        defaultValue: 'inr',
    );

    /// Stripe readiness flag.
    static bool get isStripeConfigured =>
            stripePublishableKey.startsWith('pk_') &&
            !stripePublishableKey.contains('REPLACE_WITH_YOUR_KEY');

    /// Razorpay readiness flag.
    static bool get isRazorpayConfigured =>
            razorpayKeyId.startsWith('rzp_') &&
            !razorpayKeyId.contains('REPLACE_WITH_YOUR_KEY');
}
