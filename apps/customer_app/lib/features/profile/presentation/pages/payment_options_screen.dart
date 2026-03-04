import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:customer_app/shared/theme/design_tokens.dart';
import 'package:customer_app/shared/widgets/cards/modern_card.dart';
import 'package:customer_app/shared/widgets/buttons/primary_button.dart';
import 'package:customer_app/shared/widgets/states/empty_state_card.dart';
import '../controllers/payment_controller.dart';
import '../controllers/profile_controller.dart';
import '../../domain/models/saved_payment_method.dart';

/// Payment Options Screen
/// 
/// Allows users to manage their payment methods:
/// - View saved payment methods
/// - Add new payment methods (Card, UPI, Net Banking, Wallet)
/// - Delete payment methods
/// - Set default payment method
class PaymentOptionsScreen extends ConsumerStatefulWidget {
  const PaymentOptionsScreen({super.key});

  @override
  ConsumerState<PaymentOptionsScreen> createState() => _PaymentOptionsScreenState();
}

class _PaymentOptionsScreenState extends ConsumerState<PaymentOptionsScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String _selectedType = 'all';

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _refreshPaymentMethods() async {
    // ignore: unused_result
    await ref.refresh(paymentMethodsProvider.future);
  }

  SavedPaymentMethod? _findDefaultPaymentMethod(List<SavedPaymentMethod> methods) {
    for (final method in methods) {
      if (method.isDefault) {
        return method;
      }
    }
    return null;
  }

  void _addPaymentMethod() {
    showModalBottomSheet<SavedPaymentMethod>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => const _AddPaymentMethodSheet(),
    ).then((newMethod) async {
      if (newMethod != null) {
        await ref.read(paymentControllerProvider.notifier).addPaymentMethod(newMethod);
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Payment method added'),
              backgroundColor: Colors.green,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      }
    });
  }

  Future<void> _deletePaymentMethod(SavedPaymentMethod method) async {
    await _confirmAndDeletePaymentMethod(method);
  }

  void _setDefaultPaymentMethod(SavedPaymentMethod method) async {
    if (method.isDefault) return;

    await ref.read(paymentControllerProvider.notifier).setDefaultPaymentMethod(method.id);

    // Update profile with preferred payment method
    final profile = ref.read(profileControllerProvider).value;
    if (profile != null) {
      final updatedProfile = profile.copyWith(
        preferredPaymentMethod: method.type,
        updatedAt: DateTime.now(),
      );
      await ref.read(profileControllerProvider.notifier).updateProfile(updatedProfile);
    }

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Default payment method updated'),
          backgroundColor: Colors.blue,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _copyPaymentMethodDetails(SavedPaymentMethod method) async {
    final parts = <String>[
      _paymentTypeLabel(method.type),
      _paymentSecondaryText(method),
    ];

    if (method.type == 'card' && method.last4 != null && method.last4!.isNotEmpty) {
      parts.add('•••• ${method.last4}');
    }
    if (method.holderName != null && method.holderName!.isNotEmpty) {
      parts.add(method.holderName!);
    }
    if (method.details != null && method.details!.isNotEmpty) {
      parts.add(method.details!);
    }

    await Clipboard.setData(ClipboardData(text: parts.where((item) => item.trim().isNotEmpty).join(' • ')));
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Payment method details copied'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  bool _matchesMethodType(SavedPaymentMethod method) {
    if (_selectedType == 'all') return true;
    return method.type.toLowerCase() == _selectedType;
  }

  bool _matchesSearch(SavedPaymentMethod method) {
    if (_searchQuery.trim().isEmpty) return true;
    final query = _searchQuery.trim().toLowerCase();
    final haystack = [
      _paymentTypeLabel(method.type),
      method.type,
      method.last4 ?? '',
      method.holderName ?? '',
      method.details ?? '',
      _paymentSecondaryText(method),
    ].join(' ').toLowerCase();
    return haystack.contains(query);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final paymentMethodsAsync = ref.watch(paymentMethodsProvider);

    return Scaffold(
      backgroundColor: DesignTokens.background,
      appBar: AppBar(
        title: const Text('Payment Options'),
        elevation: 0,
        backgroundColor: Colors.transparent,
      ),
      body: paymentMethodsAsync.when(
        data: (paymentMethods) {
          if (paymentMethods.isEmpty) {
            return _buildEmptyState();
          }

          final defaultMethod = _findDefaultPaymentMethod(paymentMethods);
          final filteredMethods = paymentMethods
              .where((method) => _matchesMethodType(method) && _matchesSearch(method))
              .toList();

          return RefreshIndicator(
            onRefresh: _refreshPaymentMethods,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(
                DesignTokens.spacing20,
                DesignTokens.spacing16,
                DesignTokens.spacing20,
                DesignTokens.spacing32,
              ),
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                const _PaymentSecurityCard(),
                if (defaultMethod != null) ...[
                  const SizedBox(height: DesignTokens.spacing16),
                  _DefaultPaymentMethodCard(
                    method: defaultMethod,
                    totalMethods: paymentMethods.length,
                    onAddAnother: _addPaymentMethod,
                  ),
                ],
                const SizedBox(height: DesignTokens.spacing24),
                Text(
                  'Saved Payment Methods',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: DesignTokens.spacing12),
                TextField(
                  controller: _searchController,
                  textInputAction: TextInputAction.search,
                  decoration: const InputDecoration(
                    hintText: 'Search by type, holder, or last 4 digits',
                    prefixIcon: Icon(Icons.search),
                  ),
                  onChanged: (value) {
                    setState(() {
                      _searchQuery = value;
                    });
                  },
                ),
                const SizedBox(height: DesignTokens.spacing12),
                Wrap(
                  spacing: DesignTokens.spacing8,
                  runSpacing: DesignTokens.spacing8,
                  children: [
                    _buildTypeFilterChip('all', 'All'),
                    _buildTypeFilterChip('card', 'Cards'),
                    _buildTypeFilterChip('upi', 'UPI'),
                    _buildTypeFilterChip('netbanking', 'Net Banking'),
                    _buildTypeFilterChip('wallet', 'Wallets'),
                  ],
                ),
                const SizedBox(height: DesignTokens.spacing12),
                if (filteredMethods.isEmpty)
                  ModernCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'No payment methods match this filter',
                          style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: DesignTokens.spacing8),
                        Text(
                          'Try clearing your search or switching to a different method type.',
                          style: theme.textTheme.bodySmall?.copyWith(color: DesignTokens.textMedium),
                        ),
                        const SizedBox(height: DesignTokens.spacing12),
                        TextButton.icon(
                          onPressed: () {
                            setState(() {
                              _searchController.clear();
                              _searchQuery = '';
                              _selectedType = 'all';
                            });
                          },
                          icon: const Icon(Icons.refresh),
                          label: const Text('Clear filters'),
                        ),
                      ],
                    ),
                  )
                else
                  ...List.generate(filteredMethods.length, (index) {
                    final method = filteredMethods[index];
                    final dismissKey = method.id.isNotEmpty
                        ? ValueKey(method.id)
                        : ValueKey('${method.type}-$index-${method.last4}');

                    return Padding(
                      padding: const EdgeInsets.only(bottom: DesignTokens.spacing12),
                      child: Dismissible(
                        key: dismissKey,
                        direction: DismissDirection.endToStart,
                        background: _buildDismissBackground(Theme.of(context).colorScheme),
                        confirmDismiss: (_) => _confirmAndDeletePaymentMethod(method),
                        child: _PaymentMethodCard(
                          method: method,
                          onSetDefault: () => _setDefaultPaymentMethod(method),
                          onDelete: () => _deletePaymentMethod(method),
                          onCopyDetails: () => _copyPaymentMethodDetails(method),
                        ),
                      ),
                    );
                  }),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => _buildErrorState(error),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addPaymentMethod,
        icon: const Icon(Icons.add),
        label: const Text('Add Payment Method'),
      ),
    );
  }

  Widget _buildEmptyState() {
    return RefreshIndicator(
      onRefresh: _refreshPaymentMethods,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(
          horizontal: DesignTokens.spacing24,
          vertical: DesignTokens.spacing32,
        ),
        children: [
          EmptyStateCard(
            icon: Icons.credit_card_off_outlined,
            title: 'No Payment Methods',
            message:
                'Add a payment method for faster checkout and be ready for instant bookings.',
            actionLabel: 'Add Payment Method',
            onAction: _addPaymentMethod,
          ),
          const SizedBox(height: DesignTokens.spacing24),
          const _PaymentSecurityCard(),
        ],
      ),
    );
  }

  Widget _buildErrorState(Object error) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline, color: colorScheme.error, size: 40),
            const SizedBox(height: 12),
            Text(
              'Unable to load payment methods',
              style: theme.textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              '$error',
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: _refreshPaymentMethods,
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }

  Container _buildDismissBackground(ColorScheme colorScheme) {
    return Container(
      alignment: Alignment.centerRight,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: DesignTokens.error,
        borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: const [
          Icon(Icons.delete, color: Colors.white),
          SizedBox(width: 8),
          Text(
            'Delete',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _buildTypeFilterChip(String value, String label) {
    final selected = _selectedType == value;
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) {
        setState(() {
          _selectedType = value;
        });
      },
    );
  }

  Future<bool> _confirmAndDeletePaymentMethod(SavedPaymentMethod method) async {
    final shouldDelete = await showDialog<bool>(
          context: context,
          builder: (dialogContext) {
            return AlertDialog(
              title: const Text('Delete Payment Method'),
              content: const Text(
                'Are you sure you want to delete this payment method?',
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext, false),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: () => Navigator.pop(dialogContext, true),
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.red,
                  ),
                  child: const Text('Delete'),
                ),
              ],
            );
          },
        ) ??
        false;

    if (!shouldDelete) return false;

    await ref.read(paymentControllerProvider.notifier).deletePaymentMethod(method.id);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Payment method deleted'),
          backgroundColor: Colors.orange,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }

    return true;
  }
}

