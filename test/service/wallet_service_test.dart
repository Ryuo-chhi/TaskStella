import 'package:flutter_test/flutter_test.dart';
import 'package:task_stella/model/transaction_type.dart';
import 'package:task_stella/model/wallet.dart';
import 'package:task_stella/service/wallet_service.dart';

void main() {
  late WalletService walletService;
  final fixedNow = DateTime(2026, 12, 1, 15, 0);

  //
  setUp(() {
    walletService = WalletService();
  });

  group('WalletService.award', () {
    test('increases balance and records positive transaction', () {
      walletService.award(
        amount: 25,
        type: TransactionType.focusReward,
        sourceId: 'session-1',
        reason: 'Completed 25min focus session',
        awardedAt: fixedNow,
      );

      expect(walletService.balance, 25);
      expect(walletService.history().length, 1);

      final tx = walletService.history().first;
      expect(tx.amount, 25);
      expect(tx.type, TransactionType.focusReward);
      expect(tx.sourceId, 'session-1');
      expect(tx.createdAt, fixedNow);
    });

    test('rejects duplicated reward for same type and sourceId', () {
      walletService.award(
        amount: 25,
        type: TransactionType.focusReward,
        sourceId: 'session-1',
        reason: 'First claim',
      );

      expect(
        () => walletService.award(
          amount: 25,
          type: TransactionType.focusReward,
          sourceId: 'session-1',
          reason: 'Duplicate claim',
        ),
        throwsStateError,
      );
      expect(walletService.balance, 25);
      expect(walletService.history().length, 1);
    });

    test('rejects zero or negative amount', () {
      expect(
        () => walletService.award(
          amount: 0,
          type: TransactionType.focusReward,
          sourceId: 'session-2',
          reason: 'Invalid',
        ),
        throwsArgumentError,
      );
      expect(walletService.balance, 0);
    });
  });

  group('WalletService.spend', () {
    test('spending exactly the whole balance leaves 0', () {
      walletService = WalletService(initialWallet: Wallet(balance: 50));

      walletService.spend(
        amount: 50,
        sourceId: 'theme-night',
        reason: 'Bought Night Theme',
        spentAt: fixedNow,
      );

      expect(walletService.balance, 0);
      expect(walletService.history().first.amount, -50);
      expect(walletService.history().first.type, TransactionType.purchase);
    });

    test('rejects spending insufficient balance', () {
      walletService = WalletService(initialWallet: Wallet(balance: 30));

      expect(
        () => walletService.spend(
          amount: 50,
          sourceId: 'theme-night',
          reason: 'Insufficient balance',
        ),
        throwsStateError,
      );
      expect(walletService.balance, 30);
      expect(walletService.history(), isEmpty);
    });
  });

  group('history audit logs coin transaction', () {
    test('returns transaction newest first and is unmodifiable', () {
      walletService.award(
        amount: 25,
        type: TransactionType.focusReward,
        sourceId: 'session-1',
        reason: 'Completed focus mode',
        awardedAt: fixedNow,
      );
      walletService.spend(
        amount: 10,
        sourceId: 'sound-rain',
        reason: 'Bought Raining Sound',
        spentAt: fixedNow.add(const Duration(minutes: 5)),
      );

      final items = walletService.history();
      expect(items.map((tx) => tx.sourceId).toList(), [
        'sound-rain',
        'session-1',
      ]);
      expect(() => items.clear(), throwsUnsupportedError);
    });
  });
}
