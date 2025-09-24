import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../models/wallet_model.dart';

/// Service class for managing wallet operations in Firestore
/// 
/// This service handles all wallet-related operations including:
/// - Creating and managing wallets
/// - Processing transactions
/// - Balance management
/// - Transaction history
class WalletService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  
  /// Collection reference for wallets
  CollectionReference<WalletModel> get _walletsCollection =>
      _firestore.collection('wallets').withConverter<WalletModel>(
        fromFirestore: WalletModel.fromFirestore,
        toFirestore: (WalletModel wallet, _) => wallet.toFirestore(),
      );

  /// Get transactions subcollection for a wallet
  CollectionReference<WalletTransaction> _getTransactionsCollection(String walletId) =>
      _walletsCollection
          .doc(walletId)
          .collection('transactions')
          .withConverter<WalletTransaction>(
            fromFirestore: WalletTransaction.fromFirestore,
            toFirestore: (WalletTransaction transaction, _) => transaction.toFirestore(),
          );

  /// Create a new wallet for a user
  /// 
  /// [userId] - The unique identifier for the user
  /// Returns the created wallet
  Future<WalletModel> createWallet(String userId) async {
    final now = DateTime.now();
    final wallet = WalletModel(
      id: userId,
      balance: 0, // Start with zero balance
      createdAt: now,
      updatedAt: now,
      isActive: true,
    );

    await _walletsCollection.doc(userId).set(wallet);
    return wallet;
  }

  /// Get a user's wallet
  /// 
  /// [userId] - The unique identifier for the user
  /// Returns the wallet if it exists, null otherwise
  Future<WalletModel?> getWallet(String userId) async {
    try {
      final doc = await _walletsCollection.doc(userId).get();
      return doc.exists ? doc.data() : null;
    } catch (e) {
      debugPrint('Error fetching wallet: $e');
      return null;
    }
  }

  /// Get or create a user's wallet
  /// 
  /// [userId] - The unique identifier for the user
  /// Returns the existing wallet or creates a new one
  Future<WalletModel> getOrCreateWallet(String userId) async {
    final wallet = await getWallet(userId);
    return wallet ?? await createWallet(userId);
  }

  /// Add money to a user's wallet (credit transaction)
  /// 
  /// [userId] - The unique identifier for the user
  /// [amountInCents] - The amount to add in cents
  /// [description] - Description of the transaction
  /// [referenceId] - Optional reference ID (e.g., payment ID)
  /// [referenceType] - Type of reference (default: 'add_money')
  /// Returns the updated wallet
  Future<WalletModel> addMoney(
    String userId,
    int amountInCents,
    String description, {
    String? referenceId,
    String referenceType = 'add_money',
  }) async {
    return await _processTransaction(
      userId,
      amountInCents,
      'credit',
      description,
      referenceId: referenceId,
      referenceType: referenceType,
    );
  }

  /// Deduct money from a user's wallet (debit transaction)
  /// 
  /// [userId] - The unique identifier for the user
  /// [amountInCents] - The amount to deduct in cents
  /// [description] - Description of the transaction
  /// [referenceId] - Optional reference ID (e.g., booking ID)
  /// [referenceType] - Type of reference (default: 'booking')
  /// Returns the updated wallet
  /// Throws Exception if insufficient balance
  Future<WalletModel> deductMoney(
    String userId,
    int amountInCents,
    String description, {
    String? referenceId,
    String referenceType = 'booking',
  }) async {
    // Check if user has sufficient balance
    final wallet = await getOrCreateWallet(userId);
    if (wallet.balance < amountInCents) {
      throw Exception('Insufficient balance. Available: \$${wallet.balanceInDollars.toStringAsFixed(2)}');
    }

    return await _processTransaction(
      userId,
      amountInCents,
      'debit',
      description,
      referenceId: referenceId,
      referenceType: referenceType,
    );
  }

  /// Process a wallet transaction (internal method)
  /// 
  /// This method handles both credit and debit transactions atomically
  Future<WalletModel> _processTransaction(
    String userId,
    int amountInCents,
    String transactionType,
    String description, {
    String? referenceId,
    String referenceType = 'add_money',
  }) async {
    return await _firestore.runTransaction((transaction) async {
      // Get current wallet state
      final walletRef = _walletsCollection.doc(userId);
      final walletDoc = await transaction.get(walletRef);
      
      WalletModel wallet;
      if (walletDoc.exists) {
        wallet = walletDoc.data()!;
      } else {
        // Create new wallet if it doesn't exist
        final now = DateTime.now();
        wallet = WalletModel(
          id: userId,
          balance: 0,
          createdAt: now,
          updatedAt: now,
          isActive: true,
        );
      }

      // Calculate new balance
      int newBalance;
      if (transactionType == 'credit') {
        newBalance = wallet.balance + amountInCents;
      } else {
        // For debit transactions, check balance again within transaction
        if (wallet.balance < amountInCents) {
          throw Exception('Insufficient balance during transaction processing');
        }
        newBalance = wallet.balance - amountInCents;
      }

      // Update wallet
      final updatedWallet = wallet.copyWith(
        balance: newBalance,
        updatedAt: DateTime.now(),
      );

      // Create transaction record
      final transactionRecord = WalletTransaction(
        id: '', // Will be auto-generated by Firestore
        walletId: userId,
        amount: amountInCents,
        type: transactionType,
        description: description,
        referenceId: referenceId,
        referenceType: referenceType,
        balanceAfter: newBalance,
        createdAt: DateTime.now(),
      );

      // Update wallet document
      transaction.set(walletRef, updatedWallet);

      // Add transaction record
      final transactionRef = _getTransactionsCollection(userId).doc();
      transaction.set(transactionRef, transactionRecord);

      return updatedWallet;
    });
  }

  /// Get wallet transaction history
  /// 
  /// [userId] - The unique identifier for the user
  /// [limit] - Maximum number of transactions to fetch (default: 50)
  /// Returns a stream of transactions ordered by creation date (newest first)
  Stream<List<WalletTransaction>> getTransactionHistory(
    String userId, {
    int limit = 50,
  }) {
    return _getTransactionsCollection(userId)
        .orderBy('createdAt', descending: true)
        .limit(limit)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => doc.data()).toList());
  }

  /// Get wallet balance stream
  /// 
  /// [userId] - The unique identifier for the user
  /// Returns a stream of the wallet model
  Stream<WalletModel?> getWalletStream(String userId) {
    return _walletsCollection
        .doc(userId)
        .snapshots()
        .map((doc) => doc.exists ? doc.data() : null);
  }

  /// Check if user has sufficient balance
  /// 
  /// [userId] - The unique identifier for the user
  /// [amountInCents] - The amount to check in cents
  /// Returns true if sufficient balance exists
  Future<bool> hasSufficientBalance(String userId, int amountInCents) async {
    final wallet = await getWallet(userId);
    return wallet != null && wallet.balance >= amountInCents;
  }

  /// Get wallet summary with recent transactions
  /// 
  /// [userId] - The unique identifier for the user
  /// [transactionLimit] - Number of recent transactions to include
  /// Returns a map with wallet data and recent transactions
  Future<Map<String, dynamic>> getWalletSummary(
    String userId, {
    int transactionLimit = 10,
  }) async {
    final wallet = await getOrCreateWallet(userId);
    final transactions = await _getTransactionsCollection(userId)
        .orderBy('createdAt', descending: true)
        .limit(transactionLimit)
        .get();

    return {
      'wallet': wallet,
      'recentTransactions': transactions.docs.map((doc) => doc.data()).toList(),
      'totalTransactions': await _getTransactionCount(userId),
    };
  }

  /// Get total number of transactions for a wallet
  Future<int> _getTransactionCount(String userId) async {
    final snapshot = await _getTransactionsCollection(userId).count().get();
    return snapshot.count ?? 0;
  }

  /// Refund money to a user's wallet
  /// 
  /// [userId] - The unique identifier for the user
  /// [amountInCents] - The amount to refund in cents
  /// [description] - Description of the refund
  /// [referenceId] - Reference ID for the original transaction
  /// Returns the updated wallet
  Future<WalletModel> refundMoney(
    String userId,
    int amountInCents,
    String description, {
    String? referenceId,
  }) async {
    return await addMoney(
      userId,
      amountInCents,
      description,
      referenceId: referenceId,
      referenceType: 'refund',
    );
  }

  /// Apply wallet balance to a booking
  /// 
  /// This is a convenience method for booking payments
  /// [userId] - The unique identifier for the user
  /// [bookingId] - The booking ID
  /// [amountInCents] - The amount to apply
  /// [description] - Description of the payment
  /// Returns the updated wallet
  Future<WalletModel> applyToBooking(
    String userId,
    String bookingId,
    int amountInCents,
    String description,
  ) async {
    return await deductMoney(
      userId,
      amountInCents,
      description,
      referenceId: bookingId,
      referenceType: 'booking',
    );
  }

  /// Disable a wallet (for account closure, etc.)
  /// 
  /// [userId] - The unique identifier for the user
  /// Returns the updated wallet
  Future<WalletModel> disableWallet(String userId) async {
    final wallet = await getOrCreateWallet(userId);
    final updatedWallet = wallet.copyWith(
      isActive: false,
      updatedAt: DateTime.now(),
    );
    
    await _walletsCollection.doc(userId).set(updatedWallet);
    return updatedWallet;
  }

  /// Enable a wallet
  /// 
  /// [userId] - The unique identifier for the user
  /// Returns the updated wallet
  Future<WalletModel> enableWallet(String userId) async {
    final wallet = await getOrCreateWallet(userId);
    final updatedWallet = wallet.copyWith(
      isActive: true,
      updatedAt: DateTime.now(),
    );
    
    await _walletsCollection.doc(userId).set(updatedWallet);
    return updatedWallet;
  }
}