class _PaymentMethodCard extends StatelessWidget {
  const _PaymentMethodCard({
    required this.method,
    required this.onSetDefault,
    required this.onDelete,
    required this.onCopyDetails,
  });

  final SavedPaymentMethod method;
  final VoidCallback onSetDefault;
  final VoidCallback onDelete;
  final VoidCallback onCopyDetails;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDefault = method.isDefault;
    final type = method.type;
    final typeColor = _paymentTypeColor(type);

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(DesignTokens.radiusLg),
        side: BorderSide(
          color: isDefault ? colorScheme.primary : colorScheme.outlineVariant,
          width: isDefault ? 2 : 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(DesignTokens.spacing16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(DesignTokens.spacing8),
                  decoration: BoxDecoration(
                    color: typeColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(DesignTokens.radiusSm),
                  ),
                  child: Icon(
                    _paymentTypeIcon(type),
                    color: typeColor,
                    size: 24,
                  ),
                ),
                const SizedBox(width: DesignTokens.spacing12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _paymentTypeLabel(type),
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _paymentSecondaryText(method),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                if (isDefault)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: DesignTokens.primary,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      'DEFAULT',
                      style: DesignTokens.label.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                PopupMenuButton<String>(
                  icon: const Icon(Icons.more_vert),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
                  ),
                  onSelected: (value) {
                    switch (value) {
                      case 'default':
                        onSetDefault();
                        break;
                      case 'copy':
                        onCopyDetails();
                        break;
                      case 'delete':
                        onDelete();
                        break;
                    }
                  },
                  itemBuilder: (context) => [
                    if (!isDefault)
                      const PopupMenuItem(
                        value: 'default',
                        child: Row(
                          children: [
                            Icon(Icons.star_outline),
                            SizedBox(width: 12),
                            Text('Set as Default'),
                          ],
                        ),
                      ),
                    const PopupMenuItem(
                      value: 'copy',
                      child: Row(
                        children: [
                          Icon(Icons.copy_outlined),
                          SizedBox(width: 12),
                          Text('Copy Details'),
                        ],
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'delete',
                      child: Row(
                        children: [
                          Icon(Icons.delete_outline, color: DesignTokens.error),
                          SizedBox(width: 12),
                          Text('Delete', style: TextStyle(color: DesignTokens.error)),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: DesignTokens.spacing12),
            if (type == 'card')
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    method.last4 != null ? '**** **** **** ${method.last4}' : '',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      letterSpacing: 2,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Text(
                        method.holderName ?? '',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        'Exp: ${method.expiryMonth}/${method.expiryYear}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ],
              )
            else if (method.details != null || method.holderName != null)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (method.details != null)
                    Text(
                      method.details!,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  if (method.holderName != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      method.holderName!,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class _PaymentSecurityCard extends StatelessWidget {
  const _PaymentSecurityCard();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ModernCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: DesignTokens.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
                ),
                child: const Icon(
                  Icons.lock_outline,
                  color: DesignTokens.primary,
                ),
              ),
              const SizedBox(width: DesignTokens.spacing16),
              Expanded(
                child: Text(
                  'Your payment details are encrypted and stored securely.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: DesignTokens.textMedium,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: DesignTokens.spacing16),
          Wrap(
            spacing: DesignTokens.spacing16,
            runSpacing: DesignTokens.spacing12,
            children: const [
              _SecurityBullet(
                icon: Icons.verified_user_outlined,
                label: 'RBI compliant gateways',
              ),
              _SecurityBullet(
                icon: Icons.shield_outlined,
                label: 'Fraud monitoring',
              ),
              _SecurityBullet(
                icon: Icons.support_agent,
                label: '24/7 concierge support',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DefaultPaymentMethodCard extends StatelessWidget {
  const _DefaultPaymentMethodCard({
    required this.method,
    required this.totalMethods,
    required this.onAddAnother,
  });

  final SavedPaymentMethod method;
  final int totalMethods;
  final VoidCallback onAddAnother;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final typeColor = _paymentTypeColor(method.type);
    final detailText = _buildDetailText(method);
    final holderName = method.holderName;

    return ModernCard(
      margin: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.star_rounded, color: Theme.of(context).colorScheme.primary),
              const SizedBox(width: DesignTokens.spacing8),
              Text(
                'Default payment method',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: DesignTokens.spacing16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: typeColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
                ),
                child: Icon(
                  _paymentTypeIcon(method.type),
                  color: typeColor,
                  size: 28,
                ),
              ),
              const SizedBox(width: DesignTokens.spacing16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _paymentTypeLabel(method.type),
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (detailText.isNotEmpty) ...[
                      const SizedBox(height: DesignTokens.spacing4),
                      Text(
                        detailText,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: DesignTokens.textMedium,
                        ),
                      ),
                    ],
                    if (holderName != null && holderName.isNotEmpty) ...[
                      const SizedBox(height: DesignTokens.spacing4),
                      Text(
                        holderName,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: DesignTokens.textMuted,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: DesignTokens.spacing16),
          Wrap(
            spacing: DesignTokens.spacing8,
            runSpacing: DesignTokens.spacing8,
            children: [
              _DefaultMetaChip(
                icon: Icons.layers_outlined,
                label: '$totalMethods saved method${totalMethods == 1 ? '' : 's'}',
              ),
              const _DefaultMetaChip(
                icon: Icons.lock_outline,
                label: 'Auto-filled at checkout',
              ),
            ],
          ),
          const SizedBox(height: DesignTokens.spacing12),
          Text(
            'Tap any card below to switch your default or add a new method anytime.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: DesignTokens.textMuted,
            ),
          ),
          const SizedBox(height: DesignTokens.spacing12),
          TextButton.icon(
            onPressed: onAddAnother,
            icon: const Icon(Icons.add),
            label: const Text('Add another method'),
          ),
        ],
      ),
    );
  }

  String _buildDetailText(SavedPaymentMethod method) {
    if (method.type == 'card') {
      final buffer = StringBuffer();
      if (method.last4 != null && method.last4!.isNotEmpty) {
        buffer.write('•••• ${method.last4}');
      }
      final expiry = _formatExpiry(method);
      if (expiry != null) {
        if (buffer.isNotEmpty) buffer.write(' · ');
        buffer.write('Exp $expiry');
      }
      return buffer.toString();
    }
    return method.details ?? method.cardBrand ?? method.type.toUpperCase();
  }

  String? _formatExpiry(SavedPaymentMethod method) {
    if (method.expiryMonth == null || method.expiryYear == null) {
      return null;
    }
    final month = method.expiryMonth!.toString().padLeft(2, '0');
    final year = method.expiryYear!.toString().padLeft(2, '0');
    return '$month/$year';
  }
}

class _DefaultMetaChip extends StatelessWidget {
  const _DefaultMetaChip({
    required this.icon,
    required this.label,
  });

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: DesignTokens.spacing12,
        vertical: DesignTokens.spacing8,
      ),
      decoration: BoxDecoration(
        color: DesignTokens.surfaceMuted,
        borderRadius: BorderRadius.circular(DesignTokens.radiusFull),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: DesignTokens.textMedium),
          const SizedBox(width: DesignTokens.spacing8),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: DesignTokens.textMedium,
                ),
          ),
        ],
      ),
    );
  }
}

class _SecurityBullet extends StatelessWidget {
  const _SecurityBullet({
    required this.icon,
    required this.label,
  });

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 18, color: DesignTokens.primary),
        const SizedBox(width: DesignTokens.spacing8),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: DesignTokens.textMuted,
              ),
        ),
      ],
    );
  }
}

