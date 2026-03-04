import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider_app/shared/theme/design_tokens.dart';

import '../../../authentication/domain/providers/auth_providers.dart';

class ProviderReferralPage extends ConsumerWidget {
  const ProviderReferralPage({super.key});

  void _copyCode(BuildContext context) {
    final providerId = ProviderScope.containerOf(context, listen: false)
        .read(currentProviderIdProvider);
    final code = _referralCodeFor(providerId);
    Clipboard.setData(ClipboardData(text: code));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Referral code copied')),
    );
  }

  void _copyLink(BuildContext context) {
    final providerId = ProviderScope.containerOf(context, listen: false)
        .read(currentProviderIdProvider);
    final link = _referralLinkFor(providerId);
    Clipboard.setData(ClipboardData(text: link));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Referral link copied')),
    );
  }

  void _copyInviteMessage(BuildContext context) {
    final providerId = ProviderScope.containerOf(context, listen: false)
        .read(currentProviderIdProvider);
    final code = _referralCodeFor(providerId);
    final link = _referralLinkFor(providerId);
    final message =
        'Join Homigoe as a provider using my referral code $code. '
        'Sign up here: $link';
    Clipboard.setData(ClipboardData(text: message));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Invite message copied')),
    );
  }

  static String _referralCodeFor(String providerId) {
    if (providerId.isEmpty) return 'HOMIGOE-PRO';
    final short = providerId.length >= 6 ? providerId.substring(0, 6) : providerId;
    return 'HOMIGOE-$short'.toUpperCase();
  }

  static String _referralLinkFor(String providerId) {
    final code = _referralCodeFor(providerId);
    return 'https://homigoe.app/r/${Uri.encodeComponent(code)}';
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> _referralsStream(String providerId) {
    return FirebaseFirestore.instance
        .collection('users')
        .doc(providerId)
        .collection('referrals')
        .orderBy('createdAt', descending: true)
        .limit(50)
        .snapshots();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final providerId = ref.watch(currentProviderIdProvider);
    final referralCode = _referralCodeFor(providerId);
    final referralLink = _referralLinkFor(providerId);
    final statusFilter = ref.watch(_referralStatusFilterProvider);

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
                  value: referralCode,
                  onCopy: () => _copyCode(context),
                ),
                const SizedBox(height: 12),
                _CodeRow(
                  label: 'Referral link',
                  value: referralLink,
                  onCopy: () => _copyLink(context),
                ),
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerRight,
                  child: OutlinedButton.icon(
                    onPressed: () => _copyInviteMessage(context),
                    icon: const Icon(Icons.share_outlined, size: 18),
                    label: const Text('Copy invite text'),
                  ),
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
          const SizedBox(height: 16),
          Text(
            'Referral history',
            style: DesignTokens.titleMedium.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 10),
          if (providerId.isEmpty)
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: DesignTokens.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: DesignTokens.borderSubtle),
              ),
              child: Text(
                'Please sign in again to view referral history.',
                style: DesignTokens.bodyMedium.copyWith(color: DesignTokens.textHigh),
              ),
            )
          else
            StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: _referralsStream(providerId),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: DesignTokens.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: DesignTokens.borderSubtle),
                    ),
                    child: Text(
                      'Failed to load referral history: ${snapshot.error}',
                      style: DesignTokens.bodySmall.copyWith(color: DesignTokens.textHigh),
                    ),
                  );
                }

                if (!snapshot.hasData) {
                  return const LinearProgressIndicator(minHeight: 2);
                }

                final docs = snapshot.data!.docs;
                if (docs.isEmpty) {
                  return Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: DesignTokens.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: DesignTokens.borderSubtle),
                    ),
                    child: Text(
                      'No referrals yet. Share your code to start earning rewards.',
                      style: DesignTokens.bodyMedium.copyWith(color: DesignTokens.textHigh),
                    ),
                  );
                }

                final rewardedCount = docs.where((d) {
                  final status = (d.data()['status'] as String?)?.toLowerCase() ?? '';
                  return status == 'rewarded' || status == 'paid' || status == 'completed';
                }).length;
                final pendingCount = docs.where((d) {
                  final status = (d.data()['status'] as String?)?.toLowerCase() ?? '';
                  return status == 'pending';
                }).length;

                final filteredDocs = docs.where((d) {
                  if (statusFilter == 'all') return true;
                  final status = (d.data()['status'] as String?)?.toLowerCase() ?? '';
                  if (statusFilter == 'rewarded') {
                    return status == 'rewarded' || status == 'paid' || status == 'completed';
                  }
                  return status == statusFilter;
                }).toList(growable: false);

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        _SummaryChip(label: 'Total', value: docs.length.toString()),
                        const SizedBox(width: 8),
                        _SummaryChip(label: 'Rewarded', value: rewardedCount.toString()),
                        const SizedBox(width: 8),
                        _SummaryChip(label: 'Pending', value: pendingCount.toString()),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _FilterChip(
                          label: 'All',
                          selected: statusFilter == 'all',
                          onTap: () => ref.read(_referralStatusFilterProvider.notifier).state = 'all',
                        ),
                        _FilterChip(
                          label: 'Pending',
                          selected: statusFilter == 'pending',
                          onTap: () => ref.read(_referralStatusFilterProvider.notifier).state = 'pending',
                        ),
                        _FilterChip(
                          label: 'Rewarded',
                          selected: statusFilter == 'rewarded',
                          onTap: () => ref.read(_referralStatusFilterProvider.notifier).state = 'rewarded',
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    for (final doc in filteredDocs) ...[
                      _ReferralHistoryTile(data: doc.data()),
                      const SizedBox(height: 10),
                    ],
                  ],
                );
              },
            ),
        ],
      ),
    );
  }
}

