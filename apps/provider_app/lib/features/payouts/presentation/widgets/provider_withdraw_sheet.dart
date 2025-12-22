import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../shared/theme/design_tokens.dart';
import '../../../authentication/domain/providers/auth_providers.dart';
import '../../data/services/provider_payout_service.dart';
import '../../domain/models/payout_account.dart';
import '../providers/payout_providers.dart';

class ProviderWithdrawSheet extends ConsumerStatefulWidget {
  final double availableAmount;
  final DateTime periodStart;
  final DateTime periodEnd;

  const ProviderWithdrawSheet({
    super.key,
    required this.availableAmount,
    required this.periodStart,
    required this.periodEnd,
  });

  @override
  ConsumerState<ProviderWithdrawSheet> createState() =>
      _ProviderWithdrawSheetState();
}

class _ProviderWithdrawSheetState extends ConsumerState<ProviderWithdrawSheet> {
  bool _submitting = false;
  late final TextEditingController _amountController;
  late final TextEditingController _notesController;
  PayoutAccount? _selectedAccount;

  @override
  void initState() {
    super.initState();
    final currency = NumberFormat.currency(symbol: '', decimalDigits: 0);
    _amountController = TextEditingController(text: currency.format(widget.availableAmount).trim());
    _notesController = TextEditingController();
  }