String _paymentSecondaryText(SavedPaymentMethod method) {
  switch (method.type) {
    case 'card':
      return method.cardBrand ?? 'Card';
    case 'upi':
      return method.cardBrand ?? 'UPI';
    case 'netbanking':
      return method.cardBrand ?? 'Net Banking';
    case 'wallet':
      return method.cardBrand ?? 'Wallet';
    default:
      return '';
  }
}

Color _paymentTypeColor(String type) {
  switch (type) {
    case 'card':
      return Colors.blue;
    case 'upi':
      return Colors.purple;
    case 'netbanking':
      return Colors.orange;
    case 'wallet':
      return Colors.green;
    default:
      return Colors.grey;
  }
}

IconData _paymentTypeIcon(String type) {
  switch (type) {
    case 'card':
      return Icons.credit_card;
    case 'upi':
      return Icons.qr_code_2;
    case 'netbanking':
      return Icons.account_balance;
    case 'wallet':
      return Icons.account_balance_wallet;
    default:
      return Icons.payment;
  }
}

String _paymentTypeLabel(String type) {
  switch (type) {
    case 'card':
      return 'Credit/Debit Card';
    case 'upi':
      return 'UPI';
    case 'netbanking':
      return 'Net Banking';
    case 'wallet':
      return 'Wallet';
    default:
      return 'Payment Method';
  }
}

