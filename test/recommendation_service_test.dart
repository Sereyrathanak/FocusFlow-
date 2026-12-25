import 'package:flutter_test/flutter_test.dart';
import 'package:focusflow/model/focus_plan.dart';
import 'package:focusflow/model/student_task.dart';
import 'package:focusflow/service/recommendation_service.dart';
import 'package:focusflow/service/task_service.dart';

void main() {
  DateTime now = DateTime(2026, 12, 10);

  test('plan picks several tasks that fit together', () {
    TaskService taskService = TaskService();
    RecommendationService service = RecommendationService(taskService);
    StudentTask quiz = taskService.createTask('Quiz', 'Math',
        DateTime(2026, 12, 11), 20);
    StudentTask reading = taskService.createTask('Reading', 'English',
        DateTime(2026, 12, 12), 30);
    taskService.createTask('Project', 'Mobile Dev',
        DateTime(2026, 12, 13), 60);

    FocusPlan plan = service.planTasks(60, []);

    expect(plan.tasks.length, 2);
    expect(plan.tasks[0].id, quiz.id);
    expect(plan.tasks[1].id, reading.id);
    expect(plan.totalMinutes, 50);
  });

  test('a task too long is passed over, a later one still fits', () {
    TaskService taskService = TaskService();
    RecommendationService service = RecommendationService(taskService);
    taskService.createTask('Lab', 'Mobile Dev', DateTime(2026, 12, 11), 45);
    StudentTask quiz = taskService.createTask('Quiz', 'Math',
        DateTime(2026, 12, 12), 15);

    FocusPlan plan = service.planTasks(30, []);

    expect(plan.tasks.length, 1);
    expect(plan.tasks[0].id, quiz.id);
  });

  test('skip removes a task and refills the time', () {
    TaskService taskService = TaskService();
    RecommendationService service = RecommendationService(taskService);
    StudentTask first = taskService.createTask('Quiz', 'Math',
        DateTime(2026, 12, 11), 20);
    StudentTask second = taskService.createTask('Reading', 'English',
        DateTime(2026, 12, 12), 30);

    FocusPlan before = service.planTasks(30, []);
    FocusPlan after = service.planTasks(30, [first.id]);

    expect(before.tasks[0].id, first.id);
    expect(after.tasks.length, 1);
    expect(after.tasks[0].id, second.id);
  });

  test('overdue task comes first', () {
    TaskService taskService = TaskService();
    RecommendationService service = RecommendationService(taskService);
    taskService.createTask('Quiz', 'Math', DateTime(2026, 12, 12), 15);
    StudentTask overdue = taskService.createTask('Lab', 'Mobile Dev',
        DateTime(2026, 12, 1), 15);

    FocusPlan plan = service.planTasks(30, []);

    expect(plan.tasks[0].id, overdue.id);
  });

  test('completed tasks are never planned', () {
    TaskService taskService = TaskService();
    RecommendationService service = RecommendationService(taskService);
    StudentTask task = taskService.createTask('Quiz', 'Math', now, 15);
    taskService.toggleTask(task.id, now);

    FocusPlan plan = service.planTasks(30, []);

    expect(plan.tasks.length, 0);
  });

  test('empty plan when nothing fits', () {
    TaskService taskService = TaskService();
    RecommendationService service = RecommendationService(taskService);
    taskService.createTask('Lab', 'Mobile Dev', now, 45);

    FocusPlan plan = service.planTasks(15, []);

    expect(plan.tasks.length, 0);
    expect(plan.totalMinutes, 0);
  });
}