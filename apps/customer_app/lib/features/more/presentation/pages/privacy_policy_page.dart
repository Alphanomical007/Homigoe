import 'package:flutter/material.dart';
import '../../../../shared/theme/design_tokens.dart';

/// Privacy Policy page displaying legal privacy information
class PrivacyPolicyPage extends StatelessWidget {
  static const String routeName = '/privacy-policy';

  const PrivacyPolicyPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: DesignTokens.background,
      appBar: AppBar(
        title: const Text('Privacy Policy'),
        backgroundColor: DesignTokens.surface,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Last Updated: ${DateTime.now().toString().split(' ')[0]}',
              style: DesignTokens.bodySmall.copyWith(
                color: DesignTokens.textDisabled,
                fontStyle: FontStyle.italic,
              ),
            ),
            const SizedBox(height: 24),
            _buildSection(
              'Introduction',
              'Homigoe ("we", "our", or "us") is committed to protecting your privacy. This Privacy Policy explains how we collect, use, disclose, and safeguard your information when you use our mobile application and services.',
            ),
            _buildSection(
              'Information We Collect',
              'We collect information that you provide directly to us, including:\n\n'
                  '• Personal Information: Name, email address, phone number, profile picture\n'
                  '• Location Data: Your current location to connect you with nearby service providers\n'
                  '• Payment Information: Payment card details processed securely through Razorpay\n'
                  '• Usage Data: Information about how you use our app, including bookings and interactions\n'
                  '• Device Information: Device type, operating system, and unique device identifiers\n'
                  '• Communications: Messages sent through our in-app chat system',
            ),
            _buildSection(
              'How We Use Your Information',
              'We use the collected information for:\n\n'
                  '• Providing and maintaining our services\n'
                  '• Processing your bookings and payments\n'
                  '• Connecting you with service providers\n'
                  '• Sending you notifications about your bookings\n'
                  '• Improving our app and user experience\n'
                  '• Preventing fraud and ensuring security\n'
                  '• Complying with legal obligations\n'
                  '• Communicating with you about updates and offers',
            ),
            _buildSection(
              'Information Sharing',
              'We may share your information with:\n\n'
                  '• Service Providers: To facilitate your bookings\n'
                  '• Payment Processors: To process transactions securely\n'
                  '• Analytics Services: To understand app usage patterns\n'
                  '• Legal Authorities: When required by law or to protect rights\n\n'
                  'We do not sell your personal information to third parties.',
            ),
            _buildSection(
              'Location Information',
              'We collect and use your location data to:\n\n'
                  '• Show nearby service providers\n'
                  '• Enable service delivery to your address\n'
                  '• Calculate distances and estimated arrival times\n\n'
                  'You can control location permissions through your device settings. Disabling location services may limit certain features.',
            ),
            _buildSection(
              'Data Security',
              'We implement appropriate security measures to protect your information:\n\n'
                  '• Encrypted data transmission (SSL/TLS)\n'
                  '• Secure authentication with Firebase\n'
                  '• Regular security audits and updates\n'
                  '• Access controls and monitoring\n\n'
                  'However, no method of transmission over the internet is 100% secure.',
            ),
            _buildSection(
              'Data Retention',
              'We retain your information for as long as necessary to:\n\n'
                  '• Provide our services\n'
                  '• Comply with legal obligations\n'
                  '• Resolve disputes and enforce agreements\n\n'
                  'You can request deletion of your account and data at any time.',
            ),
            _buildSection(
              'Your Rights',
              'You have the right to:\n\n'
                  '• Access your personal information\n'
                  '• Correct inaccurate data\n'
                  '• Request deletion of your data\n'
                  '• Opt-out of marketing communications\n'
                  '• Export your data\n'
                  '• Withdraw consent for data processing\n\n'
                  'Contact us to exercise these rights.',
            ),
            _buildSection(
              'Children\'s Privacy',
              'Our services are not intended for children under 18. We do not knowingly collect information from children. If you believe a child has provided us with personal information, please contact us immediately.',
            ),
            _buildSection(
              'Changes to Privacy Policy',
              'We may update this Privacy Policy periodically. We will notify you of significant changes through the app or via email. Continued use of our services after changes constitutes acceptance of the updated policy.',
            ),
            _buildSection(
              'Contact Us',
              'If you have questions about this Privacy Policy or our data practices, contact us at:\n\n'
                  'Email: privacy@homigoe.com\n'
                  'Address: [Your Company Address]\n'
                  'Phone: [Your Contact Number]',
            ),
            const SizedBox(height: 32),
            Center(
              child: Text(
                '© ${DateTime.now().year} Homigoe. All rights reserved.',
                style: DesignTokens.bodySmall.copyWith(
                  color: DesignTokens.textDisabled,
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(String title, String content) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: DesignTokens.titleMedium.copyWith(
              fontWeight: FontWeight.w600,
              color: DesignTokens.primary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            content,
            style: DesignTokens.bodyMedium.copyWith(
              color: DesignTokens.textHigh,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}