class _AddPaymentMethodSheet extends StatefulWidget {
  const _AddPaymentMethodSheet();

  @override
  State<_AddPaymentMethodSheet> createState() => _AddPaymentMethodSheetState();
}

class _AddPaymentMethodSheetState extends State<_AddPaymentMethodSheet> {
  String _selectedType = 'card';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return DraggableScrollableSheet(
      initialChildSize: 0.7,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      expand: false,
      builder: (context, scrollController) {
        return Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Handle
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: colorScheme.onSurfaceVariant.withValues(alpha: 0.4),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Title
              Text(
                'Add Payment Method',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),

              // Payment Type Selection
              Text(
                'Select Type',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _PaymentTypeChip(
                      label: 'Card',
                      icon: Icons.credit_card,
                      isSelected: _selectedType == 'card',
                      onTap: () => setState(() => _selectedType = 'card'),
                    ),
                    const SizedBox(width: 8),
                    _PaymentTypeChip(
                      label: 'UPI',
                      icon: Icons.qr_code_2,
                      isSelected: _selectedType == 'upi',
                      onTap: () => setState(() => _selectedType = 'upi'),
                    ),
                    const SizedBox(width: 8),
                    _PaymentTypeChip(
                      label: 'Net Banking',
                      icon: Icons.account_balance,
                      isSelected: _selectedType == 'netbanking',
                      onTap: () => setState(() => _selectedType = 'netbanking'),
                    ),
                    const SizedBox(width: 8),
                    _PaymentTypeChip(
                      label: 'Wallet',
                      icon: Icons.account_balance_wallet,
                      isSelected: _selectedType == 'wallet',
                      onTap: () => setState(() => _selectedType = 'wallet'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Form based on selected type
              Expanded(
                child: SingleChildScrollView(
                  controller: scrollController,
                  child: _buildForm(),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildForm() {
    switch (_selectedType) {
      case 'card':
        return _CardForm(
          onSubmit: (data) => Navigator.pop(context, data),
        );
      case 'upi':
        return _UpiForm(
          onSubmit: (data) => Navigator.pop(context, data),
        );
      case 'netbanking':
        return _NetBankingForm(
          onSubmit: (data) => Navigator.pop(context, data),
        );
      case 'wallet':
        return _WalletForm(
          onSubmit: (data) => Navigator.pop(context, data),
        );
      default:
        return const SizedBox();
    }
  }
}

class _PaymentTypeChip extends StatelessWidget {
  const _PaymentTypeChip({
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return FilterChip(
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18),
          const SizedBox(width: 8),
          Text(label),
        ],
      ),
      selected: isSelected,
      onSelected: (_) => onTap(),
      showCheckmark: false,
      side: BorderSide(
        color: isSelected ? DesignTokens.primary : DesignTokens.borderSubtle,
      ),
    );
  }
}

class _CardForm extends StatefulWidget {
  const _CardForm({required this.onSubmit});

  final Function(SavedPaymentMethod) onSubmit;

  @override
  State<_CardForm> createState() => _CardFormState();
}

class _CardFormState extends State<_CardForm> {
  final _formKey = GlobalKey<FormState>();
  final _cardNumberController = TextEditingController();
  final _cardHolderController = TextEditingController();
  final _expiryController = TextEditingController();
  final _cvvController = TextEditingController();

  @override
  void dispose() {
    _cardNumberController.dispose();
    _cardHolderController.dispose();
    _expiryController.dispose();
    _cvvController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    final cardNumber = _normalizedCardNumber();
    final last4 = cardNumber.length >= 4
        ? cardNumber.substring(cardNumber.length - 4)
        : cardNumber;

    final expiryParts = _expiryController.text
      .replaceAll(RegExp(r'\s+'), '')
      .split('/');
    final expiryMonth =
        expiryParts.isNotEmpty ? int.tryParse(expiryParts[0]) : null;

    int? expiryYear;
    if (expiryParts.length > 1) {
      final rawYear = int.tryParse(expiryParts[1]);
      if (rawYear != null) {
        expiryYear = rawYear < 100 ? 2000 + rawYear : rawYear;
      }
    }

    final method = SavedPaymentMethod(
      id: '',
      type: 'card',
      last4: last4,
      cardBrand: _detectCardBrand(cardNumber),
      expiryMonth: expiryMonth,
      expiryYear: expiryYear,
      holderName: _cardHolderController.text.trim().toUpperCase(),
      details: '**** **** **** $last4',
      createdAt: DateTime.now(),
    );

    widget.onSubmit(method);
  }

  String _normalizedCardNumber() =>
      _cardNumberController.text.replaceAll(RegExp(r'\D'), '');

  String? _cardNumberValidator(String? value) {
    final digits = value?.replaceAll(RegExp(r'\D'), '') ?? '';
    if (digits.isEmpty) {
      return 'Card number is required';
    }
    if (digits.length < 12 || digits.length > 19) {
      return 'Enter a valid card number';
    }
    if (!_passesLuhn(digits)) {
      return 'Invalid card number';
    }
    return null;
  }

  String? _expiryValidator(String? value) {
    final text = value?.replaceAll(RegExp(r'\s+'), '') ?? '';
    if (text.isEmpty) return 'Required';
    final parts = text.split('/');
    if (parts.length != 2) return 'Use MM/YY';

    final month = int.tryParse(parts[0]);
    final yearPart = int.tryParse(parts[1]);
    if (month == null || month < 1 || month > 12) {
      return 'Invalid month';
    }
    if (yearPart == null) {
      return 'Invalid year';
    }

    final fullYear = yearPart < 100 ? 2000 + yearPart : yearPart;
    if (_isExpired(month, fullYear)) {
      return 'Card expired';
    }
    return null;
  }

  String? _cvvValidator(String? value) {
    final digits = value?.trim() ?? '';
    if (digits.isEmpty) return 'Required';
    if (!RegExp(r'^\d{3,4}$').hasMatch(digits)) {
      return 'Enter a valid CVV';
    }
    return null;
  }

  bool _isExpired(int month, int year) {
    final now = DateTime.now();
    final normalizedNow = DateTime(now.year, now.month);
    final normalizedExpiry = DateTime(year, month);
    return normalizedExpiry.isBefore(normalizedNow);
  }

  bool _passesLuhn(String digits) {
    var sum = 0;
    var shouldDouble = false;
    for (var i = digits.length - 1; i >= 0; i--) {
      var digit = int.parse(digits[i]);
      if (shouldDouble) {
        digit *= 2;
        if (digit > 9) digit -= 9;
      }
      sum += digit;
      shouldDouble = !shouldDouble;
    }
    return sum % 10 == 0;
  }

  String _detectCardBrand(String digits) {
    if (digits.isEmpty) return 'Card';
    if (digits.startsWith('4')) return 'Visa';
    if (RegExp(r'^(5[1-5])').hasMatch(digits)) return 'Mastercard';
    if (RegExp(r'^3[47]').hasMatch(digits)) return 'Amex';
    if (RegExp(r'^6(?:011|5)').hasMatch(digits)) return 'Discover';
    if (RegExp(r'^(35)').hasMatch(digits)) return 'JCB';
    return 'Card';
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        children: [
          TextFormField(
            controller: _cardNumberController,
            decoration: InputDecoration(
              labelText: 'Card Number',
              hintText: '1234 5678 9012 3456',
              prefixIcon: const Icon(Icons.credit_card),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
              ),
              filled: true,
              fillColor: DesignTokens.surfaceMuted,
            ),
            keyboardType: TextInputType.number,
            maxLength: 23,
            inputFormatters: [_CardNumberInputFormatter()],
            validator: _cardNumberValidator,
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _cardHolderController,
            decoration: InputDecoration(
              labelText: 'Card Holder Name',
              hintText: 'As on card',
              prefixIcon: const Icon(Icons.person_outline),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
              ),
              filled: true,
              fillColor: DesignTokens.surfaceMuted,
            ),
            textCapitalization: TextCapitalization.characters,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Card holder name is required';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: _expiryController,
                  decoration: InputDecoration(
                    labelText: 'Expiry',
                    hintText: 'MM/YY',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
                    ),
                    filled: true,
                    fillColor: DesignTokens.surfaceMuted,
                  ),
                  keyboardType: TextInputType.number,
                  maxLength: 5,
                  inputFormatters: [_ExpiryDateInputFormatter()],
                  validator: _expiryValidator,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: TextFormField(
                  controller: _cvvController,
                  decoration: InputDecoration(
                    labelText: 'CVV',
                    hintText: '123',
                    prefixIcon: const Icon(Icons.lock_outline),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
                    ),
                    filled: true,
                    fillColor: DesignTokens.surfaceMuted,
                  ),
                  keyboardType: TextInputType.number,
                  maxLength: 4,
                  obscureText: true,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  validator: _cvvValidator,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          PrimaryButton(
            onPressed: _submit,
            text: 'Add Card',
          ),
        ],
      ),
    );
  }
}

class _CardNumberInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    var digitsOnly = newValue.text.replaceAll(RegExp(r'\D'), '');
    if (digitsOnly.length > 19) {
      digitsOnly = digitsOnly.substring(0, 19);
    }

