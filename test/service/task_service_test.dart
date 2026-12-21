import 'package:flutter_test/flutter_test.dart';
import 'package:task_stella/model/priority.dart';
import 'package:task_stella/model/task_status.dart';
import 'package:task_stella/service/task_service.dart';

void main() {
  group('createTask', () {
    test('saves valid task as todo', () {
      final service = TaskService();
      final task = service.createTask('Study');
      expect(task.status, TaskStatus.todo);
      expect(service.tasks, contains(task));
    });

    test('trims surrounding spaces', () {
      final service = TaskService();
      expect(service.createTask('  Study  ').title, 'Study');
    });

    test('rejects empty and whitespace title', () {
      final service = TaskService();
      expect(() => service.createTask(''), throwsArgumentError);
      expect(() => service.createTask('   '), throwsArgumentError);
    });
  });

  group('updateTask', () {
    test('updates title and priority', () {
      final service = TaskService();
      final t = service.createTask('A');
      final u = service.updateTask(t.id, title: ' B ', priority: Priority.high);
      expect(u.title, 'B');
      expect(u.priority, Priority.high);
      expect(service.tasks.first.title, 'B');
    });

    test('preserves status and createdAt', () {
      final service = TaskService();
      final t = service.createTask('A');
      service.setStatus(t.id, TaskStatus.inProgress);
      final u = service.updateTask(t.id, title: 'B');
      expect(u.status, TaskStatus.inProgress);
      expect(u.createdAt, t.createdAt);
      expect(u.id, t.id);
    });

    test('rejects unknown id and empty title', () {
      final service = TaskService();
      final t = service.createTask('A');
      expect(() => service.updateTask('nope', title: 'X'), throwsArgumentError);
      expect(() => service.updateTask(t.id, title: '  '), throwsArgumentError);
    });

    test('clears dueDate when clearDueDate is true', () {
      final service = TaskService();
      final start = DateTime(2026, 5, 1);
      final due = DateTime(2026, 5, 2);
      final t = service.createTask('A', startDate: start, dueDate: due);
      final u = service.updateTask(t.id, clearDueDate: true);
      expect(u.dueDate, isNull);
      expect(u.startDate, start);
      expect(service.tasks.first.dueDate, isNull);
      expect(service.tasks.first.startDate, start);
    });

    test('clears startDate when clearStartDate is true', () {
      final service = TaskService();
      final start = DateTime(2026, 5, 1);
      final due = DateTime(2026, 5, 2);
      final t = service.createTask('A', startDate: start, dueDate: due);
      final u = service.updateTask(t.id, clearStartDate: true);
      expect(u.startDate, isNull);
      expect(u.dueDate, due);
      expect(service.tasks.first.startDate, isNull);
      expect(service.tasks.first.dueDate, due);
    });
  });

  group('deleteTask', () {
    test('removes task', () {
      final service = TaskService();
      final t = service.createTask('A', dueDate: DateTime(2026, 1, 1));
      service.deleteTask(t.id);
      expect(service.tasks, isEmpty);
    });

    test('removes task with null dueDate', () {
      final service = TaskService();
      final t = service.createTask('A');
      service.deleteTask(t.id);
      expect(service.tasks, isEmpty);
    });

    test('rejects unknown id', () {
      final service = TaskService();
      expect(() => service.deleteTask('nope'), throwsArgumentError);
    });
  });

  group('restoreTask', () {
    test('restores deleted task at original index preserving fields', () {
      final service = TaskService();
      service.createTask('First');
      final middle = service.createTask(
        'Middle',
        priority: Priority.high,
        dueDate: DateTime(2026, 6, 1, 14),
      );
      final completed = service.completeTask(middle.id);
      service.createTask('Last');

      service.deleteTask(completed.id);
      expect(service.tasks.map((t) => t.title), ['First', 'Last']);

      service.restoreTask(completed, index: 1);
      expect(service.tasks.map((t) => t.title), ['First', 'Middle', 'Last']);
      final restored = service.tasks[1];
      expect(restored.id, completed.id);
      expect(restored.status, TaskStatus.done);
      expect(restored.completedAt, completed.completedAt);
      expect(restored.priority, Priority.high);
      expect(restored.dueDate, completed.dueDate);
    });

    test('clamps out-of-range index and appends when index is omitted', () {
      final service = TaskService();
      final a = service.createTask('A');
      final b = service.createTask('B');
      service.deleteTask(a.id);
      service.deleteTask(b.id);

      service.restoreTask(a, index: 99);
      service.restoreTask(b);
      expect(service.tasks.map((t) => t.title), ['A', 'B']);
    });

    test('is a no-op if a task with the same id already exists', () {
      final service = TaskService();
      final a = service.createTask('A');
      service.restoreTask(a, index: 0);
      expect(service.tasks, hasLength(1));
    });
  });

  group('completeTask', () {
    test('sets done with completedAt', () {
      final service = TaskService();
      final t = service.createTask('A');
      final c = service.completeTask(t.id);
      expect(c.status, TaskStatus.done);
      expect(c.completedAt, isNotNull);
    });

    test('complete -> uncomplete -> complete works', () {
      final service = TaskService();
      final t = service.createTask('A');
      service.completeTask(t.id);
      expect(service.uncompleteTask(t.id).status, TaskStatus.todo);
      expect(service.completeTask(t.id).status, TaskStatus.done);
    });

    test('rejects unknown id', () {
      final service = TaskService();
      expect(() => service.completeTask('nope'), throwsArgumentError);
    });
  });

  group('uncompleteTask', () {
    test('sets todo and clears completedAt', () {
      final service = TaskService();
      final t = service.createTask('A');
      service.completeTask(t.id);
      final u = service.uncompleteTask(t.id);
      expect(u.status, TaskStatus.todo);
      expect(u.completedAt, isNull);
    });

    test('can reopen as inProgress', () {
      final service = TaskService();
      final t = service.createTask('A');
      service.completeTask(t.id);
      final u = service.uncompleteTask(t.id, status: TaskStatus.inProgress);
      expect(u.status, TaskStatus.inProgress);
      expect(u.completedAt, isNull);
    });

    test('rejects done as target status', () {
      final service = TaskService();
      final t = service.createTask('A');
      expect(
        () => service.uncompleteTask(t.id, status: TaskStatus.done),
        throwsArgumentError,
      );
    });

    test('already todo stays todo', () {
      final service = TaskService();
      final t = service.createTask('A');
      expect(service.uncompleteTask(t.id).status, TaskStatus.todo);
    });

    test('rejects unknown id', () {
      final service = TaskService();
      expect(() => service.uncompleteTask('nope'), throwsArgumentError);
    });
  });

  group('setStatus', () {
    test('inProgress clears completedAt', () {
      final service = TaskService();
      final t = service.createTask('A');
      service.completeTask(t.id);
      final u = service.setStatus(t.id, TaskStatus.inProgress);
      expect(u.status, TaskStatus.inProgress);
      expect(u.completedAt, isNull);
    });
  });

  group('tasksForDate & tasksByFilter', () {
    test('tasksForDate returns only matching and excludes null dueDate', () {
      final service = TaskService();
      final a = service.createTask('A', dueDate: DateTime(2026, 5, 1, 9));
      service.createTask('B', dueDate: DateTime(2026, 5, 2));
      service.createTask('C');
      final result = service.tasksForDate(DateTime(2026, 5, 1, 23));
      expect(result.single.id, a.id);
    });

    test('tasksByFilter filters by priority and status', () {
      final service = TaskService();
      final a = service.createTask('A', priority: Priority.high);
      final b = service.createTask('B', priority: Priority.high);
      service.createTask('C', priority: Priority.low);
      service.completeTask(b.id);

      expect(service.tasksByFilter(priority: Priority.high).length, 2);
      expect(service.tasksByFilter(status: TaskStatus.done).single.id, b.id);
      expect(
        service
            .tasksByFilter(priority: Priority.high, status: TaskStatus.todo)
            .single
            .id,
        a.id,
      );
      expect(service.tasksByFilter().length, 3);
    });
  });
}