  @override
  void dispose() {
    _amountController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  double? _parseAmount() {
    final raw = _amountController.text.trim().replaceAll(',', '');
    if (raw.isEmpty) return null;
    return double.tryParse(raw);
  }

  String _accountLabel(PayoutAccount account) {
    if (account.type == PayoutAccountType.upi) {
      return account.upiId ?? 'UPI';
    }
    final last4 = (account.accountLast4 ?? '').isNotEmpty
        ? '•••• ${account.accountLast4}'
        : 'Bank account';
    final bank = account.bankName ?? 'Bank';
    return '$bank  $last4';
  }

  Future<void> _pickAccount(List<PayoutAccount> accounts) async {
    final selected = await showModalBottomSheet<PayoutAccount>(
      context: context,
      showDragHandle: true,
      builder: (context) {
        final userId = ref.read(currentProviderIdProvider);
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Choose payout account',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                ),
                const SizedBox(height: 12),
                ...accounts.map((a) {
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: Theme.of(context)
                            .colorScheme
                            .primaryContainer
                            .withValues(alpha: 0.6),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        a.type == PayoutAccountType.upi
                            ? Icons.qr_code_2_rounded
                            : Icons.account_balance_rounded,
                        color: Theme.of(context).colorScheme.onPrimaryContainer,
                      ),
                    ),
                    title: Text(
                      _accountLabel(a),
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Text(
                      [
                        a.type == PayoutAccountType.upi ? 'UPI' : 'Bank transfer',
                        if ((a.accountHolderName ?? '').trim().isNotEmpty) a.accountHolderName!.trim(),
                      ].join(' • '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (a.isDefault)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: Theme.of(context)
                                  .colorScheme
                                  .secondaryContainer,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              'DEFAULT',
                              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                    fontWeight: FontWeight.w900,
                                  ),
                            ),
                          )
                        else
                          TextButton(
                            onPressed: userId.isEmpty
                                ? null
                                : () async {
                                    try {
                                      await ref.read(payoutAccountServiceProvider).setDefault(
                                            userId: userId,
                                            accountId: a.id,
                                          );
                                      if (!context.mounted) return;
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(content: Text('Default payout account updated.')),
                                      );
                                    } catch (e) {
                                      if (!context.mounted) return;
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(content: Text('$e')),
                                      );
                                    }
                                  },
                            child: const Text('Set default'),
                          ),
                      ],
                    ),
                    onTap: () => Navigator.of(context).pop(a),
                  );
                }),
              ],
            ),
          ),
        );
      },
    );

    if (selected != null && mounted) {
      setState(() => _selectedAccount = selected);
    }
  }

  Future<void> _addBankAccount() async {
    PayoutAccountType selectedType = PayoutAccountType.bank;

    final bankController = TextEditingController();
    final holderController = TextEditingController();
    final last4Controller = TextEditingController();
    final ifscController = TextEditingController();
    final upiController = TextEditingController();

    final Map<String, dynamic>? created = await showModalBottomSheet<Map<String, dynamic>>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) {
        final bottomInset = MediaQuery.of(context).viewInsets.bottom;
        return SafeArea(
          child: StatefulBuilder(
            builder: (context, setModalState) {
              return Padding(
                padding: EdgeInsets.fromLTRB(16, 8, 16, 16 + bottomInset),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Add payout account',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      children: [
                        ChoiceChip(
                          label: const Text('Bank'),
                          selected: selectedType == PayoutAccountType.bank,
                          onSelected: (_) => setModalState(() {
                            selectedType = PayoutAccountType.bank;
                          }),
                        ),
                        ChoiceChip(
                          label: const Text('UPI'),
                          selected: selectedType == PayoutAccountType.upi,
                          onSelected: (_) => setModalState(() {
                            selectedType = PayoutAccountType.upi;
                          }),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    if (selectedType == PayoutAccountType.bank) ...[
                      TextField(
                        controller: bankController,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          labelText: 'Bank name',
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: holderController,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          labelText: 'Account holder name',
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: last4Controller,
                        keyboardType: TextInputType.number,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          labelText: 'Account last 4 digits',
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: ifscController,
                        textInputAction: TextInputAction.done,
                        decoration: const InputDecoration(
                          labelText: 'IFSC code',
                        ),
                      ),
                    ] else ...[
                      TextField(
                        controller: upiController,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          labelText: 'UPI ID',
                          hintText: 'name@bank',
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: holderController,
                        textInputAction: TextInputAction.done,
                        decoration: const InputDecoration(
                          labelText: 'Account holder name (optional)',
                        ),
                      ),
                    ],
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: () {
                          if (selectedType == PayoutAccountType.bank) {
                            if (bankController.text.trim().isEmpty ||
                                holderController.text.trim().isEmpty ||
                                last4Controller.text.trim().isEmpty ||
                                ifscController.text.trim().isEmpty) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Please fill all bank details.')),
                              );
                              return;
                            }
                          } else {
                            if (upiController.text.trim().isEmpty) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Please enter a UPI ID.')),
                              );
                              return;
                            }
                          }

                          Navigator.of(context).pop(<String, dynamic>{
                            'type': selectedType,
                            'bankName': bankController.text.trim(),
                            'holderName': holderController.text.trim(),
                            'last4': last4Controller.text.trim(),
                            'ifsc': ifscController.text.trim(),
                            'upiId': upiController.text.trim(),
                          });
                        },
                        child: const Text(
                          'Save account',
                          style: TextStyle(fontWeight: FontWeight.w800),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );

    if (created == null || !mounted) {
      bankController.dispose();
      holderController.dispose();
      last4Controller.dispose();
      ifscController.dispose();
      upiController.dispose();
      return;
    }

    try {
      final userId = ref.read(currentProviderIdProvider);
      final type = created['type'] as PayoutAccountType;
      if (type == PayoutAccountType.upi) {
        await ref.read(payoutAccountServiceProvider).addUpiAccount(
              userId: userId,
              upiId: (created['upiId'] as String?) ?? '',
              accountHolderName: (created['holderName'] as String?)?.trim(),
            );
      } else {
        await ref.read(payoutAccountServiceProvider).addBankAccount(
              userId: userId,
              bankName: (created['bankName'] as String?) ?? '',
              accountHolderName: (created['holderName'] as String?) ?? '',
              accountLast4: (created['last4'] as String?) ?? '',
              ifsc: (created['ifsc'] as String?) ?? '',
            );
      }
    } finally {
      bankController.dispose();
      holderController.dispose();
      last4Controller.dispose();
      ifscController.dispose();
      upiController.dispose();
    }
  }

  Future<void> _submit() async {
    if (_submitting) return;
    setState(() => _submitting = true);

    try {
      final double? amount = _parseAmount();
      if (amount == null || amount <= 0) {
        throw Exception('Enter a valid amount');
      }
      if (amount > widget.availableAmount) {
        throw Exception('Amount exceeds withdrawable balance');
      }

      final providerId = await ref.read(providerPayoutProviderIdProvider.future);
      final ProviderPayoutService service =
          ref.read(providerPayoutServiceProvider);

      final accounts = ref.read(payoutAccountsProvider).valueOrNull ?? const <PayoutAccount>[];
      final PayoutAccount? selected = _selectedAccount ?? (accounts.isNotEmpty ? accounts.first : null);
      if (selected == null) {
        throw Exception('Add a payout account to withdraw');
      }

      await service.requestWeeklyPayout(
        providerId: providerId,
        amount: amount,
        periodStart: widget.periodStart,
        periodEnd: widget.periodEnd,
        payoutAccountId: selected.id,
        payoutAccount: selected.toSnapshotMap(),
        payoutMethod: selected.type == PayoutAccountType.upi ? 'upi' : 'bank_transfer',
        notes: _notesController.text.trim().isEmpty ? null : _notesController.text.trim(),
      );

      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$error')),
      );
    } finally {
      if (mounted) {
        setState(() => _submitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final currency = NumberFormat.currency(symbol: '₹', decimalDigits: 0);
    final accountsAsync = ref.watch(payoutAccountsProvider);

    final accounts = accountsAsync.valueOrNull ?? const <PayoutAccount>[];
    final PayoutAccount? effectiveAccount = _selectedAccount ?? (accounts.isNotEmpty ? accounts.first : null);

    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Material(
      color: theme.colorScheme.surface,
      child: SafeArea(
        child: ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              DesignTokens.spacing16,
              DesignTokens.spacing16,
              DesignTokens.spacing16,
              DesignTokens.spacing24 + bottomInset,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
            Text(
              'Withdraw weekly earnings',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'You can request one payout per week. Admin will approve and process it.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: theme.colorScheme.outlineVariant.withValues(alpha: 0.5),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Withdrawable amount',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    currency.format(widget.availableAmount),
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${DateFormat('MMM d').format(widget.periodStart)} – ${DateFormat('MMM d').format(widget.periodEnd)}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: theme.colorScheme.outlineVariant.withValues(alpha: 0.4),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Payout account',
                          style: theme.textTheme.labelMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: _addBankAccount,
                        child: const Text('Add'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  if (accountsAsync.isLoading)
                    const LinearProgressIndicator(minHeight: 2)
                  else if (effectiveAccount == null)
                    Text(
                      'No payout account added yet.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    )
                  else
                    InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: accounts.isEmpty ? null : () => _pickAccount(accounts),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        child: Row(
                          children: [
                            Container(
                              width: 42,
                              height: 42,
                              decoration: BoxDecoration(
                                color: theme.colorScheme.tertiaryContainer,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                effectiveAccount.type == PayoutAccountType.upi
                                    ? Icons.qr_code_2_rounded
                                    : Icons.account_balance_rounded,
                                color: theme.colorScheme.onTertiaryContainer,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    _accountLabel(effectiveAccount),
                                    style: theme.textTheme.titleSmall?.copyWith(
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  if ((effectiveAccount.accountHolderName ?? '').isNotEmpty)
                                    Text(
                                      effectiveAccount.accountHolderName!,
                                      style: theme.textTheme.bodySmall?.copyWith(
                                        color: theme.colorScheme.onSurfaceVariant,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            const Icon(Icons.expand_more_rounded),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _amountController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Withdraw amount',
                prefixText: '₹ ',
                helperText: 'Max ${currency.format(widget.availableAmount)}',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _notesController,
              maxLines: 2,
              decoration: InputDecoration(
                labelText: 'Notes (optional)',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: widget.availableAmount <= 0 ? null : _submit,
                child: _submitting
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text(
                        'Request payout',
                        style: TextStyle(fontWeight: FontWeight.w800),
                      ),
              ),
            ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
