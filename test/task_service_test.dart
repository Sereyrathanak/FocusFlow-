import 'package:flutter_test/flutter_test.dart';
import 'package:focusflow/model/student_task.dart';
import 'package:focusflow/service/task_service.dart';

void main() {
  DateTime now = DateTime(2026, 12, 10);

  test('creates a pending task with trimmed text', () {
    TaskService service = TaskService();

    StudentTask task = service.createTask(
      '  Lab 5 report  ',
      ' Mobile Dev ',
      DateTime(2026, 12, 12),
      45,
    );

    expect(task.title, 'Lab 5 report');
    expect(task.courseName, 'Mobile Dev');
    expect(task.status, TaskStatus.pending);
    expect(service.tasks.length, 1);
  });

  test('rejects empty title', () {
    TaskService service = TaskService();

    expect(
      () => service.createTask('  ', 'Mobile Dev', now, 30),
      throwsArgumentError,
    );
    expect(service.tasks.length, 0);
  });

  test('rejects empty course name', () {
    TaskService service = TaskService();

    expect(() => service.createTask('Quiz', '', now, 30), throwsArgumentError);
  });

  test('estimated time must be 5 to 240 minutes', () {
    TaskService service = TaskService();

    expect(() => service.createTask('A', 'B', now, 4), throwsArgumentError);
    expect(() => service.createTask('A', 'B', now, 241), throwsArgumentError);
    service.createTask('A', 'B', now, 5);
    service.createTask('A', 'B', now, 240);
    expect(service.tasks.length, 2);
  });

  test('changes every field', () {
    TaskService service = TaskService();
    StudentTask task = service.createTask('Quiz', 'Math', now, 30);

    service.editTask(
      task.id,
      'ER diagram',
      'Database',
      DateTime(2026, 12, 20),
      60,
    );

    expect(task.title, 'ER diagram');
    expect(task.courseName, 'Database');
    expect(task.deadline, DateTime(2026, 12, 20));
    expect(task.estimatedMinutes, 60);
  });

  test('saves and edits description', () {
    TaskService service = TaskService();
    StudentTask task =
        service.createTask('Quiz', 'Math', now, 30, ' Read chapter 3 ');
    expect(task.description, 'Read chapter 3');

    service.editTask(task.id, 'Quiz', 'Math', now, 30, 'Read chapter 4');
    expect(task.description, 'Read chapter 4');
  });

  test('wrong edit changes nothing', () {
    TaskService service = TaskService();
    StudentTask task = service.createTask('Quiz', 'Math', now, 30);

    expect(
      () => service.editTask(task.id, '', 'Database', now, 60),
      throwsArgumentError,
    );
    expect(task.title, 'Quiz');
    expect(task.estimatedMinutes, 30);
  });

  test('checkbox ticks and unticks a task', () {
    TaskService service = TaskService();
    StudentTask task = service.createTask('Quiz', 'Math', now, 30);

    service.toggleTask(task.id, now);
    expect(task.status, TaskStatus.completed);
    expect(task.completedAt, now);

    service.toggleTask(task.id, now);
    expect(task.status, TaskStatus.pending);
    expect(task.completedAt, null);
  });

  test('delete removes the task', () {
    TaskService service = TaskService();
    StudentTask task = service.createTask('Quiz', 'Math', now, 30);

    service.deleteTask(task.id);

    expect(service.tasks.length, 0);
    expect(service.findById(task.id), null);
  });

  test('delete unknown task throws', () {
    TaskService service = TaskService();

    expect(() => service.deleteTask('task-99'), throwsArgumentError);
  });

  test('sorts by nearest deadline, then shorter task', () {
    TaskService service = TaskService();
    StudentTask late = service.createTask(
      'Essay',
      'English',
      DateTime(2026, 12, 20),
      60,
    );
    StudentTask longSoon = service.createTask(
      'Lab',
      'Mobile Dev',
      DateTime(2026, 12, 12),
      45,
    );
    StudentTask shortSoon = service.createTask(
      'Quiz',
      'Math',
      DateTime(2026, 12, 12),
      15,
    );

    List<StudentTask> list = service.taskList(null);

    expect(list[0].id, shortSoon.id);
    expect(list[1].id, longSoon.id);
    expect(list[2].id, late.id);
  });

  test('filters pending and completed', () {
    TaskService service = TaskService();
    StudentTask done = service.createTask('Quiz', 'Math', now, 15);
    service.createTask('Lab', 'Mobile Dev', now, 45);
    service.toggleTask(done.id, now);

    expect(service.taskList(TaskStatus.pending).length, 1);
    expect(service.taskList(TaskStatus.completed).length, 1);
    expect(service.taskList(null).length, 2);
  });

  test('overdue only after the deadline day', () {
    TaskService service = TaskService();
    StudentTask yesterday = service.createTask(
      'A',
      'B',
      DateTime(2026, 12, 9),
      30,
    );
    StudentTask today = service.createTask(
      'C',
      'D',
      DateTime(2026, 12, 10),
      30,
    );
    DateTime evening = DateTime(2026, 12, 10, 21, 0);

    expect(service.isOverdue(yesterday, evening), true);
    expect(service.isOverdue(today, evening), false);
  });

  test('completed task is never overdue', () {
    TaskService service = TaskService();
    StudentTask task = service.createTask('A', 'B', DateTime(2026, 12, 1), 30);
    service.toggleTask(task.id, now);

    expect(service.isOverdue(task, now), false);
  });
}