import 'package:task_stella/model/transaction_type.dart';
import 'package:uuid/uuid.dart';

const _uuid = Uuid();

class CoinTransaction {
  final String id;
  final int amount;
  final TransactionType type;
  final String sourceId;
  final String reason;
  final DateTime createdAt;

  // Public constructor: creates a new transaction
  CoinTransaction({
    required this.amount,
    required this.type,
    required this.sourceId,
    required this.reason,
    DateTime? createdAt,
  }) : assert(amount != 0, 'Amount cannot be zero'),
       assert(sourceId.trim().isNotEmpty, 'Source ID cannot be empty'),
       assert(reason.trim().isNotEmpty, 'Reason cannot be empty'),
       id = _uuid.v4(),
       createdAt = createdAt ?? DateTime.now();

  // Private constructor: preserves an existing ID
  CoinTransaction._({
    required this.id,
    required this.amount,
    required this.type,
    required this.sourceId,
    required this.reason,
    required this.createdAt,
  });

  // Create a copy while keeping the original ID
  CoinTransaction copyWith({
    int? amount,
    TransactionType? type,
    String? sourceId,
    String? reason,
    DateTime? createdAt,
  }) {
    return CoinTransaction._(
      id: id,
      amount: amount ?? this.amount,
      type: type ?? this.type,
      sourceId: sourceId ?? this.sourceId,
      reason: reason ?? this.reason,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
