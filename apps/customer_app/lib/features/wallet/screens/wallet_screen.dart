import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../shared/theme/app_text_styles.dart';
import '../../../shared/widgets/primary_button.dart';
import '../providers/wallet_provider.dart';
import '../widgets/wallet_balance_card.dart';
import '../widgets/transaction_list_item.dart';
import '../widgets/add_money_sheet.dart';

/// Wallet screen for customer app
/// 
/// Features:
/// - Display current wallet balance prominently
/// - Show transaction history
/// - Add money functionality
/// - Real-time balance updates
class WalletScreen extends ConsumerStatefulWidget {
  final String userId;

  const WalletScreen({
    super.key,
    required this.userId,
  });

  @override
  ConsumerState<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends ConsumerState<WalletScreen> {
  @override
  Widget build(BuildContext context) {
    final walletAsync = ref.watch(walletStreamProvider(widget.userId));
    final transactionsAsync = ref.watch(transactionStreamProvider(widget.userId));

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          'My Wallet',
          style: AppTextStyles.h5.copyWith(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
        backgroundColor: AppColors.surface,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: AppColors.primary),
            onPressed: () {
              ref.invalidate(walletStreamProvider(widget.userId));
              ref.invalidate(transactionStreamProvider(widget.userId));
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: () async {
          ref.invalidate(walletStreamProvider(widget.userId));
          ref.invalidate(transactionStreamProvider(widget.userId));
        },
        child: CustomScrollView(
          slivers: [
            // Wallet Balance Section
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Balance Card
                    walletAsync.when(
                      data: (wallet) => WalletBalanceCard(
                        balance: wallet?.formattedBalance ?? '\$0.00',
                        onAddMoney: () => _showAddMoneySheet(context),
                      ),
                      loading: () => const _LoadingBalanceCard(),
                      error: (error, stack) => _ErrorBalanceCard(
                        error: error.toString(),
                        onRetry: () {
                          ref.invalidate(walletStreamProvider(widget.userId));
                        },
                      ),
                    ),
                    
                    const SizedBox(height: 32),
                    
                    // Transactions Header
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Recent Transactions',
                          style: AppTextStyles.h6.copyWith(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            // Navigate to full transaction history
                            _showAllTransactions(context);
                          },
                          child: Text(
                            'View All',
                            style: AppTextStyles.labelMedium.copyWith(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
            
            // Transactions List
            transactionsAsync.when(
              data: (transactions) => transactions.isEmpty
                  ? const SliverToBoxAdapter(
                      child: _EmptyTransactionsView(),
                    )
                  : SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          final transaction = transactions[index];
                          return Padding(
                            padding: EdgeInsets.fromLTRB(
                              20,
                              index == 0 ? 0 : 4,
                              20,
                              index == transactions.length - 1 ? 20 : 4,
                            ),
                            child: TransactionListItem(
                              transaction: transaction,
                            ),
                          );
                        },
                        childCount: transactions.length > 10 ? 10 : transactions.length,
                      ),
                    ),
              loading: () => const SliverToBoxAdapter(
                child: _LoadingTransactionsList(),
              ),
              error: (error, stack) => SliverToBoxAdapter(
                child: _ErrorTransactionsView(
                  error: error.toString(),
                  onRetry: () {
                    ref.invalidate(transactionStreamProvider(widget.userId));
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Show add money bottom sheet
  void _showAddMoneySheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const AddMoneySheet(),
    );
  }

  /// Show all transactions screen
  void _showAllTransactions(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => _AllTransactionsScreen(userId: widget.userId),
      ),
    );
  }
}

/// Loading state for balance card
class _LoadingBalanceCard extends StatelessWidget {
  const _LoadingBalanceCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 160,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.primary, AppColors.primaryDark],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.3),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: const Center(
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(AppColors.white),
        ),
      ),
    );
  }
}

/// Error state for balance card
class _ErrorBalanceCard extends StatelessWidget {
  final String error;
  final VoidCallback onRetry;

  const _ErrorBalanceCard({
    required this.error,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 160,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.error.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.error.withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.error_outline,
            color: AppColors.error,
            size: 32,
          ),
          const SizedBox(height: 8),
          Text(
            'Failed to load balance',
            style: AppTextStyles.labelMedium.copyWith(
              color: AppColors.error,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Tap to retry',
            style: AppTextStyles.bodySmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

/// Loading state for transactions list
class _LoadingTransactionsList extends StatelessWidget {
  const _LoadingTransactionsList();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: List.generate(5, (index) => 
          Container(
            height: 72,
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: AppColors.greyLight,
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ),
    );
  }
}

/// Empty state for transactions
class _EmptyTransactionsView extends StatelessWidget {
  const _EmptyTransactionsView();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(40),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.receipt_long_outlined,
              color: AppColors.primary,
              size: 40,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'No Transactions Yet',
            style: AppTextStyles.h6.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Your transaction history will appear here\nonce you start using your wallet.',
            style: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

/// Error state for transactions list
class _ErrorTransactionsView extends StatelessWidget {
  final String error;
  final VoidCallback onRetry;

  const _ErrorTransactionsView({
    required this.error,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: AppColors.error.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.error_outline,
              color: AppColors.error,
              size: 30,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Failed to load transactions',
            style: AppTextStyles.labelMedium.copyWith(
              color: AppColors.error,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          SecondaryButton(
            title: 'Retry',
            onPressed: onRetry,
            width: 120,
            height: 40,
          ),
        ],
      ),
    );
  }
}

/// Full transactions screen
class _AllTransactionsScreen extends ConsumerWidget {
  final String userId;

  const _AllTransactionsScreen({required this.userId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final transactionsAsync = ref.watch(transactionStreamProvider(userId));

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          'All Transactions',
          style: AppTextStyles.h5.copyWith(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
        backgroundColor: AppColors.surface,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: transactionsAsync.when(
        data: (transactions) => transactions.isEmpty
            ? const Center(child: _EmptyTransactionsView())
            : ListView.separated(
                padding: const EdgeInsets.all(20),
                itemCount: transactions.length,
                separatorBuilder: (context, index) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final transaction = transactions[index];
                  return TransactionListItem(transaction: transaction);
                },
              ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(
          child: _ErrorTransactionsView(
            error: error.toString(),
            onRetry: () {
              ref.invalidate(transactionStreamProvider(userId));
            },
          ),
        ),
      ),
    );
  }
}