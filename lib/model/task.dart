import 'package:task_stella/model/plan_item.dart';
import 'package:task_stella/model/priority.dart';
import 'package:task_stella/model/task_status.dart';
import 'package:uuid/uuid.dart';

const _uuid = Uuid();

class Task extends PlanItem {
  final TaskStatus status;
  @override
  final DateTime? dueDate;
  final DateTime? completedAt;

  Task({
    required super.title,
    super.priority = Priority.medium,
    super.startDate,
    this.dueDate,
    this.status = TaskStatus.todo,
  }) : completedAt = status == TaskStatus.done ? DateTime.now() : null,
       super(id: _uuid.v4());

  Task._({
    required super.id,
    required super.title,
    required super.priority,
    required this.status,
    required super.createdAt,
    super.startDate,
    this.dueDate,
    this.completedAt,
  });

  /// Returns a copy with updated fields while preserving `id` and `createdAt`.
  /// Set `clearStartDate`, `clearDueDate`, or `clearCompletedAt` to `true`
  /// to explicitly reset those nullable fields back to `null`.
  Task copyWith({
    String? title,
    Priority? priority,
    TaskStatus? status,
    DateTime? startDate,
    bool clearStartDate = false,
    DateTime? dueDate,
    bool clearDueDate = false,
    DateTime? completedAt,
    bool clearCompletedAt = false,
  }) {
    return Task._(
      id: id,
      title: title ?? this.title,
      priority: priority ?? this.priority,
      status: status ?? this.status,
      createdAt: createdAt,
      startDate: clearStartDate ? null : (startDate ?? this.startDate),
      dueDate: clearDueDate ? null : (dueDate ?? this.dueDate),
      completedAt: clearCompletedAt ? null : (completedAt ?? this.completedAt),
    );
  }

  @override
  bool get isCompleted => status == TaskStatus.done;
}
