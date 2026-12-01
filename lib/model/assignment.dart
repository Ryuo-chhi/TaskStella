import 'package:task_stella/model/assignment_status.dart';
import 'package:task_stella/model/plan_item.dart';

class Assignment extends PlanItem {
  final AssignmentStatus status;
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
  });

  @override
  bool get isCompleted => status == AssignmentStatus.completed;
}
