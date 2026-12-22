import 'package:task_stella/model/priority.dart';
import 'package:task_stella/model/task.dart';
import 'package:task_stella/model/task_status.dart';

class TaskService {
  final List<Task> _tasks = [];

  List<Task> get tasks => List.unmodifiable(_tasks);

  /// Creates and stores a new [Task] with [TaskStatus.todo].
  ///
  /// Trims [title]. Throws [ArgumentError] if [title] is empty or whitespace-only.
  Task createTask(
    String title, {
    Priority? priority,
    DateTime? startDate,
    DateTime? dueDate,
  }) {
    // Validate and trim title, create Task, add to _tasks, and return it.

    final trimmedTitle = title.trim();
    if (trimmedTitle.isEmpty) {
      throw ArgumentError('Title cannot be empty');
    }

    final newTask = Task(
      title: trimmedTitle,
      priority: priority ?? Priority.medium,
      startDate: startDate,
      dueDate: dueDate,
    );

    _tasks.add(newTask);
    return newTask;
  }

  /// Updates an existing [Task] by [id] while preserving `status` and `createdAt`.
  ///
  /// Trims [title] if provided. Set [clearStartDate] or [clearDueDate] to `true`
  /// to reset those optional fields back to `null`.
  /// Throws if [id] is not found or if [title] is empty/whitespace-only.
  Task updateTask(
    String id, {
    String? title,
    Priority? priority,
    DateTime? startDate,
    bool clearStartDate = false,
    DateTime? dueDate,
    bool clearDueDate = false,
  }) {
    final index = _findIndexById(id);

    String? trimmedTitle;
    if (title != null) {
      trimmedTitle = title.trim();
      if (trimmedTitle.isEmpty) {
        throw ArgumentError('Title cannot be empty');
      }
    }

    final updatedTask = _tasks[index].copyWith(
      title: trimmedTitle,
      priority: priority,
      startDate: startDate,
      clearStartDate: clearStartDate,
      dueDate: dueDate,
      clearDueDate: clearDueDate,
    );

    _tasks[index] = updatedTask;
    return updatedTask;
  }

  /// Removes the [Task] with the given [id].
  ///
  /// Throws if [id] is not found.
  void deleteTask(String id) {
    // Find and remove task from _tasks.
    final int index = _findIndexById(id);
    _tasks.removeAt(index);
  }

  /// Restores a previously deleted [task] at [index] (or appends if omitted).
  ///
  /// No-op if a task with the same `id` is already present.
  void restoreTask(Task task, {int? index}) {
    if (_tasks.any((t) => t.id == task.id)) {
      return;
    }
    if (index != null) {
      final clampedIndex = index.clamp(0, _tasks.length);
      _tasks.insert(clampedIndex, task);
    } else {
      _tasks.add(task);
    }
  }

  /// Updates the [status] of the [Task] with [id].
  ///
  /// Sets `completedAt` when moving to [TaskStatus.done], and clears
  /// `completedAt` when moving to [TaskStatus.todo] or [TaskStatus.inProgress].
  /// Awards 0 coins. Throws if [id] is not found.
  Task setStatus(String id, TaskStatus status) {
    final index = _findIndexById(id);
    final updatedTask = _tasks[index].copyWith(
      status: status,
      completedAt: status == TaskStatus.done ? DateTime.now() : null,
      clearCompletedAt: status != TaskStatus.done,
    );
    _tasks[index] = updatedTask;
    return updatedTask;
  }

  /// Marks the [Task] with [id] as [TaskStatus.done] and sets `completedAt`.
  ///
  /// Awards 0 coins. Throws if [id] is not found.
  Task completeTask(String id) => setStatus(id, TaskStatus.done);

  /// Reopens the [Task] with [id] as [status] (default [TaskStatus.todo],
  /// or [TaskStatus.inProgress]) and clears `completedAt`.
  ///
  /// Throws if [id] is not found or if [status] is [TaskStatus.done].
  Task uncompleteTask(String id, {TaskStatus status = TaskStatus.todo}) {
    if (status == TaskStatus.done) {
      throw ArgumentError.value(
        status,
        'status',
        'Cannot uncomplete a task to done',
      );
    }
    return setStatus(id, status);
  }

  /// Returns tasks whose `dueDate` matches [date] (year, month, day).
  ///
  /// Excludes tasks where `dueDate == null`.
  List<Task> tasksForDate(DateTime date) {
    return _tasks.where((t) {
      final due = t.dueDate;
      return due != null &&
          due.year == date.year &&
          due.month == date.month &&
          due.day == date.day;
    }).toList();
  }

  /// Returns tasks matching the optional [priority] and/or [status] filters.
  List<Task> tasksByFilter({Priority? priority, TaskStatus? status}) {
    return _tasks
        .where(
          (t) =>
              (priority == null || t.priority == priority) &&
              (status == null || t.status == status),
        )
        .toList();
  }

  //helper method

  int _findIndexById(String id) {
    final index = _tasks.indexWhere((t) => t.id == id);
    if (index == -1) {
      throw ArgumentError.value(id, 'id', 'Task not found');
    }
    return index;
  }
}
