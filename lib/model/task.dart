import 'package:task_stella/model/plan_item.dart';
import 'package:task_stella/model/task_status.dart';

class Task extends PlanItem {
  final TaskStatus status;
  @override
  final DateTime? dueDate;

  Task({
    required super.id,
    required super.title,
    required super.priority,
    this.status = TaskStatus.todo,
    required super.createdAt,
    super.startDate,
    this.dueDate,
  });

  @override
  bool get isCompleted => status == TaskStatus.done;
}
