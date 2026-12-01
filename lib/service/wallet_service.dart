import 'package:task_stella/model/coin_transaction.dart';
import 'package:task_stella/model/transaction_type.dart';
import 'package:task_stella/model/wallet.dart';

class WalletService {
  Wallet _wallet;

  WalletService({Wallet? initialWallet}) : _wallet = initialWallet ?? Wallet();

  int get balance => _wallet.balance;

  List<CoinTransaction> get history =>
      List.unmodifiable(_wallet.history.reversed);

  void award({
    required int amount,
    required TransactionType type,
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
  }
}
