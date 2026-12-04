import 'package:flutter_test/flutter_test.dart';
import 'package:task_stella/model/session_status.dart';
import 'package:task_stella/model/session_type.dart';
import 'package:task_stella/model/sound_item.dart';
import 'package:task_stella/model/transaction_type.dart';
import 'package:task_stella/service/focus_service.dart';
import 'package:task_stella/service/shop_service.dart';
import 'package:task_stella/service/wallet_service.dart';

void main() {
  late WalletService walletService;
  late ShopService shopService;
  late FocusService focusService;
  late SoundItem ownedSound;
  late SoundItem lockedSound;
  final fixedTime = DateTime(2026, 12, 4, 5, 0);

  setUp(() {
    ownedSound = SoundItem(
      name: 'Soft Raining',
      price: 0,
      assetPath: 'assets/sounds/rain.mp3',
      isStarter: true,
    );
    lockedSound = SoundItem(
      name: 'Ocean Waves',
      price: 120,
      assetPath: 'assets/sounds/ocean.mp3',
    );

    walletService = WalletService();
    shopService = ShopService(
      walletService: walletService,
      catalog: [ownedSound, lockedSound],
    );

    focusService = FocusService(
      walletService: walletService,
      shopService: shopService,
    );
  });

  group('FocusService.startSession', () {
    test('creates a running focus session with owned sound', () {
      final session = focusService.startSession(
        plannedMinutes: 25,
        soundId: ownedSound.id,
        startedAt: fixedTime,
      );

      expect(session.status, SessionStatus.running);
      expect(session.plannedSeconds, 1500);
      expect(session.isRewardClaimed, isFalse);
      expect(session.startedAt, fixedTime);
    });
    test('rejects zero or negative plannedMinutes', () {
      expect(
        () => focusService.startSession(plannedMinutes: 0),
        throwsArgumentError,
      );
      expect(
        () => focusService.startSession(plannedMinutes: -25),
        throwsArgumentError,
      );
    });
    test('rejects unowned sound and concurrent active session', () {
      expect(
        () => focusService.startSession(
          plannedMinutes: 25,
          soundId: lockedSound.id,
        ),
        throwsArgumentError,
      );

      focusService.startSession(plannedMinutes: 45);
      expect(
        () => focusService.startSession(plannedMinutes: 50),
        throwsStateError,
      );
    });
  });

  group('FocusService.pause & resume', () {
    test('transitions running -> paused -> running', () {
      final started = focusService.startSession(plannedMinutes: 25);
      final paused = focusService.pause(sessionId: started.id);
      expect(paused.status, SessionStatus.paused);

      final resumed = focusService.resume(sessionId: started.id);
      expect(resumed.status, SessionStatus.running);
    });
    test('rejects invalid pause or resume transitions', () {
      final started = focusService.startSession(plannedMinutes: 45);
      expect(
        () => focusService.resume(sessionId: started.id),
        throwsStateError,
      );

      focusService.pause(sessionId: started.id);
      expect(() => focusService.pause(sessionId: started.id), throwsStateError);
    });
  });

  group('FocusService.completeSession & claimReward', () {
    test('awards 25 coins for full 25  focus session and locks claim', () {
      final started = focusService.startSession(plannedMinutes: 25);
      final completed = focusService.completeSession(
        sessionId: started.id,
        actualSeconds: 1500,
        endedAt: fixedTime,
      );
      expect(completed.status, SessionStatus.completed);
      expect(completed.isRewardClaimed, isFalse);

      final claimed = focusService.claimReward(
        sessionId: started.id,
        claimedAt: fixedTime,
      );
      expect(claimed.isRewardClaimed, isTrue);
      expect(claimed.coinsAwarded, 25);
      expect(walletService.history().first.type, TransactionType.focusReward);

      // rejected duplicated claim
      expect(
        () => focusService.claimReward(sessionId: started.id),
        throwsStateError,
      );
      expect(walletService.balance, 25);
    });

    test(
      'applies 0.5 coin/min for early finish and 0 coin under 5 minutes',
      () {
        // 9m (540s) -> 4 coins (odd minutes round down)
        final s1 = focusService.startSession(plannedMinutes: 25);
        focusService.completeSession(sessionId: s1.id, actualSeconds: 540);

        final c1 = focusService.claimReward(sessionId: s1.id);
        expect(c1.coinsAwarded, 4);
        expect(walletService.balance, 4);

        // 4m 59s (299s < 300s) -> 0 coins
        final s2 = focusService.startSession(plannedMinutes: 25);
        focusService.completeSession(sessionId: s2.id, actualSeconds: 299);

        final c2 = focusService.claimReward(sessionId: s2.id);
        expect(c2.coinsAwarded, 0);
        expect(walletService.balance, 4);
      },
    );

    test('rejects claiming reward on break or cancelled session', () {
      final breakSession = focusService.startSession(
        plannedMinutes: 5,
        type: SessionType.shortBreak,
      );
      focusService.completeSession(
        sessionId: breakSession.id,
        actualSeconds: 300,
      );
      expect(
        () => focusService.claimReward(sessionId: breakSession.id),
        throwsStateError,
      );

      final cancelledSession = focusService.startSession(plannedMinutes: 25);
      focusService.cancelSession(sessionId: cancelledSession.id);
      expect(
        () => focusService.claimReward(sessionId: cancelledSession.id),
        throwsStateError,
      );
    });
  });

  group('FocusService.cancelSession', () {
    test(
      'cancels from paused with 0 coins and rejects cancelling completed',
      () {
        final s1 = focusService.startSession(plannedMinutes: 25);
        focusService.pause(sessionId: s1.id);

        final cancelled = focusService.cancelSession(sessionId: s1.id);
        expect(cancelled.status, SessionStatus.cancelled);
        expect(cancelled.coinsAwarded, 0);

        final s2 = focusService.startSession(plannedMinutes: 25);
        focusService.completeSession(sessionId: s2.id, actualSeconds: 1500);
        expect(
          () => focusService.cancelSession(sessionId: s2.id),
          throwsStateError,
        );
      },
    );
  });
}
