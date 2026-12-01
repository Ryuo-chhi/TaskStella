import 'package:task_stella/model/plan_item.dart';
import 'package:task_stella/model/priority.dart';
import 'package:task_stella/model/task_status.dart';
import 'package:uuid/uuid.dart';

const _uuid = Uuid();

class Task extends PlanItem {
  final TaskStatus status;
  @override
  final DateTime? dueDate;

  Task({
    required super.title,
    required super.priority,
    this.status = TaskStatus.todo,
    required super.createdAt,
    super.startDate,
    this.dueDate,
  }) : super(id: _uuid.v4());

  Task._({
    required super.id,
    required super.title,
    required super.priority,
    this.status = TaskStatus.todo,
    required super.createdAt,
    super.startDate,
    this.dueDate,
  });

  Task copyWith({
    String? title,
    Priority? priority,
    TaskStatus? status,
    DateTime? startDate,
    DateTime? dueDate,
  }) {
    return Task._(
      id: super.id,
      title: title ?? this.title,
      priority: priority ?? this.priority,
      status: status ?? this.status,
      createdAt: createdAt,
      startDate: startDate ?? this.startDate,
      dueDate: dueDate ?? this.dueDate,
    );
  }

  @override
  bool get isCompleted => status == TaskStatus.done;
}