    final buffer = StringBuffer();
    for (var i = 0; i < digitsOnly.length; i++) {
      buffer.write(digitsOnly[i]);
      if ((i + 1) % 4 == 0 && i + 1 != digitsOnly.length) {
        buffer.write(' ');
      }
    }

    final formatted = buffer.toString();
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}

class _ExpiryDateInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    var digitsOnly = newValue.text.replaceAll(RegExp(r'\D'), '');
    if (digitsOnly.length > 4) {
      digitsOnly = digitsOnly.substring(0, 4);
    }

    final buffer = StringBuffer();
    for (var i = 0; i < digitsOnly.length; i++) {
      if (i == 2) buffer.write('/');
      buffer.write(digitsOnly[i]);
    }

    final formatted = buffer.toString();
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}

class _UpiForm extends StatefulWidget {
  const _UpiForm({required this.onSubmit});

  final Function(SavedPaymentMethod) onSubmit;

  @override
  State<_UpiForm> createState() => _UpiFormState();
}

class _UpiFormState extends State<_UpiForm> {
  final _formKey = GlobalKey<FormState>();
  final _upiIdController = TextEditingController();
  final _nameController = TextEditingController();
  static final _upiPattern = RegExp(r'^[a-z0-9._-]{2,}@[a-z]{2,}$');

