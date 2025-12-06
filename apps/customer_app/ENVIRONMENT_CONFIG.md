# Environment Configuration Guide

## Overview
This app uses environment variables for API keys and sensitive configuration to keep them secure and separate from source code.

## Development Setup

### Using dart-define (Recommended)

Run the app with environment variables:

```bash
flutter run --dart-define=ENVIRONMENT=development \
  --dart-define=RAZORPAY_KEY_ID=rzp_test_YOUR_KEY \
  --dart-define=GOOGLE_MAPS_API_KEY=YOUR_KEY
```

### Build with environment variables:

```bash
flutter build apk --dart-define=ENVIRONMENT=production \
  --dart-define=RAZORPAY_KEY_ID=rzp_live_YOUR_LIVE_KEY \
  --dart-define=RAZORPAY_KEY_SECRET=YOUR_SECRET \
  --dart-define=GOOGLE_MAPS_API_KEY=YOUR_KEY
```

## Environment Variables

### Required for Production:
- `ENVIRONMENT` - Environment type (development, staging, production)
- `RAZORPAY_KEY_ID` - Razorpay API key (must start with rzp_live_ in production)
- `RAZORPAY_KEY_SECRET` - Razorpay secret key
- `GOOGLE_MAPS_API_KEY` - Google Maps API key

### Optional:
- Custom API base URLs
- Feature flags
- Third-party service keys

## VS Code Launch Configuration

Create `.vscode/launch.json`:

```json
{
  "version": "0.2.0",
  "configurations": [
    {
      "name": "Development",
      "type": "dart",
      "request": "launch",
      "program": "lib/main.dart",
      "args": [
        "--dart-define=ENVIRONMENT=development",
        "--dart-define=RAZORPAY_KEY_ID=rzp_test_YOUR_KEY"
      ]
    },
    {
      "name": "Production",
      "type": "dart",
      "request": "launch",
      "program": "lib/main.dart",
      "args": [
        "--dart-define=ENVIRONMENT=production",
        "--dart-define=RAZORPAY_KEY_ID=rzp_live_YOUR_KEY",
        "--dart-define=RAZORPAY_KEY_SECRET=YOUR_SECRET"
      ]
    }
  ]
}
```

## CI/CD Setup

### GitHub Actions Example:

```yaml
- name: Build APK
  env:
    RAZORPAY_KEY_ID: ${{ secrets.RAZORPAY_KEY_ID }}
    RAZORPAY_KEY_SECRET: ${{ secrets.RAZORPAY_KEY_SECRET }}
  run: |
    flutter build apk \
      --dart-define=ENVIRONMENT=production \
      --dart-define=RAZORPAY_KEY_ID=$RAZORPAY_KEY_ID \
      --dart-define=RAZORPAY_KEY_SECRET=$RAZORPAY_KEY_SECRET
```

## Security Best Practices

1. **Never commit API keys** to version control
2. **Use different keys** for development, staging, and production
3. **Store secrets securely** in CI/CD secret management
4. **Rotate keys regularly** and update configurations
5. **Restrict API key permissions** to minimum required

## Accessing Configuration in Code

```dart
import 'package:customer_app/core/config/app_config.dart';

// Check environment
if (AppConfig.isProduction) {
  // Production-specific logic
}

// Get API keys
final razorpayKey = AppConfig.razorpayKeyId;

// Get base URL
final apiUrl = AppConfig.apiBaseUrl;

// Check feature flags
if (AppConfig.enableCrashlytics) {
  // Initialize Crashlytics
}
```

## Testing

For testing, use test keys:
- Razorpay Test Mode: Keys starting with `rzp_test_`
- Google Maps: Development API keys with restrictions

## Production Checklist

- [ ] All API keys use production values
- [ ] Razorpay uses live keys (rzp_live_)
- [ ] Secrets are stored in secure CI/CD variables
- [ ] Google Maps API key has production restrictions
- [ ] Firebase is configured for production project
- [ ] Error tracking is enabled
- [ ] Performance monitoring is active