final _referralStatusFilterProvider = StateProvider<String>((ref) => 'all');

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
    );
  }
}

class _ReferralHistoryTile extends StatelessWidget {
  const _ReferralHistoryTile({required this.data});

  final Map<String, dynamic> data;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final String name = (data['name'] as String?)?.trim().isNotEmpty == true
        ? (data['name'] as String).trim()
        : 'Referred provider';
    final String status = (data['status'] as String?) ?? 'pending';
    final num reward = (data['rewardAmount'] as num?) ?? 0;
    final dynamic createdAt = data['createdAt'];
    DateTime? when;
    if (createdAt is Timestamp) {
      when = createdAt.toDate();
    }

    final Color badgeBg;
    final Color badgeFg;
    switch (status.toLowerCase()) {
      case 'rewarded':
      case 'paid':
      case 'completed':
        badgeBg = theme.colorScheme.tertiaryContainer;
        badgeFg = theme.colorScheme.onTertiaryContainer;
        break;
      case 'rejected':
      case 'invalid':
        badgeBg = theme.colorScheme.errorContainer;
        badgeFg = theme.colorScheme.onErrorContainer;
        break;
      case 'pending':
      default:
        badgeBg = theme.colorScheme.secondaryContainer;
        badgeFg = theme.colorScheme.onSecondaryContainer;
        break;
    }

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: DesignTokens.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: DesignTokens.borderSubtle),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: badgeBg,
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.person_add_alt_1_rounded, color: badgeFg),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: DesignTokens.titleMedium.copyWith(
                    color: DesignTokens.textHigh,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  when == null
                      ? status.toUpperCase()
                      : '${status.toUpperCase()} · ${when.day}/${when.month}/${when.year}',
                  style: DesignTokens.bodySmall.copyWith(color: DesignTokens.textMuted),
                ),
              ],
            ),
          ),
          if (reward > 0)
            Text(
              '₹${reward.toStringAsFixed(0)}',
              style: DesignTokens.titleMedium.copyWith(
                color: DesignTokens.textHigh,
                fontWeight: FontWeight.w900,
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

class _SummaryChip extends StatelessWidget {
  const _SummaryChip({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: DesignTokens.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: DesignTokens.borderSubtle),
      ),
      child: Text(
        '$label: $value',
        style: DesignTokens.labelSmall.copyWith(
          color: DesignTokens.textHigh,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