  @override
  void dispose() {
    _upiIdController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    final normalizedUpi = _normalizeUpiId(_upiIdController.text);
    final holderName = _nameController.text.trim();
    final last4 = normalizedUpi.length >= 4
        ? normalizedUpi.substring(normalizedUpi.length - 4)
        : normalizedUpi;

    final method = SavedPaymentMethod(
      id: '',
      type: 'upi',
      last4: last4,
      cardBrand: _extractUpiProvider(normalizedUpi),
      holderName: holderName,
      details: normalizedUpi,
      createdAt: DateTime.now(),
    );

    widget.onSubmit(method);
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        children: [
          TextFormField(
            controller: _upiIdController,
            decoration: const InputDecoration(
              labelText: 'UPI ID',
              hintText: 'username@bank',
            ),
            keyboardType: TextInputType.emailAddress,
            textCapitalization: TextCapitalization.none,
            autocorrect: false,
            validator: (value) {
              final normalized = _normalizeUpiId(value ?? '');
              if (normalized.isEmpty) {
                return 'Enter your UPI ID';
              }
              if (!_upiPattern.hasMatch(normalized)) {
                return 'Enter a valid UPI ID';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _nameController,
            decoration: const InputDecoration(labelText: 'Account Holder Name'),
            textCapitalization: TextCapitalization.words,
            validator: (value) => (value?.trim().isEmpty ?? true)
                ? 'Enter the account holder name'
                : null,
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: PrimaryButton(
              onPressed: _submit,
              text: 'Save UPI ID',
              icon: const Icon(Icons.check_circle),
            ),
          ),
        ],
      ),
    );
  }

