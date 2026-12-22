import 'package:task_stella/model/assignment.dart';
import 'package:task_stella/model/assignment_status.dart';
import 'package:task_stella/model/subtask.dart';
import 'package:task_stella/model/task_status.dart';
import 'package:task_stella/model/priority.dart';

class AssignmentService {
  final List<Assignment> _assignments = [];

  List<Assignment> get assignments => List.unmodifiable(_assignments);

  /// Create assignment with[uuid] with default:
  /// [AssignmentStatus.upcoming] and [subtasks = []]
  Assignment createAssignment(
    String title,
    DateTime dueDate, {
    Priority priority = Priority.medium,
    String? description,
    DateTime? startDate,
    String? courseId,
  }) {
    final String trimedTitle = title.trim();
    if (trimedTitle.isEmpty) {
      throw ArgumentError("Title cannot be empty!");
    }
    if (startDate != null && startDate.isAfter(dueDate)) {
      throw ArgumentError("Start date cannot be after due date!");
    }
    final newAssignment = Assignment(
      title: trimedTitle,
      dueDate: dueDate,
      priority: priority,
      description: description,
      startDate: startDate,
      courseId: courseId,
    );
    _assignments.add(newAssignment);

    return newAssignment;
  }

  Assignment updateAssignment(
    String id, {
    String? title,
    DateTime? dueDate,
    Priority? priority,
    String? description,
    bool clearDescription = false,
    DateTime? startDate,
    bool clearStartDate = false,
    String? courseId,
    bool clearCourseId = false,
  }) {
    int index = _findIndexById(id);
    String? trimedTitle;
    if (title != null) {
      trimedTitle = title.trim();
      if (trimedTitle.isEmpty) {
        throw ArgumentError("Title cannot be empty!");
      }
    }
    Assignment updateAssignment = _assignments[index].copyWith(
      title: trimedTitle,
      dueDate: dueDate,
      priority: priority,
      description: description,
      clearDescription: clearDescription,
      startDate: startDate,
      clearStartDate: clearStartDate,
      courseId: courseId,
      clearCourseId: clearCourseId,
    );

    _assignments[index] = updateAssignment;

    return updateAssignment;
  }

  /// Removes the assignment and all its owned subtasks. Throws if [id] unknown.
  void deleteAssignment(String id) {
    _assignments.removeAt(_findIndexById(id));
  }

  /// Restores a previously deleted [assignment] (including its subtasks) at
  /// [index], or appends it if [index] is omitted.
  ///
  /// No-op if an assignment with the same `id` is already in the list.
  void restoreAssignment(Assignment assignment, {int? index}) {
    if (_assignments.any((a) => a.id == assignment.id)) {
      return;
    }
    if (index != null) {
      final clampedIndex = index.clamp(0, _assignments.length);
      _assignments.insert(clampedIndex, assignment);
    } else {
      _assignments.add(assignment);
    }
  }

