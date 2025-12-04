import 'package:cloud_firestore/cloud_firestore.dart';

/// Wallet model representing a user's wallet in the Homigoe platform
/// 
/// This model handles wallet data including:
/// - Current balance
/// - Transaction history
/// - Firestore integration
class WalletModel {
  /// Unique identifier for the wallet (usually the user ID)
  final String id;
  
  /// Current wallet balance in cents (to avoid floating point issues)
  final int balance;
  
  /// Timestamp when the wallet was created
  final DateTime createdAt;
  
  /// Timestamp when the wallet was last updated
  final DateTime updatedAt;
  
  /// Whether the wallet is active
  final bool isActive;

  const WalletModel({
    required this.id,
    required this.balance,
    required this.createdAt,
    required this.updatedAt,
    this.isActive = true,
  });

  /// Creates a WalletModel from a Firestore document snapshot
  factory WalletModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> snapshot,
    SnapshotOptions? options,
  ) {
    final data = snapshot.data();
    if (data == null) {
      throw Exception('Wallet document data is null');
    }

    return WalletModel.fromJson(data, id: snapshot.id);
  }

  /// Creates a WalletModel from JSON data
  factory WalletModel.fromJson(Map<String, dynamic> json, {String? id}) {
    return WalletModel(
      id: id ?? json['id'] ?? '',
      balance: (json['balance'] ?? 0) is int 
          ? json['balance'] 
          : (json['balance'] as num).toInt(),
      createdAt: json['createdAt'] != null 
          ? (json['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
      updatedAt: json['updatedAt'] != null 
          ? (json['updatedAt'] as Timestamp).toDate()
          : DateTime.now(),
      isActive: json['isActive'] ?? true,
    );
  }

  /// Converts the WalletModel to JSON for Firestore storage
  Map<String, dynamic> toJson() {
    return {
      'balance': balance,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
      'isActive': isActive,
    };
  }

  /// Converts the WalletModel to Firestore document format
  Map<String, Object?> toFirestore() {
    return toJson();
  }

  /// Creates a copy of the wallet with updated fields
  WalletModel copyWith({
    String? id,
    int? balance,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isActive,
  }) {
    return WalletModel(
      id: id ?? this.id,
      balance: balance ?? this.balance,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isActive: isActive ?? this.isActive,
    );
  }

  /// Gets the balance in dollars (from cents)
  double get balanceInDollars => balance / 100.0;

  /// Gets a formatted balance string
  String get formattedBalance => '\$${balanceInDollars.toStringAsFixed(2)}';

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is WalletModel &&
        other.id == id &&
        other.balance == balance &&
        other.createdAt == createdAt &&
        other.updatedAt == updatedAt &&
        other.isActive == isActive;
  }

  @override
  int get hashCode {
    return Object.hash(id, balance, createdAt, updatedAt, isActive);
  }

  @override
  String toString() {
    return 'WalletModel(id: $id, balance: $balance, formattedBalance: $formattedBalance)';
  }
}

/// Transaction model representing wallet transactions
class WalletTransaction {
  /// Unique identifier for the transaction
  final String id;
  
  /// Wallet ID this transaction belongs to
  final String walletId;
  
  /// Transaction amount in cents (positive for credit, negative for debit)
  final int amount;
  
  /// Transaction type: 'credit' or 'debit'
  final String type;
  
  /// Description of the transaction
  final String description;
  
  /// Reference ID (e.g., booking ID, payment ID)
  final String? referenceId;
  
  /// Reference type (e.g., 'booking', 'refund', 'add_money')
  final String? referenceType;
  
  /// Balance after this transaction
  final int balanceAfter;
  
  /// Timestamp when the transaction occurred
  final DateTime createdAt;

  const WalletTransaction({
    required this.id,
    required this.walletId,
    required this.amount,
    required this.type,
    required this.description,
    this.referenceId,
    this.referenceType,
    required this.balanceAfter,
    required this.createdAt,
  });