  String _normalizeUpiId(String value) =>
      value.trim().replaceAll(RegExp(r'\s+'), '').toLowerCase();

  String _extractUpiProvider(String upiId) {
    if (!upiId.contains('@')) return 'UPI';
    return upiId.split('@').last.toUpperCase();
  }
}

class _NetBankingForm extends StatefulWidget {
  const _NetBankingForm({required this.onSubmit});

  final Function(SavedPaymentMethod) onSubmit;

  @override
  State<_NetBankingForm> createState() => _NetBankingFormState();
}

class _NetBankingFormState extends State<_NetBankingForm> {
  final _formKey = GlobalKey<FormState>();
  final _bankNameController = TextEditingController();
  final _accountHolderController = TextEditingController();
  final _accountNumberController = TextEditingController();
  final _ifscController = TextEditingController();
  static final _ifscPattern = RegExp(r'^[A-Z]{4}0[A-Z0-9]{6}$');

  @override
  void dispose() {
    _bankNameController.dispose();
    _accountHolderController.dispose();
    _accountNumberController.dispose();
    _ifscController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    final bankName = _bankNameController.text.trim();
    final holderName = _accountHolderController.text.trim();
    final accountNumber = _sanitizeAccountNumber(_accountNumberController.text);
    final ifsc = _ifscController.text.trim().toUpperCase();
    final last4 = accountNumber.length >= 4
        ? accountNumber.substring(accountNumber.length - 4)
        : accountNumber;

    final method = SavedPaymentMethod(
      id: '',
      type: 'netbanking',
      last4: last4,
      cardBrand: bankName,
      holderName: holderName,
      details: 'A/C ••••$last4 · IFSC $ifsc',
      createdAt: DateTime.now(),
    );

    widget.onSubmit(method);
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        children: [
          TextFormField(
            controller: _bankNameController,
            decoration: const InputDecoration(labelText: 'Bank Name'),
            textCapitalization: TextCapitalization.words,
            validator: (value) => (value?.trim().isEmpty ?? true)
                ? 'Enter the bank name'
                : null,
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _accountHolderController,
            decoration:
                const InputDecoration(labelText: 'Account Holder Name'),
            textCapitalization: TextCapitalization.words,
            validator: (value) => (value?.trim().isEmpty ?? true)
                ? 'Enter the account holder name'
                : null,
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _accountNumberController,
            decoration:
                const InputDecoration(labelText: 'Account Number'),
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            validator: (value) {
              final digits = _sanitizeAccountNumber(value ?? '');
              if (digits.isEmpty) return 'Enter the account number';
              if (digits.length < 9 || digits.length > 18) {
                return 'Account number must be 9-18 digits';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _ifscController,
            decoration: const InputDecoration(labelText: 'IFSC Code'),
            textCapitalization: TextCapitalization.characters,
            autocorrect: false,
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[A-Za-z0-9]')),
            ],
            validator: (value) {
              final trimmed = value?.trim() ?? '';
              if (trimmed.isEmpty) return 'Enter the IFSC code';
              final normalized = trimmed.toUpperCase();
              if (!_ifscPattern.hasMatch(normalized)) {
                return 'Enter a valid IFSC code';
              }
              return null;
            },
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: PrimaryButton(
              onPressed: _submit,
              text: 'Save Net Banking Details',
              icon: const Icon(Icons.check_circle),
            ),
          ),
        ],
      ),
    );
  }

  String _sanitizeAccountNumber(String value) =>
      value.replaceAll(RegExp(r'\D'), '');
}

