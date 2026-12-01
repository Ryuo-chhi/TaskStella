import 'package:task_stella/model/priority.dart';
import 'package:task_stella/model/task_status.dart';

abstract class PlanItem {
  final String id;
  final String title;
  final Priority priority;
  final TaskStatus status;
  final DateTime createdAt;
  final DateTime? startDate;

  PlanItem({
    required this.id,
    required this.title,
    required this.priority,
    required this.status,
    required this.createdAt,
    this.startDate,
  }) {
    if (title.trim().isEmpty) {
      throw ArgumentError('Title cannot be empty');
    }
  }

  DateTime? get dueDate;

  bool get isCompleted => status == TaskStatus.done;
  bool get isOverdue =>
      dueDate != null && !isCompleted && DateTime.now().isAfter(dueDate!);
}
