import 'package:task_stella/model/assignment_status.dart';
import 'package:task_stella/model/plan_item.dart';
import 'package:task_stella/model/priority.dart';
import 'package:task_stella/model/subtask.dart';
import 'package:task_stella/model/task_status.dart';
import 'package:uuid/uuid.dart';

const _uuid = Uuid();

class Assignment extends PlanItem {
  final String? description;
  final AssignmentStatus status;
  @override
  final DateTime dueDate;
  final List<Subtask> subtasks;
  final String? courseId;

  Assignment({
    required super.title,
    super.priority = Priority.medium,
    super.startDate,
    required this.dueDate,
    this.description,
    this.courseId,
    this.status = AssignmentStatus.upcoming,
    this.subtasks = const [],
  }) : super(id: _uuid.v4());

  Assignment._({
    required super.id,
    required super.title,
    required super.priority,
    required this.status,
    required super.createdAt,
    super.startDate,
    required this.dueDate,
    this.description,
    required this.subtasks,
    this.courseId,
  });

  /// Returns a copy with updated fields while preserving `id` and `createdAt`.
  /// Set `clearStartDate`, `clearDescription`, or `clearCourseId` to `true`
  /// to explicitly reset those nullable fields back to `null`.
  Assignment copyWith({
    String? title,
    Priority? priority,
    AssignmentStatus? status,
    DateTime? startDate,
    bool clearStartDate = false,
    DateTime? dueDate,
    String? description,
    bool clearDescription = false,
    List<Subtask>? subtasks,
    String? courseId,
    bool clearCourseId = false,
  }) {
    return Assignment._(
      id: id,
      title: title ?? this.title,
      priority: priority ?? this.priority,
      status: status ?? this.status,
      createdAt: createdAt,
      startDate: clearStartDate ? null : (startDate ?? this.startDate),
      dueDate: dueDate ?? this.dueDate,
      description: clearDescription ? null : (description ?? this.description),
      subtasks: subtasks ?? this.subtasks,
      courseId: clearCourseId ? null : (courseId ?? this.courseId),
    );
  }

  @override
  bool get isCompleted => status == AssignmentStatus.completed;

  double get progressRatio {
    if (subtasks.isEmpty) {
      return 0.0;
    }
    final completedCount = subtasks.where((s) => s.isCompleted).length;
    return completedCount / subtasks.length;
  }

  bool get areAllSubtasksComplete =>
      subtasks.isNotEmpty && subtasks.every((s) => s.isCompleted);

  AssignmentStatus statusAt(DateTime now) {
    if (status == AssignmentStatus.completed) {
      return AssignmentStatus.completed;
    }

    if (now.isAfter(dueDate)) {
      return AssignmentStatus.overdue;
    }

    if (status == AssignmentStatus.inProgress ||
        subtasks.any((s) => s.status != TaskStatus.todo)) {
      return AssignmentStatus.inProgress;
    }

    return AssignmentStatus.upcoming;
  }
}
