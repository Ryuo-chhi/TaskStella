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
    this.priority = Priority.medium,
    DateTime? createdAt,
    this.startDate,
  }) : createdAt = createdAt ?? DateTime.now() {
    if (title.trim().isEmpty) {
      throw ArgumentError('Title cannot be empty!');
    }
  }

  DateTime? get dueDate;

  bool get isCompleted;

  bool isOverdue([DateTime? now]) {
    final referenceTime = now ?? DateTime.now();
    return dueDate != null && !isCompleted && referenceTime.isAfter(dueDate!);
  }
}
