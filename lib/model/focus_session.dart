import 'package:task_stella/model/session_status.dart';
import 'package:task_stella/model/session_type.dart';
import 'package:uuid/uuid.dart';

const _uuid = Uuid();

class FocusSession {
  final String id;
  final SessionType type;
  final int plannedSeconds;
  final int actualSeconds;
  final SessionStatus status;
  final int coinsAwarded;
  final bool isRewardClaimed;
  final String? targetPlanItemId;
  final String? soundId;
  final DateTime startedAt;
  final DateTime? endedAt;

  // Public constructor: creates a new session with auto-generate ID
  FocusSession({
    this.type = SessionType.focus,
    required this.plannedSeconds,
    this.actualSeconds = 0,
    this.status = SessionStatus.running,
    this.coinsAwarded = 0,
    this.isRewardClaimed = false,
    this.targetPlanItemId,
    this.soundId,
    DateTime? startedAt,
    this.endedAt,
  }) : assert(plannedSeconds > 0, 'Planned seconds must be greater than zero'),
       assert(actualSeconds >= 0, 'Actual seconds cannot be negative'),
       assert(coinsAwarded >= 0, 'Coins awarded cannot be negative'),
       id = _uuid.v4(),
       startedAt = startedAt ?? DateTime.now();

  // Private construct: keeping the original ID on copyWith
  FocusSession._({
    required this.id,
    required this.type,
    required this.plannedSeconds,
    required this.actualSeconds,
    required this.status,
    required this.coinsAwarded,
    required this.isRewardClaimed,
    required this.targetPlanItemId,
    required this.soundId,
    required this.startedAt,
    required this.endedAt,
  });

  bool get isBreak => type != SessionType.focus;
  bool get isEnded =>
      status == SessionStatus.completed || status == SessionStatus.cancelled;

  FocusSession copyWith({
    SessionType? type,
    int? plannedSeconds,
    int? actualSeconds,
    SessionStatus? status,
    int? coinsAwarded,
    bool? isRewardClaimed,
    String? targetPlanItemId,
    String? soundId,
    DateTime? startedAt,
    DateTime? endedAt,
  }) {
    return FocusSession._(
      id: id,
      type: type ?? this.type,
      plannedSeconds: plannedSeconds ?? this.plannedSeconds,
      actualSeconds: actualSeconds ?? this.actualSeconds,
      status: status ?? this.status,
      coinsAwarded: coinsAwarded ?? this.coinsAwarded,
      isRewardClaimed: isRewardClaimed ?? this.isRewardClaimed,
      targetPlanItemId: targetPlanItemId ?? this.targetPlanItemId,
      soundId: soundId ?? this.soundId,
      startedAt: startedAt ?? this.startedAt,
      endedAt: endedAt ?? this.endedAt,
    );
  }
}
