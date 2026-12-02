import 'package:task_stella/model/assignment_status.dart';
import 'package:task_stella/model/plan_item.dart';
import 'package:task_stella/model/subtask.dart';

class Assignment extends PlanItem {
  final String description;
  final AssignmentStatus status;
  final List<SubTask> subTasks = [];

  @override
  final DateTime? dueDate;

  Assignment({
    required super.id,
    required super.title,
    required super.priority,
    this.status = AssignmentStatus.upcoming,
    required super.createdAt,
    super.startDate,
    this.dueDate,
    required this.description,
  });

  @override
  bool get isCompleted => status == AssignmentStatus.completed;

  double get progressRatio => 0;

  AssignmentStatus statusAt(DateTime now) {
    if (status == AssignmentStatus.completed) {
      return AssignmentStatus.completed;
    }

    if (dueDate != null && now.isAfter(dueDate!)) {
      return AssignmentStatus.overdue;
    }

    if (status == AssignmentStatus.inProgress || progressRatio > 0) {
      return AssignmentStatus.inProgress;
    }

    return AssignmentStatus.upcoming;
  }
}
