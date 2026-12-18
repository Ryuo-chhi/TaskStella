import 'package:task_stella/model/coin_transaction.dart';
import 'package:task_stella/model/transaction_type.dart';
import 'package:task_stella/model/wallet.dart';

class WalletService {
  Wallet _wallet;

  WalletService({Wallet? initialWallet}) : _wallet = initialWallet ?? Wallet();

  int get balance => _wallet.balance;

  List<CoinTransaction> history() {
    return List.unmodifiable(_wallet.history.reversed);
  }

  void award({
    required int amount,
    required TransactionType type,
    required String sourceId,
    required String reason,
    DateTime? awardedAt,
  }) {
    _validateInputs(amount: amount, sourceId: sourceId, reason: reason);
    final alreadyAwarded = _wallet.history.any(
      (tx) => tx.type == type && tx.sourceId == sourceId,
    );
    if (alreadyAwarded) {
      throw StateError('Reward already claimed for ${type.name} ($sourceId)');
    }
    _applyTransaction(
      CoinTransaction(
        amount: amount,
        type: type,
        sourceId: sourceId,
        reason: reason,
        createdAt: awardedAt,
      ),
    );
  }

  void spend({
    required int amount,
    required String sourceId,
    required String reason,
    DateTime? spentAt,
  }) {
    _validateInputs(amount: amount, sourceId: sourceId, reason: reason);
    if (amount > _wallet.balance) {
      throw StateError('Insufficient coin');
    }
    _applyTransaction(
      CoinTransaction(
        amount: -amount,
        type: TransactionType.purchase,
        sourceId: sourceId,
        reason: reason,
        createdAt: spentAt,
      ),
    );
  }

  // Helper functions
  void _validateInputs({
    required int amount,
    required String sourceId,
    required String reason,
  }) {
    if (amount <= 0) {
      throw ArgumentError.value(
        amount,
        'amount',
        'Amount must be greater than zero',
      );
    }
    if (sourceId.trim().isEmpty) {
      throw ArgumentError.value(
        sourceId,
        'sourceId',
        'Source ID cannot be empty',
      );
    }
    if (reason.trim().isEmpty) {
      throw ArgumentError.value(reason, 'reason', 'Reason cannot be empty');
    }
  }

  void _applyTransaction(CoinTransaction tx) {
    _wallet = _wallet.copyWith(
      balance: _wallet.balance + tx.amount,
      history: [..._wallet.history, tx],
    );
  }
}
