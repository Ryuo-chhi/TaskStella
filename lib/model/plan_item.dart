import 'package:task_stella/model/priority.dart';

abstract class PlanItem {
  final String id;
  final String title;
  final Priority priority;
  final DateTime createdAt;
  final DateTime? startDate;

  PlanItem({
    required this.id,
    required this.title,
    required this.priority,
    required this.createdAt,
    this.startDate,
  }) {
    if (title.trim().isEmpty) {
      throw ArgumentError('Title cannot be empty');
    }
  }

  DateTime? get dueDate;

  bool get isCompleted;
  bool get isOverdue =>
      dueDate != null && !isCompleted && DateTime.now().isAfter(dueDate!);
}
