import 'package:flutter_test/flutter_test.dart';
import 'package:task_stella/model/assignment_status.dart';
import 'package:task_stella/model/priority.dart';
import 'package:task_stella/model/task_status.dart';
import 'package:task_stella/service/assignment_service.dart';

void main() {
  final now = DateTime(2026, 6, 15, 12);
  final future = DateTime(2026, 6, 20);
  final past = DateTime(2026, 6, 10);

  group('createAssignment', () {
    test('saves valid assignment', () {
      final service = AssignmentService();
      final a = service.createAssignment('HW', future);
      expect(a.status, AssignmentStatus.upcoming);
      expect(a.subtasks, isEmpty);
      expect(service.assignments, contains(a));
    });

    test('due today counts as upcoming', () {
      final service = AssignmentService();
      final a = service.createAssignment('HW', now);
      expect(service.statusOf(a, now), AssignmentStatus.upcoming);
    });

    test('trims title', () {
      final service = AssignmentService();
      expect(service.createAssignment('  HW  ', future).title, 'HW');
    });

    test('rejects empty and whitespace title', () {
      final service = AssignmentService();
      expect(() => service.createAssignment('', future), throwsArgumentError);
      expect(() => service.createAssignment('  ', future), throwsArgumentError);
    });
  });

  group('updateAssignment', () {
    test('updates fields', () {
      final service = AssignmentService();
      final a = service.createAssignment('HW', future);
      final u = service.updateAssignment(
        a.id,
        title: ' New ',
        priority: Priority.high,
        description: 'notes',
      );
      expect(u.title, 'New');
      expect(u.priority, Priority.high);
      expect(u.description, 'notes');
      expect(u.id, a.id);
    });

    test('preserves completed subtasks', () {
      final service = AssignmentService();
      final a = service.createAssignment('HW', future);
      service.addSubtask(a.id, 'S');
      final sid = service.assignments.first.subtasks.first.id;
      service.toggleSubtask(a.id, sid);
      service.toggleSubtask(a.id, sid);
      final u = service.updateAssignment(a.id, title: 'New');
      expect(u.subtasks.single.status, TaskStatus.done);
    });

    test('rejects unknown id and empty title', () {
      final service = AssignmentService();
      final a = service.createAssignment('HW', future);
      expect(
        () => service.updateAssignment('nope', title: 'X'),
        throwsArgumentError,
      );
      expect(
        () => service.updateAssignment(a.id, title: ' '),
        throwsArgumentError,
      );
    });

    test('clears description when clearDescription is true', () {
      final service = AssignmentService();
      final start = DateTime(2026, 6, 16);
      final a = service.createAssignment(
        'HW',
        future,
        description: 'notes',
        startDate: start,
        courseId: 'CS101',
      );
      final u = service.updateAssignment(a.id, clearDescription: true);
      expect(u.description, isNull);
      expect(u.startDate, start);
      expect(u.courseId, 'CS101');
      expect(service.assignments.first.description, isNull);
      expect(service.assignments.first.startDate, start);
      expect(service.assignments.first.courseId, 'CS101');
    });

    test('clears startDate and courseId when clear flags are true', () {
      final service = AssignmentService();
      final start = DateTime(2026, 6, 16);
      final a = service.createAssignment(
        'HW',
        future,
        description: 'notes',
        startDate: start,
        courseId: 'CS101',
      );
      final u = service.updateAssignment(
        a.id,
        clearStartDate: true,
        clearCourseId: true,
      );
      expect(u.startDate, isNull);
      expect(u.courseId, isNull);
      expect(u.description, 'notes');
      expect(service.assignments.first.startDate, isNull);
      expect(service.assignments.first.courseId, isNull);
      expect(service.assignments.first.description, 'notes');
    });
  });

  group('deleteAssignment', () {
    test('cascade-deletes assignment and subtasks', () {
      final service = AssignmentService();
      final a = service.createAssignment('HW', future);
      service.addSubtask(a.id, 'S');
      service.deleteAssignment(a.id);
      expect(service.assignments, isEmpty);
    });

    test('removes zero-subtask assignment', () {
      final service = AssignmentService();
      final a = service.createAssignment('HW', future);
      service.deleteAssignment(a.id);
      expect(service.assignments, isEmpty);
    });

    test('rejects unknown id', () {
      final service = AssignmentService();
      expect(() => service.deleteAssignment('nope'), throwsArgumentError);
    });
  });

  group('restoreAssignment', () {
    test('restores deleted assignment with subtasks at original index', () {
      final service = AssignmentService();
      service.createAssignment('First', future);
      final middle = service.createAssignment(
        'Middle',
        future,
        priority: Priority.high,
        description: 'Important notes',
      );
      service.addSubtask(middle.id, 'Step 1');
      final stepId = service.assignments[1].subtasks.single.id;
      service.toggleSubtask(middle.id, stepId);
      final snapshot = service.assignments[1];
      service.createAssignment('Last', future);

      service.deleteAssignment(snapshot.id);
      expect(service.assignments.map((a) => a.title), ['First', 'Last']);

      service.restoreAssignment(snapshot, index: 1);
      expect(service.assignments.map((a) => a.title), [
        'First',
        'Middle',
        'Last',
      ]);
      final restored = service.assignments[1];
      expect(restored.id, snapshot.id);
      expect(restored.priority, Priority.high);
      expect(restored.description, 'Important notes');
      expect(restored.subtasks.single.status, TaskStatus.inProgress);
    });

    test('clamps out-of-range index and appends when index is omitted', () {
      final service = AssignmentService();
      final a = service.createAssignment('A', future);
      final b = service.createAssignment('B', future);
      service.deleteAssignment(a.id);
      service.deleteAssignment(b.id);

      service.restoreAssignment(a, index: 99);
      service.restoreAssignment(b);
      expect(service.assignments.map((x) => x.title), ['A', 'B']);
    });

    test('is a no-op if an assignment with the same id already exists', () {
      final service = AssignmentService();
      final a = service.createAssignment('A', future);
      service.restoreAssignment(a, index: 0);
      expect(service.assignments, hasLength(1));
    });
  });

  group('addSubtask', () {
    test('adds subtask as todo', () {
      final service = AssignmentService();
      final a = service.createAssignment('HW', future);
      final u = service.addSubtask(a.id, '  Part 1 ');
      expect(u.subtasks.single.title, 'Part 1');
      expect(u.subtasks.single.status, TaskStatus.todo);
    });

    test('adds multiple sequentially', () {
      final service = AssignmentService();
      final a = service.createAssignment('HW', future);
      service.addSubtask(a.id, 'One');
      final u = service.addSubtask(a.id, 'Two');
      expect(u.subtasks.map((s) => s.title), ['One', 'Two']);
    });

    test('rejects empty title and unknown assignment id', () {
      final service = AssignmentService();
      final a = service.createAssignment('HW', future);
      expect(() => service.addSubtask(a.id, ' '), throwsArgumentError);
      expect(() => service.addSubtask('nope', 'S'), throwsArgumentError);
    });
  });

  group('toggleSubtask', () {
    test('cycles todo -> inProgress -> done -> todo', () {
      final service = AssignmentService();
      final a = service.createAssignment('HW', future);
      final sid = service.addSubtask(a.id, 'S').subtasks.single.id;
      expect(
        service.toggleSubtask(a.id, sid).subtasks.single.status,
        TaskStatus.inProgress,
      );
      expect(
        service.toggleSubtask(a.id, sid).subtasks.single.status,
        TaskStatus.done,
      );
      expect(
        service.toggleSubtask(a.id, sid).subtasks.single.status,
        TaskStatus.todo,
      );
      expect(service.assignments.first.subtasks.single.status, TaskStatus.todo);
    });

    test('all subtasks done leaves parent uncompleted', () {
      final service = AssignmentService();
      final a = service.createAssignment('HW', future);
      final sid = service.addSubtask(a.id, 'S').subtasks.single.id;
      service.toggleSubtask(a.id, sid);
      final u = service.toggleSubtask(a.id, sid);
      expect(u.areAllSubtasksComplete, isTrue);
      expect(u.isCompleted, isFalse);
    });

    test('rejects unknown assignment and subtask id', () {
      final service = AssignmentService();
      final a = service.createAssignment('HW', future);
      expect(() => service.toggleSubtask('nope', 'x'), throwsArgumentError);
      expect(() => service.toggleSubtask(a.id, 'x'), throwsArgumentError);
    });
  });

  group('updateSubtask, deleteSubtask & restoreSubtask', () {
    test('updateSubtask trims title and preserves id and status', () {
      final service = AssignmentService();
      final a = service.createAssignment('HW', future);
      final sid = service.addSubtask(a.id, 'Draft').subtasks.single.id;
      service.toggleSubtask(a.id, sid);

      final updated = service.updateSubtask(a.id, sid, '  Final draft  ');
      expect(updated.subtasks.single.id, sid);
      expect(updated.subtasks.single.title, 'Final draft');
      expect(updated.subtasks.single.status, TaskStatus.inProgress);
    });

    test('updateSubtask rejects blank title and unknown ids', () {
      final service = AssignmentService();
      final a = service.createAssignment('HW', future);
      final sid = service.addSubtask(a.id, 'Draft').subtasks.single.id;

      expect(
        () => service.updateSubtask(a.id, sid, '   '),
        throwsArgumentError,
      );
      expect(
        () => service.updateSubtask('nope', sid, 'X'),
        throwsArgumentError,
      );
      expect(
        () => service.updateSubtask(a.id, 'nope', 'X'),
        throwsArgumentError,
      );
    });

    test('deleteSubtask removes subtask and updates parent statusAt', () {
      final service = AssignmentService();
      final a = service.createAssignment('HW', future);
      final sid = service.addSubtask(a.id, 'Draft').subtasks.single.id;
      service.toggleSubtask(a.id, sid);
      expect(
        service.statusOf(service.assignments.single, now),
        AssignmentStatus.inProgress,
      );

      final updated = service.deleteSubtask(a.id, sid);
      expect(updated.subtasks, isEmpty);
      expect(service.statusOf(updated, now), AssignmentStatus.upcoming);
      expect(() => service.deleteSubtask(a.id, 'nope'), throwsArgumentError);
    });

    test(
      'restoreSubtask restores at original index and ignores duplicates',
      () {
        final service = AssignmentService();
        final a = service.createAssignment('HW', future);
        service.addSubtask(a.id, 'One');
        final two = service.addSubtask(a.id, 'Two').subtasks[1];
        service.addSubtask(a.id, 'Three');

        service.deleteSubtask(a.id, two.id);
        expect(service.assignments.single.subtasks.map((s) => s.title), [
          'One',
          'Three',
        ]);

        service.restoreSubtask(a.id, two, index: 1);
        expect(service.assignments.single.subtasks.map((s) => s.title), [
          'One',
          'Two',
          'Three',
        ]);

        service.restoreSubtask(a.id, two, index: 0);
        expect(service.assignments.single.subtasks, hasLength(3));
      },
    );
  });

  group('allSubtasksDone', () {
    test('true when all done', () {
      final service = AssignmentService();
      final a = service.createAssignment('HW', future);
      final sid = service.addSubtask(a.id, 'S').subtasks.single.id;
      service.toggleSubtask(a.id, sid);
      service.toggleSubtask(a.id, sid);
      expect(service.allSubtasksDone(a.id), isTrue);
    });

    test('false when zero subtasks or not all done', () {
      final service = AssignmentService();
      final a = service.createAssignment('HW', future);
      expect(service.allSubtasksDone(a.id), isFalse);
      service.addSubtask(a.id, 'S');
      expect(service.allSubtasksDone(a.id), isFalse);
    });

    test('rejects unknown id', () {
      final service = AssignmentService();
      expect(() => service.allSubtasksDone('nope'), throwsArgumentError);
    });
  });

  group('completeAssignment', () {
    test('sets completed', () {
      final service = AssignmentService();
      final a = service.createAssignment('HW', future);
      expect(
        service.completeAssignment(a.id).status,
        AssignmentStatus.completed,
      );
    });

    test('completes even with partial subtasks', () {
      final service = AssignmentService();
      final a = service.createAssignment('HW', future);
      service.addSubtask(a.id, 'S');
      expect(service.completeAssignment(a.id).isCompleted, isTrue);
    });

    test('rejects unknown id', () {
      final service = AssignmentService();
      expect(() => service.completeAssignment('nope'), throwsArgumentError);
    });
  });

  group('statusOf & assignmentsByStatus', () {
    test('upcoming, inProgress, overdue, completed', () {
      final service = AssignmentService();
      final up = service.createAssignment('Up', future);
      final prog = service.createAssignment('Prog', future);
      final sid = service.addSubtask(prog.id, 'S').subtasks.single.id;
      service.toggleSubtask(prog.id, sid);
      final over = service.createAssignment('Over', past);
      final done = service.createAssignment('Done', future);
      service.completeAssignment(done.id);

      List<String> ids(AssignmentStatus s) =>
          service.assignmentsByStatus(s, now).map((a) => a.id).toList();

      expect(ids(AssignmentStatus.upcoming), [up.id]);
      expect(ids(AssignmentStatus.inProgress), [prog.id]);
      expect(ids(AssignmentStatus.overdue), [over.id]);
      expect(ids(AssignmentStatus.completed), [done.id]);
    });

    test('due exactly at now is not overdue', () {
      final service = AssignmentService();
      final a = service.createAssignment('HW', now);
      expect(service.statusOf(a, now), isNot(AssignmentStatus.overdue));
    });

    test('completed past due date stays completed', () {
      final service = AssignmentService();
      final a = service.createAssignment('HW', past);
      final c = service.completeAssignment(a.id);
      expect(service.statusOf(c, now), AssignmentStatus.completed);
    });

    test('subtask status transitions update assignment statusAt', () {
      final service = AssignmentService();
      final a = service.createAssignment('HW', future);
      final sid = service.addSubtask(a.id, 'Step 1').subtasks.single.id;
      expect(
        service.statusOf(service.assignments.first, now),
        AssignmentStatus.upcoming,
      );

      final inProg = service.toggleSubtask(a.id, sid);
      expect(service.statusOf(inProg, now), AssignmentStatus.inProgress);

      final doneSub = service.toggleSubtask(a.id, sid);
      expect(service.statusOf(doneSub, now), AssignmentStatus.inProgress);

      final backToTodo = service.toggleSubtask(a.id, sid);
      expect(service.statusOf(backToTodo, now), AssignmentStatus.upcoming);
    });
  });
}
