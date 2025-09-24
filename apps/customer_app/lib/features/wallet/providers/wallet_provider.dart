import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/models/wallet_model.dart';
import '../../../data/services/wallet_service.dart';

/// Provider for the WalletService
final walletServiceProvider = Provider<WalletService>((ref) {
  return WalletService();
});

/// Provider for wallet state management
/// 
/// This provider manages the current user's wallet state and provides
/// methods for wallet operations like adding/deducting money
class WalletNotifier extends StateNotifier<AsyncValue<WalletModel?>> {
  final WalletService _walletService;
  final String userId;

  WalletNotifier(this._walletService, this.userId) : super(const AsyncValue.loading()) {
    _loadWallet();
  }

  /// Load the user's wallet
  Future<void> _loadWallet() async {
    try {
      state = const AsyncValue.loading();
      final wallet = await _walletService.getOrCreateWallet(userId);
      state = AsyncValue.data(wallet);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  /// Refresh wallet data
  Future<void> refresh() async {
    await _loadWallet();
  }

  /// Add money to the wallet
  /// 
  /// [amountInCents] - Amount to add in cents
  /// [description] - Description for the transaction
  /// [referenceId] - Optional reference ID
  Future<void> addMoney(
    int amountInCents,
    String description, {
    String? referenceId,
  }) async {
    try {
      final updatedWallet = await _walletService.addMoney(
        userId,
        amountInCents,
        description,
        referenceId: referenceId,
      );
      state = AsyncValue.data(updatedWallet);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
      // Don't update state on error, keep the previous valid state
      await _loadWallet(); // Reload to get fresh data
    }
  }

  /// Deduct money from the wallet
  /// 
  /// [amountInCents] - Amount to deduct in cents
  /// [description] - Description for the transaction
  /// [referenceId] - Optional reference ID
  Future<bool> deductMoney(
    int amountInCents,
    String description, {
    String? referenceId,
  }) async {
    try {
      final updatedWallet = await _walletService.deductMoney(
        userId,
        amountInCents,
        description,
        referenceId: referenceId,
      );
      state = AsyncValue.data(updatedWallet);
      return true;
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
      // Reload to get fresh data after error
      await _loadWallet();
      return false;
    }
  }

  /// Apply wallet balance to a booking
  /// 
  /// [bookingId] - The booking ID
  /// [amountInCents] - Amount to apply in cents
  /// [description] - Description for the transaction
  Future<bool> applyToBooking(
    String bookingId,
    int amountInCents,
    String description,
  ) async {
    return await deductMoney(
      amountInCents,
      description,
      referenceId: bookingId,
    );
  }

  /// Refund money to the wallet
  /// 
  /// [amountInCents] - Amount to refund in cents
  /// [description] - Description for the refund
  /// [referenceId] - Reference to the original transaction
  Future<void> refundMoney(
    int amountInCents,
    String description, {
    String? referenceId,
  }) async {
    try {
      final updatedWallet = await _walletService.refundMoney(
        userId,
        amountInCents,
        description,
        referenceId: referenceId,
      );
      state = AsyncValue.data(updatedWallet);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
      await _loadWallet(); // Reload to get fresh data
    }
  }

  /// Check if user has sufficient balance
  /// 
  /// [amountInCents] - Amount to check in cents
  /// Returns true if sufficient balance exists
  Future<bool> hasSufficientBalance(int amountInCents) async {
    return await _walletService.hasSufficientBalance(userId, amountInCents);
  }
}

/// Provider factory for wallet notifier
/// 
/// Usage: ref.watch(walletNotifierProvider('user123'))
final walletNotifierProvider = StateNotifierProvider.family<WalletNotifier, AsyncValue<WalletModel?>, String>(
  (ref, userId) {
    final walletService = ref.watch(walletServiceProvider);
    return WalletNotifier(walletService, userId);
  },
);

/// Provider for wallet transactions
/// 
/// This provider manages the transaction history for a user's wallet
class WalletTransactionNotifier extends StateNotifier<AsyncValue<List<WalletTransaction>>> {
  final WalletService _walletService;
  final String userId;

  WalletTransactionNotifier(this._walletService, this.userId) : super(const AsyncValue.loading()) {
    _loadTransactions();
  }

  /// Load transaction history
  Future<void> _loadTransactions() async {
    try {
      state = const AsyncValue.loading();
      
      // Listen to transaction stream
      _walletService.getTransactionHistory(userId, limit: 50).listen(
        (transactions) {
          state = AsyncValue.data(transactions);
        },
        onError: (error, stackTrace) {
          state = AsyncValue.error(error, stackTrace);
        },
      );
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  /// Refresh transaction history
  Future<void> refresh() async {
    await _loadTransactions();
  }
}

/// Provider factory for wallet transaction notifier
/// 
/// Usage: ref.watch(walletTransactionNotifierProvider('user123'))
final walletTransactionNotifierProvider = StateNotifierProvider.family<WalletTransactionNotifier, AsyncValue<List<WalletTransaction>>, String>(
  (ref, userId) {
    final walletService = ref.watch(walletServiceProvider);
    return WalletTransactionNotifier(walletService, userId);
  },
);

/// Provider for wallet summary
/// 
/// Combines wallet data with recent transactions
final walletSummaryProvider = FutureProvider.family<Map<String, dynamic>, String>((ref, userId) async {
  final walletService = ref.watch(walletServiceProvider);
  return await walletService.getWalletSummary(userId, transactionLimit: 10);
});

/// Provider for checking sufficient balance
/// 
/// Usage: ref.watch(sufficientBalanceProvider({'userId': 'user123', 'amount': 1000}))
final sufficientBalanceProvider = FutureProvider.family<bool, Map<String, dynamic>>((ref, params) async {
  final userId = params['userId'] as String;
  final amountInCents = params['amount'] as int;
  final walletService = ref.watch(walletServiceProvider);
  
  return await walletService.hasSufficientBalance(userId, amountInCents);
});

/// Provider for wallet stream (real-time updates)
/// 
/// This provider provides real-time wallet updates
final walletStreamProvider = StreamProvider.family<WalletModel?, String>((ref, userId) {
  final walletService = ref.watch(walletServiceProvider);
  return walletService.getWalletStream(userId);
});

/// Provider for transaction history stream (real-time updates)
/// 
/// This provider provides real-time transaction updates
final transactionStreamProvider = StreamProvider.family<List<WalletTransaction>, String>((ref, userId) {
  final walletService = ref.watch(walletServiceProvider);
  return walletService.getTransactionHistory(userId, limit: 50);
});