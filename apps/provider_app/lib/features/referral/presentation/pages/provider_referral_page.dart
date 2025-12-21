import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider_app/shared/theme/design_tokens.dart';

class ProviderReferralPage extends StatelessWidget {
  const ProviderReferralPage({super.key});

  static const String _referralCode = 'HOMIGOE-PRO';
  static const String _referralLink = 'https://homigoe.app/r/pro';

  void _copyCode(BuildContext context) {
    Clipboard.setData(const ClipboardData(text: _referralCode));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Referral code copied')),
    );
  }

  void _copyLink(BuildContext context) {
    Clipboard.setData(const ClipboardData(text: _referralLink));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Referral link copied')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Refer & Earn'),
        backgroundColor: DesignTokens.surface,
        scrolledUnderElevation: 0,
      ),
      backgroundColor: DesignTokens.background,
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: DesignTokens.surface,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: DesignTokens.primary.withValues(alpha: 0.12),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.card_giftcard, color: DesignTokens.primary),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Invite other providers to Homigoe and earn rewards when they complete their first job.',
                        style: DesignTokens.bodyMedium.copyWith(color: DesignTokens.textHigh),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _CodeRow(
                  label: 'Referral code',
                  value: _referralCode,
                  onCopy: () => _copyCode(context),
                ),
                const SizedBox(height: 12),
                _CodeRow(
                  label: 'Referral link',
                  value: _referralLink,
                  onCopy: () => _copyLink(context),
                ),
                const SizedBox(height: 16),
                Text(
                  'How it works',
                  style: DesignTokens.titleMedium.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                const _StepRow(text: 'Share your referral code or link with provider friends.'),
                const _StepRow(text: 'They sign up and finish their first job.'),
                const _StepRow(text: 'You both unlock rewards from Homigoe.'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CodeRow extends StatelessWidget {
  const _CodeRow({
    required this.label,
    required this.value,
    required this.onCopy,
  });

  final String label;
  final String value;
  final VoidCallback onCopy;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: DesignTokens.labelSmall.copyWith(color: DesignTokens.textMuted)),
              const SizedBox(height: 4),
              Text(
                value,
                style: DesignTokens.titleLarge.copyWith(fontWeight: FontWeight.bold, letterSpacing: 0.6),
              ),
            ],
          ),
        ),
        TextButton.icon(
          onPressed: onCopy,
          icon: const Icon(Icons.copy, size: 18),
          label: const Text('Copy'),
        ),
      ],
    );
  }
}

class _StepRow extends StatelessWidget {
  const _StepRow({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.check_circle, color: DesignTokens.primary, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: DesignTokens.bodyMedium.copyWith(color: DesignTokens.textHigh),
            ),
          ),
        ],
      ),
    );
  }
}
