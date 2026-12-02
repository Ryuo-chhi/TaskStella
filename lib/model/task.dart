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
    this.status = TaskStatus.todo,
    super.createdAt,
    super.startDate,
    this.dueDate,
    this.completedAt,
  }) : super(id: _uuid.v4());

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

  Task copyWith({
    String? title,
    Priority? priority,
    TaskStatus? status,
    DateTime? startDate,
    DateTime? dueDate,
    DateTime? completedAt,
  }) {
    return Task._(
      id: id,
      title: title ?? this.title,
      priority: priority ?? this.priority,
      status: status ?? this.status,
      createdAt: createdAt,
      startDate: startDate ?? this.startDate,
      dueDate: dueDate ?? this.dueDate,
      completedAt: completedAt ?? this.completedAt,
    );
  }

  @override
  bool get isCompleted => status == TaskStatus.done;
}
