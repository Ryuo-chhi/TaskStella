import 'package:task_stella/model/coin_transaction.dart';

class Wallet {
  final int balance;
  final List<CoinTransaction> history;

  Wallet({this.balance = 120, List<CoinTransaction> history = const []})
    : assert(balance >= 0, "Balance cannot be negative"),
      history = List.unmodifiable(history);

  Wallet copyWith({int? balance, List<CoinTransaction>? history}) {
    return Wallet(
      balance: balance ?? this.balance,
      history: history ?? this.history,
    );
  }
}
