import 'package:task_stella/model/assignment_status.dart';
import 'package:task_stella/model/plan_item.dart';
import 'package:task_stella/model/priority.dart';
import 'package:task_stella/model/subtask.dart';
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
    this.status = AssignmentStatus.upcoming,
    super.createdAt,
    super.startDate,
    required this.dueDate,
    this.description,
    this.subtasks = const [],
    this.courseId,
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

  Assignment copyWith({
    String? title,
    Priority? priority,
    AssignmentStatus? status,
    DateTime? startDate,
    DateTime? dueDate,
    String? description,
    List<Subtask>? subtasks,
    String? courseId,
  }) {
    return Assignment._(
      id: id,
      title: title ?? this.title,
      priority: priority ?? this.priority,
      status: status ?? this.status,
      createdAt: createdAt,
      startDate: startDate ?? this.startDate,
      dueDate: dueDate ?? this.dueDate,
      description: description ?? this.description,
      subtasks: subtasks ?? this.subtasks,
      courseId: courseId ?? this.courseId,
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

    if (status == AssignmentStatus.inProgress || progressRatio > 0) {
      return AssignmentStatus.inProgress;
    }

    return AssignmentStatus.upcoming;
  }
}
