/// Configuration values for payment integrations.
///
/// Defaults are intentionally obvious placeholders so the app can operate in
/// development mode without reaching live gateways. Provide real keys at
/// build time via `--dart-define` when running the customer app.
class PaymentConfig {
    PaymentConfig._();

    /// ISO currency code used for monetary calculations within the app.
    static const String currency = String.fromEnvironment(
        'BOOKING_CURRENCY',
        defaultValue: 'inr',
    );

    // Payment gateways removed.
}
