import 'package:flutter/material.dart';
import '../../../../shared/theme/design_tokens.dart';

/// Terms of Service page displaying legal terms and conditions
class TermsOfServicePage extends StatelessWidget {
  static const String routeName = '/terms-of-service';

  const TermsOfServicePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: DesignTokens.background,
      appBar: AppBar(
        title: const Text('Terms of Service'),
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
              'Agreement to Terms',
              'By accessing and using HOMIGOE, you agree to be bound by these Terms of Service. If you disagree with any part of these terms, you may not use our services.',
            ),
            _buildSection(
              'Service Description',
              'HOMIGOE is a platform that connects customers with local service providers. We facilitate:\n\n'
                  '• Service discovery and browsing\n'
                  '• Booking and scheduling\n'
                  '• Payment processing\n'
                  '• Communication between parties\n'
                  '• Reviews and ratings\n\n'
                  'We are not the service provider and do not perform the services directly.',
            ),
            _buildSection(
              'User Accounts',
              'To use our services, you must:\n\n'
                  '• Be at least 18 years old\n'
                  '• Provide accurate and complete information\n'
                  '• Maintain the security of your account\n'
                  '• Notify us of any unauthorized access\n'
                  '• Accept responsibility for all activities under your account\n\n'
                  'We reserve the right to suspend or terminate accounts that violate these terms.',
            ),
            _buildSection(
              'Bookings and Payments',
              'When you make a booking:\n\n'
                  '• You enter into a direct contract with the service provider\n'
                  '• Prices are set by service providers and displayed in the app\n'
                  '• Payment is processed securely through Razorpay\n'
                  '• Service fees and charges will be clearly shown before confirmation\n'
                  '• Cancellation policies vary by service provider\n'
                  '• Refunds are subject to our refund policy',
            ),
            _buildSection(
              'Cancellations and Refunds',
              'Cancellation terms:\n\n'
                  '• Customers may cancel bookings according to the provider\'s cancellation policy\n'
                  '• Cancellation fees may apply based on timing\n'
                  '• Refunds are processed within 5-7 business days\n'
                  '• No-shows may result in full charges\n'
                  '• Disputes should be reported within 24 hours',
            ),
            _buildSection(
              'User Conduct',
              'You agree NOT to:\n\n'
                  '• Violate any laws or regulations\n'
                  '• Provide false or misleading information\n'
                  '• Impersonate others\n'
                  '• Harass, abuse, or threaten others\n'
                  '• Use the platform for unauthorized commercial purposes\n'
                  '• Attempt to gain unauthorized access to systems\n'
                  '• Interfere with the proper functioning of the app\n'
                  '• Post inappropriate or offensive content',
            ),
            _buildSection(
              'Service Provider Terms',
              'Service providers on our platform:\n\n'
                  '• Are independent contractors, not employees\n'
                  '• Are responsible for their own services and conduct\n'
                  '• Must comply with all applicable licenses and regulations\n'
                  '• Set their own prices and availability\n'
                  '• Are responsible for any damages or issues arising from their services',
            ),
            _buildSection(
              'Platform Fees',
              'HOMIGOE charges platform fees for:\n\n'
                  '• Facilitating connections between customers and providers\n'
                  '• Payment processing\n'
                  '• Platform maintenance and support\n\n'
                  'Fees are clearly disclosed before booking confirmation.',
            ),
            _buildSection(
              'Intellectual Property',
              'All content, features, and functionality on HOMIGOE are owned by us and protected by:\n\n'
                  '• Copyright laws\n'
                  '• Trademark laws\n'
                  '• Other intellectual property rights\n\n'
                  'You may not reproduce, distribute, or create derivative works without permission.',
            ),
            _buildSection(
              'Disclaimer of Warranties',
              'OUR SERVICES ARE PROVIDED "AS IS" WITHOUT WARRANTIES OF ANY KIND:\n\n'
                  '• We do not guarantee uninterrupted or error-free service\n'
                  '• We do not warrant the quality of services provided by third parties\n'
                  '• We do not guarantee specific results or outcomes\n'
                  '• Your use of the platform is at your own risk',
            ),
            _buildSection(
              'Limitation of Liability',
              'To the maximum extent permitted by law:\n\n'
                  '• We are not liable for indirect, incidental, or consequential damages\n'
                  '• Our total liability is limited to the amount you paid in the last 12 months\n'
                  '• We are not responsible for service provider actions or omissions\n'
                  '• We are not liable for third-party content or services',
            ),
            _buildSection(
              'Indemnification',
              'You agree to indemnify and hold harmless HOMIGOE from claims arising from:\n\n'
                  '• Your violation of these Terms\n'
                  '• Your use of the services\n'
                  '• Your violation of any rights of others\n'
                  '• Your conduct on the platform',
            ),
            _buildSection(
              'Dispute Resolution',
              'Disputes will be resolved through:\n\n'
                  '• Good faith negotiation\n'
                  '• Mediation if negotiation fails\n'
                  '• Binding arbitration\n\n'
                  'You waive the right to participate in class action lawsuits.',
            ),
            _buildSection(
              'Governing Law',
              'These Terms are governed by the laws of [Your Jurisdiction], without regard to conflict of law principles.',
            ),
            _buildSection(
              'Changes to Terms',
              'We reserve the right to modify these Terms at any time. We will notify users of significant changes. Continued use after changes constitutes acceptance.',
            ),
            _buildSection(
              'Termination',
              'We may terminate or suspend your access:\n\n'
                  '• For violation of these Terms\n'
                  '• For fraudulent activity\n'
                  '• At our discretion with or without notice\n\n'
                  'Upon termination, your right to use the services ceases immediately.',
            ),
            _buildSection(
              'Contact Information',
              'For questions about these Terms, contact us at:\n\n'
                  'Email: legal@homigoe.com\n'
                  'Address: [Your Company Address]\n'
                  'Phone: [Your Contact Number]',
            ),
            const SizedBox(height: 32),
            Center(
              child: Text(
                '© ${DateTime.now().year} HOMIGOE. All rights reserved.',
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
