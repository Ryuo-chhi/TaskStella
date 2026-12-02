import 'package:task_stella/model/task_status.dart';
import 'package:uuid/uuid.dart';

const _uuid = Uuid();

class Subtask {
  final String id;
  final String title;
  final TaskStatus status;

  Subtask({required this.title, this.status = TaskStatus.todo})
    : id = _uuid.v4() {
    if (title.trim().isEmpty) {
      throw ArgumentError('Title cannot be empty');
    }
  }

  Subtask._({required this.id, required this.title, required this.status}) {
    if (title.trim().isEmpty) {
      throw ArgumentError('Title cannot be empty');
    }
  }

  Subtask copyWith({String? title, TaskStatus? status}) {
    return Subtask._(
      id: id,
      title: title ?? this.title,
      status: status ?? this.status,
    );
  }

  bool get isCompleted => status == TaskStatus.done;
}
