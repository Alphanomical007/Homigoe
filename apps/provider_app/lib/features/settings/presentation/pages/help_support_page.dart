import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher_string.dart';

import '../../../../shared/theme/design_tokens.dart';

class HelpSupportPage extends StatelessWidget {
  const HelpSupportPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: DesignTokens.background,
      appBar: AppBar(
        title: const Text('Help & Support'),
        backgroundColor: DesignTokens.surface,
        scrolledUnderElevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _buildSupportCard(
            context,
            icon: Icons.headset_mic_outlined,
            title: 'Customer Support',
            subtitle: 'Get help with your account or jobs',
            actionLabel: 'Call Support',
            onTap: () async {
              await _callSupport(context, '+91 7001411206');
            },
          ),
          const SizedBox(height: 16),
          _buildSupportCard(
            context,
            icon: Icons.email_outlined,
            title: 'Email Us',
            subtitle: 'Send us your queries or feedback',
            actionLabel: 'Send Email',
            onTap: () async {
              const String email = 'support@homigoe.com';
              final String uri = 'mailto:$email';
               if (await canLaunchUrlString(uri)) {
                await launchUrlString(uri);
              } else {
                 if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Email: $email')),
                  );
                 }
              }
            },
          ),
          const SizedBox(height: 24),
          Text(
            'Frequently Asked Questions',
            style: DesignTokens.titleMedium.copyWith(color: DesignTokens.textHigh),
          ),
          const SizedBox(height: 12),
          _buildFaqItem(
            context,
            question: 'How do I accept a job?',
            answer: 'When a new job request appears in the "Requests" tab, tap "Accept" to assign it to yourself.',
          ),
          _buildFaqItem(
            context,
            question: 'When do I get paid?',
            answer: 'Payments are processed weekly for all completed jobs. You can view your earnings in the Dashboard.',
          ),
          _buildFaqItem(
            context,
            question: 'How do I change my availability?',
            answer: 'Go to "My Shifts" and toggle the switch for the specific day you want to be available or unavailable.',
          ),
        ],
      ),
    );
  }

  Widget _buildSupportCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required String actionLabel,
    required VoidCallback onTap,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: DesignTokens.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: DesignTokens.borderSubtle),
         boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: DesignTokens.primary.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: DesignTokens.primary, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: DesignTokens.titleMedium,
                ),
                Text(
                  subtitle,
                  style: DesignTokens.bodySmall.copyWith(color: DesignTokens.textMuted),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: onTap,
            child: Text(actionLabel),
          ),
        ],
      ),
    );
  }

  Widget _buildFaqItem(BuildContext context, {required String question, required String answer}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: DesignTokens.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: DesignTokens.borderSubtle),
      ),
      child: ExpansionTile(
        title: Text(
          question,
          style: DesignTokens.labelMedium.copyWith(color: DesignTokens.textHigh),
        ),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Text(
              answer,
              style: DesignTokens.bodyMedium.copyWith(color: DesignTokens.textMedium),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _callSupport(BuildContext context, String phoneNumber) async {
    final String uri = 'tel:$phoneNumber';
    final bool launched = await launchUrlString(
      uri,
      mode: LaunchMode.externalApplication,
    );

    if (!launched && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Unable to start call. Support line: $phoneNumber')),
      );
    }
  }
}