  /// Creates a WalletTransaction from a Firestore document snapshot
  factory WalletTransaction.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> snapshot,
    SnapshotOptions? options,
  ) {
    final data = snapshot.data();
    if (data == null) {
      throw Exception('Transaction document data is null');
    }

    return WalletTransaction.fromJson(data, id: snapshot.id);
  }

  /// Creates a WalletTransaction from JSON data
  factory WalletTransaction.fromJson(Map<String, dynamic> json, {String? id}) {
    return WalletTransaction(
      id: id ?? json['id'] ?? '',
      walletId: json['walletId'] ?? '',
      amount: (json['amount'] ?? 0) is int 
          ? json['amount'] 
          : (json['amount'] as num).toInt(),
      type: json['type'] ?? 'debit',
      description: json['description'] ?? '',
      referenceId: json['referenceId'],
      referenceType: json['referenceType'],
      balanceAfter: (json['balanceAfter'] ?? 0) is int 
          ? json['balanceAfter'] 
          : (json['balanceAfter'] as num).toInt(),
      createdAt: json['createdAt'] != null 
          ? (json['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
    );
  }

  /// Converts the WalletTransaction to JSON for Firestore storage
  Map<String, dynamic> toJson() {
    return {
      'walletId': walletId,
      'amount': amount,
      'type': type,
      'description': description,
      'referenceId': referenceId,
      'referenceType': referenceType,
      'balanceAfter': balanceAfter,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  /// Converts the WalletTransaction to Firestore document format
  Map<String, Object?> toFirestore() {
    return toJson();
  }

  /// Creates a copy of the transaction with updated fields
  WalletTransaction copyWith({
    String? id,
    String? walletId,
    int? amount,
    String? type,
    String? description,
    String? referenceId,
    String? referenceType,
    int? balanceAfter,
    DateTime? createdAt,
  }) {
    return WalletTransaction(
      id: id ?? this.id,
      walletId: walletId ?? this.walletId,
      amount: amount ?? this.amount,
      type: type ?? this.type,
      description: description ?? this.description,
      referenceId: referenceId ?? this.referenceId,
      referenceType: referenceType ?? this.referenceType,
      balanceAfter: balanceAfter ?? this.balanceAfter,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  /// Gets the amount in dollars (from cents)
  double get amountInDollars => amount.abs() / 100.0;

  /// Gets a formatted amount string
  String get formattedAmount {
    final dollars = amountInDollars;
    final sign = type == 'credit' ? '+' : '-';
    return '$sign\$${dollars.toStringAsFixed(2)}';
  }

  /// Gets a formatted amount string with color indicator
  String get displayAmount {
    final dollars = amountInDollars;
    return type == 'credit' 
        ? '+\$${dollars.toStringAsFixed(2)}' 
        : '-\$${dollars.toStringAsFixed(2)}';
  }

  /// Whether this transaction is a credit (positive)
  bool get isCredit => type == 'credit';

  /// Whether this transaction is a debit (negative)
  bool get isDebit => type == 'debit';

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is WalletTransaction &&
        other.id == id &&
        other.walletId == walletId &&
        other.amount == amount &&
        other.type == type &&
        other.description == description &&
        other.referenceId == referenceId &&
        other.referenceType == referenceType &&
        other.balanceAfter == balanceAfter &&
        other.createdAt == createdAt;
  }

  @override
  int get hashCode {
    return Object.hash(
      id,
      walletId,
      amount,
      type,
      description,
      referenceId,
      referenceType,
      balanceAfter,
      createdAt,
    );
  }

  @override
  String toString() {
    return 'WalletTransaction(id: $id, type: $type, amount: $formattedAmount, description: $description)';
  }
}

/// Enum for transaction types
enum TransactionType {
  credit('credit', 'Credit'),
  debit('debit', 'Debit');

  const TransactionType(this.value, this.displayName);
  
  final String value;
  final String displayName;

  static TransactionType fromString(String value) {
    return TransactionType.values.firstWhere(
      (type) => type.value == value,
      orElse: () => TransactionType.debit,
    );
  }
}

/// Enum for reference types
enum ReferenceType {
  booking('booking', 'Booking Payment'),
  refund('refund', 'Refund'),
  addMoney('add_money', 'Add Money'),
  bonus('bonus', 'Bonus'),
  penalty('penalty', 'Penalty');

  const ReferenceType(this.value, this.displayName);
  
  final String value;
  final String displayName;

  static ReferenceType fromString(String value) {
    return ReferenceType.values.firstWhere(
      (type) => type.value == value,
      orElse: () => ReferenceType.addMoney,
    );
  }
}