  /// Appends a new [TaskStatus.todo] subtask. Trims [title].
  Assignment addSubtask(String assignmentId, String title) {
    final index = _findIndexById(assignmentId);
    final trimmed = title.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError("Title cannot be empty!");
    }
    final current = _assignments[index];
    final updated = current.copyWith(
      subtasks: [
        ...current.subtasks,
        Subtask(title: trimmed),
      ],
    );
    _assignments[index] = updated;
    return updated;
  }

  /// Cycles a subtask: todo -> inProgress -> done -> todo. 0 coins.
  /// Does not auto-complete the parent assignment.
  Assignment toggleSubtask(String assignmentId, String subtaskId) {
    final index = _findIndexById(assignmentId);
    final current = _assignments[index];
    final subIndex = current.subtasks.indexWhere((s) => s.id == subtaskId);

    if (subIndex == -1) {
      throw ArgumentError.value(subtaskId, 'subtaskId', 'Subtask not found');
    }

    final sub = current.subtasks[subIndex];
    final next = switch (sub.status) {
      TaskStatus.todo => TaskStatus.inProgress,
      TaskStatus.inProgress => TaskStatus.done,
      TaskStatus.done => TaskStatus.todo,
    };

    // we don't directly update the subtask, it could cause runtime error with unexpected.
    // so we need to copy the new subtasks list, new updated subtask and copy new assignment also
    //we just to make sure we don't update direcly to make it immutable and also return it as new

    final newSubtasks = [...current.subtasks];
    newSubtasks[subIndex] = sub.copyWith(status: next);
    final updated = current.copyWith(subtasks: newSubtasks);
    _assignments[index] = updated;

    return updated;
  }

  /// Updates the title of an existing subtask while preserving its `id` and `status`.
  ///
  /// Trims [title]. Throws if [assignmentId]/[subtaskId] is unknown or [title] is blank.
  Assignment updateSubtask(
    String assignmentId,
    String subtaskId,
    String title,
  ) {
    final index = _findIndexById(assignmentId);
    final trimmed = title.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError("Title cannot be empty!");
    }

    final current = _assignments[index];
    final subIndex = current.subtasks.indexWhere((s) => s.id == subtaskId);
    if (subIndex == -1) {
      throw ArgumentError.value(subtaskId, 'subtaskId', 'Subtask not found');
    }

    final newSubtasks = [...current.subtasks];
    newSubtasks[subIndex] = current.subtasks[subIndex].copyWith(title: trimmed);
    final updated = current.copyWith(subtasks: newSubtasks);
    _assignments[index] = updated;
    return updated;
  }

  /// Removes a subtask from an assignment.
  ///
  /// Throws if [assignmentId] or [subtaskId] is unknown.
  Assignment deleteSubtask(String assignmentId, String subtaskId) {
    final index = _findIndexById(assignmentId);
    final current = _assignments[index];
    final subIndex = current.subtasks.indexWhere((s) => s.id == subtaskId);
    if (subIndex == -1) {
      throw ArgumentError.value(subtaskId, 'subtaskId', 'Subtask not found');
    }

    final newSubtasks = [...current.subtasks]..removeAt(subIndex);
    final updated = current.copyWith(subtasks: newSubtasks);
    _assignments[index] = updated;
    return updated;
  }

  /// Restores a previously deleted [subtask] at [index] (or appends if omitted).
  ///
  /// No-op if the assignment is missing or a subtask with the same `id` exists.
  void restoreSubtask(String assignmentId, Subtask subtask, {int? index}) {
    final assignmentIndex = _assignments.indexWhere(
      (a) => a.id == assignmentId,
    );
    if (assignmentIndex == -1) {
      return;
    }

    final current = _assignments[assignmentIndex];
    if (current.subtasks.any((s) => s.id == subtask.id)) {
      return;
    }

    final newSubtasks = [...current.subtasks];
    if (index != null) {
      newSubtasks.insert(index.clamp(0, newSubtasks.length), subtask);
    } else {
      newSubtasks.add(subtask);
    }
    _assignments[assignmentIndex] = current.copyWith(subtasks: newSubtasks);
  }

  /// True if there is at least one subtask and all are done.
  bool allSubtasksDone(String assignmentId) {
    return _assignments[_findIndexById(assignmentId)].areAllSubtasksComplete;
  }

  /// Marks the assignment completed. 0 coins.
  Assignment completeAssignment(String id) {
    final index = _findIndexById(id);
    final updated = _assignments[index].copyWith(
      status: AssignmentStatus.completed,
    );
    _assignments[index] = updated;
    return updated;
  }

  /// Filter the Assignment
  List<Assignment> assignmentsByStatus(AssignmentStatus status, DateTime now) {
    return _assignments.where((a) => statusOf(a, now) == status).toList();
  }

  //helper
  AssignmentStatus statusOf(Assignment assignment, DateTime now) =>
      assignment.statusAt(now);

  int _findIndexById(String id) {
    final index = _assignments.indexWhere((t) => t.id == id);
    if (index == -1) {
      throw ArgumentError.value(id, 'id', 'Assignment not found');
    }
    return index;
  }
}
