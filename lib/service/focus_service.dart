import 'package:task_stella/model/focus_session.dart';
import 'package:task_stella/model/session_status.dart';
import 'package:task_stella/model/session_type.dart';
import 'package:task_stella/model/transaction_type.dart';
import 'package:task_stella/service/shop_service.dart';
import 'package:task_stella/service/wallet_service.dart';

class FocusService {
  static const int minRewardSeconds = 300;
  final WalletService _walletService;
  final List<FocusSession> _sessions;
  final ShopService _shopService;

  FocusService({
    required WalletService walletService,
    required ShopService shopService,
    List<FocusSession>? initialSessions,
    // ignore: prefer_initializing_formals
  }) : _walletService = walletService,
       // ignore: prefer_initializing_formals
       _shopService = shopService,
       // Makes a private, editable copy of the initial list so outside changes won't affect this service
       _sessions = List<FocusSession>.from(initialSessions ?? const []);

  List<FocusSession> get sessions => List.unmodifiable(_sessions);

  FocusSession startSession({
    required int plannedMinutes,
    SessionType type = SessionType.focus,
    String? targetPlanItemId,
    String? soundId,
    DateTime? startedAt,
  }) {
    if (plannedMinutes <= 0) {
      throw ArgumentError.value(
        plannedMinutes,
        'plannedMinutes',
        'Planned minutes must be greater than zero',
      );
    }
    final hasActiveSession = _sessions.any((s) => !s.isEnded);
    if (hasActiveSession) {
      throw StateError('Another focus session is already active');
    }
    if (soundId != null && !_shopService.isOwned(itemId: soundId)) {
      throw ArgumentError.value(
        soundId,
        'soundId',
        'Ambient sound must be owned before use',
      );
    }
    final session = FocusSession(
      type: type,
      plannedSeconds: plannedMinutes * 60,
      targetPlanItemId: targetPlanItemId,
      soundId: soundId,
      startedAt: startedAt,
    );
    _sessions.add(session);
    return session;
  }

  FocusSession pause({required String sessionId}) {
    final index = _findIndex(sessionId: sessionId);
    final session = _sessions[index];
    if (session.status != SessionStatus.running) {
      throw StateError('Only a running session can be paused');
    }
    return _replace(
      index: index,
      updated: session.copyWith(status: SessionStatus.paused),
    );
  }

  FocusSession resume({required String sessionId}) {
    final index = _findIndex(sessionId: sessionId);
    final session = _sessions[index];
    if (session.status != SessionStatus.paused) {
      throw StateError('Only a paused session can be resumed');
    }
    return _replace(
      index: index,
      updated: session.copyWith(status: SessionStatus.running),
    );
  }

  FocusSession completeSession({
    required String sessionId,
    required int actualSeconds,
    DateTime? endedAt,
  }) {
    final index = _findIndex(sessionId: sessionId);
    final session = _sessions[index];

    if (session.isEnded) {
      throw StateError('Session has already ended');
    }

    if (actualSeconds <= 0) {
      throw ArgumentError.value(
        actualSeconds,
        'actualSeconds',
        'Actual seconds must be greater than zero',
      );
    }
    return _replace(
      index: index,
      updated: session.copyWith(
        status: SessionStatus.completed,
        actualSeconds: actualSeconds,
        endedAt: endedAt ?? DateTime.now(),
      ),
    );
  }

  FocusSession cancelSession({
    required String sessionId,
    int actualSeconds = 0,
    DateTime? endedAt,
  }) {
    final index = _findIndex(sessionId: sessionId);
    final session = _sessions[index];

    if (session.isEnded) {
      throw StateError('Session has already ended');
    }
    if (actualSeconds < 0) {
      throw ArgumentError.value(
        actualSeconds,
        'actualSeconds',
        'Actual seconds cannot be negative',
      );
    }

    return _replace(
      index: index,
      updated: session.copyWith(
        status: SessionStatus.cancelled,
        actualSeconds: actualSeconds,
        coinsAwarded: 0,
        endedAt: endedAt ?? DateTime.now(),
      ),
    );
  }

  FocusSession claimReward({required String sessionId, DateTime? claimedAt}) {
    final index = _findIndex(sessionId: sessionId);
    final session = _sessions[index];

    if (session.isBreak) {
      throw StateError('Break sessions do not earn rewards');
    }
    if (session.isRewardClaimed) {
      throw StateError('Reward already claimed for this session');
    }
    if (session.status != SessionStatus.completed) {
      throw StateError('Only completed sessions can claim rewards');
    }

    final coins = _calculateCoins(session: session);
    if (coins > 0) {
      _walletService.award(
        amount: coins,
        type: TransactionType.focusReward,
        sourceId: session.id,
        reason: 'Completed focus session',
        awardedAt: claimedAt,
      );
    }
    return _replace(
      index: index,
      updated: session.copyWith(isRewardClaimed: true, coinsAwarded: coins),
    );
  }

  // ----- Helper functions
  int _findIndex({required String sessionId}) {
    final index = _sessions.indexWhere((s) => s.id == sessionId);
    if (index == -1) {
      throw ArgumentError.value(sessionId, 'sessionId', 'Session not found');
    }
    return index;
  }

  FocusSession _replace({required int index, required FocusSession updated}) {
    _sessions[index] = updated;
    return updated;
  }

  int _calculateCoins({required FocusSession session}) {
    if (session.actualSeconds < minRewardSeconds) return 0;
    if (session.actualSeconds >= session.plannedSeconds) {
      return session.actualSeconds ~/ 60; // Full session: 1 coin/min
    }
    return session.actualSeconds ~/ 120; // Finished early: 0.5 coin/min
  }
}