class _WalletForm extends StatefulWidget {
  const _WalletForm({required this.onSubmit});

  final Function(SavedPaymentMethod) onSubmit;

  @override
  State<_WalletForm> createState() => _WalletFormState();
}

class _WalletFormState extends State<_WalletForm> {
  final _formKey = GlobalKey<FormState>();
  final _walletIdController = TextEditingController();
  final _nameController = TextEditingController();
  final List<String> _providers = const [
    'PhonePe',
    'Google Pay',
    'Paytm',
    'Amazon Pay',
    'Freecharge',
    'Mobikwik',
  ];
  String _selectedProvider = 'PhonePe';
  final _walletPhonePattern = RegExp(r'^\+?\d{10,15}$');

  @override
  void dispose() {
    _walletIdController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    final walletId = _normalizeWalletId(_walletIdController.text);
    final holderName = _nameController.text.trim();
    final last4 = walletId.length >= 4
        ? walletId.substring(walletId.length - 4)
        : walletId;

    final method = SavedPaymentMethod(
      id: '',
      type: 'wallet',
      last4: last4,
      cardBrand: _selectedProvider,
      holderName: holderName,
      details: 'Wallet ID: $walletId',
      createdAt: DateTime.now(),
    );

    widget.onSubmit(method);
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DropdownButtonFormField<String>(
            // ignore: deprecated_member_use
            value: _selectedProvider,
            decoration: const InputDecoration(labelText: 'Wallet Provider'),
            items: _providers
                .map((provider) => DropdownMenuItem(
                      value: provider,
                      child: Text(provider),
                    ))
                .toList(),
            onChanged: (value) {
              if (value == null) return;
              setState(() => _selectedProvider = value);
            },
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _walletIdController,
            decoration: const InputDecoration(
              labelText: 'Wallet Phone/ID',
              hintText: '+91 9876543210',
            ),
            keyboardType: TextInputType.phone,
            autocorrect: false,
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[0-9+@._\-\s]')),
            ],
            validator: (value) {
              final normalized = _normalizeWalletId(value ?? '');
              if (normalized.isEmpty) {
                return 'Enter the wallet phone or ID';
              }
              final isPhone = _walletPhonePattern.hasMatch(normalized);
              final isHandle = normalized.contains('@') && normalized.length >= 6;
              if (!isPhone && !isHandle) {
                return 'Enter a valid phone number or wallet handle';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _nameController,
            decoration: const InputDecoration(labelText: 'Account Holder Name'),
            textCapitalization: TextCapitalization.words,
            validator: (value) => (value?.trim().isEmpty ?? true)
                ? 'Enter the account holder name'
                : null,
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: PrimaryButton(
              onPressed: _submit,
              text: 'Save Wallet',
              icon: const Icon(Icons.check_circle),
            ),
          ),
        ],
      ),
    );
  }

  String _normalizeWalletId(String value) =>
      value.trim().replaceAll(RegExp(r'\s+'), '');
}


