import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/theme/design_tokens.dart';
import '../../../authentication/domain/providers/auth_providers.dart';

class ReusableBagsPage extends ConsumerWidget {
  const ReusableBagsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final providerId = ref.watch(currentProviderIdProvider);

    return Scaffold(
      backgroundColor: DesignTokens.background,
      appBar: AppBar(
        title: const Text('Reusable bags'),
        backgroundColor: DesignTokens.surface,
        scrolledUnderElevation: 0,
      ),
      body: providerId.isEmpty
          ? const Center(child: Text('Please sign in again.'))
          : _ReusableBagsBody(providerId: providerId, theme: theme),
    );
  }
}

class _ReusableBagsBody extends StatelessWidget {
  const _ReusableBagsBody({required this.providerId, required this.theme});

  final String providerId;
  final ThemeData theme;

  DocumentReference<Map<String, dynamic>> get _summaryRef => FirebaseFirestore.instance
      .collection('users')
      .doc(providerId)
      .collection('reusableBags')
      .doc('summary');

  Future<void> _bump({required String field, required int delta}) async {
    await FirebaseFirestore.instance.runTransaction((tx) async {
      final snap = await tx.get(_summaryRef);
      final data = snap.data() ?? <String, dynamic>{};

      int asInt(dynamic v) {
        if (v is int) return v;
        if (v is num) return v.toInt();
        return 0;
      }

      final totalIssued = asInt(data['totalIssued']);
      final returned = asInt(data['returned']);

      final next = <String, dynamic>{
        'totalIssued': totalIssued,
        'returned': returned,
        'updatedAt': FieldValue.serverTimestamp(),
      };

      if (field == 'totalIssued') {
        next['totalIssued'] = totalIssued + delta;
      } else if (field == 'returned') {
        next['returned'] = returned + delta;
      }

      // Guard: never go below 0
      if ((next['totalIssued'] as int) < 0) next['totalIssued'] = 0;
      if ((next['returned'] as int) < 0) next['returned'] = 0;
      if ((next['returned'] as int) > (next['totalIssued'] as int)) {
        next['returned'] = next['totalIssued'];
      }

      tx.set(_summaryRef, next, SetOptions(merge: true));
    });
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: _summaryRef.snapshots(),
      builder: (context, snapshot) {
        final data = snapshot.data?.data() ?? <String, dynamic>{};

        int asInt(dynamic v) {
          if (v is int) return v;
          if (v is num) return v.toInt();
          return 0;
        }

        final totalIssued = asInt(data['totalIssued']);
        final returned = asInt(data['returned']);
        final inHand = (totalIssued - returned).clamp(0, 1 << 30);

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: theme.colorScheme.primaryContainer.withValues(alpha: 0.45),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: theme.colorScheme.outlineVariant.withValues(alpha: 0.35)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Bag tracking',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w900,
                      color: theme.colorScheme.onPrimaryContainer,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'This is stored under users/{uid}/reusableBags/summary (real-time + writable).',
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: theme.colorScheme.onPrimaryContainer.withValues(alpha: 0.85),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            Row(
              children: [
                Expanded(
                  child: _statCard(theme, label: 'Issued', value: '$totalIssued', icon: Icons.shopping_bag_outlined),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _statCard(theme, label: 'Returned', value: '$returned', icon: Icons.assignment_turned_in_outlined),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _statCard(theme, label: 'In hand', value: '$inHand', icon: Icons.inventory_2_outlined),
                ),
              ],
            ),

            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: theme.colorScheme.outlineVariant.withValues(alpha: 0.35)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Quick actions', style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w900)),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      FilledButton.icon(
                        onPressed: () => _bump(field: 'totalIssued', delta: 1),
                        icon: const Icon(Icons.add),
                        label: const Text('Issue +1'),
                      ),
                      FilledButton.icon(
                        onPressed: inHand > 0 ? () => _bump(field: 'returned', delta: 1) : null,
                        icon: const Icon(Icons.keyboard_return_rounded),
                        label: const Text('Return +1'),
                      ),
                      OutlinedButton.icon(
                        onPressed: totalIssued > 0 ? () => _bump(field: 'totalIssued', delta: -1) : null,
                        icon: const Icon(Icons.remove),
                        label: const Text('Undo issue'),
                      ),
                      OutlinedButton.icon(
                        onPressed: returned > 0 ? () => _bump(field: 'returned', delta: -1) : null,
                        icon: const Icon(Icons.remove),
                        label: const Text('Undo return'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _statCard(ThemeData theme, {required String label, required String value, required IconData icon}) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.colorScheme.outlineVariant.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: theme.colorScheme.onSurfaceVariant),
          const SizedBox(height: 8),
          Text(label, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant, fontWeight: FontWeight.w700)),
          const SizedBox(height: 2),
          Text(value, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900)),
        ],
      ),
    );
  }
}
