import 'package:flutter_test/flutter_test.dart';
import 'package:focusflow/model/focus_session.dart';
import 'package:focusflow/model/student_task.dart';
import 'package:focusflow/service/focus_service.dart';
import 'package:focusflow/service/task_service.dart';

void main() {
  DateTime now = DateTime(2026, 12, 10);

  test('timer length is the task estimate', () {
    TaskService taskService = TaskService();
    FocusService focusService = FocusService(taskService);
    StudentTask task = taskService.createTask('Quiz', 'Math', now, 30);

    FocusSession session = focusService.startSession(task.id);

    expect(session.plannedSeconds, 1800);
    expect(session.status, SessionStatus.running);
    expect(focusService.remainingSeconds(session), 1800);
  });

  test('only one session at a time', () {
    TaskService taskService = TaskService();
    FocusService focusService = FocusService(taskService);
    StudentTask a = taskService.createTask('Quiz', 'Math', now, 30);
    StudentTask b = taskService.createTask('Lab', 'Mobile Dev', now, 45);

    focusService.startSession(a.id);

    expect(() => focusService.startSession(b.id), throwsStateError);
  });

  test('cannot focus on a completed task', () {
    TaskService taskService = TaskService();
    FocusService focusService = FocusService(taskService);
    StudentTask task = taskService.createTask('Quiz', 'Math', now, 30);
    taskService.toggleTask(task.id, now);

    expect(() => focusService.startSession(task.id), throwsStateError);
  });

  test('paused time is not counted', () {
    TaskService taskService = TaskService();
    FocusService focusService = FocusService(taskService);
    StudentTask task = taskService.createTask('Quiz', 'Math', now, 5);
    FocusSession session = focusService.startSession(task.id);

    focusService.tick();
    focusService.pauseSession();
    focusService.tick();
    focusService.tick();

    expect(session.elapsedSeconds, 1);
    expect(session.status, SessionStatus.paused);

    focusService.resumeSession();
    focusService.tick();
    expect(session.elapsedSeconds, 2);
  });

  test('session ends at 00:00', () {
    TaskService taskService = TaskService();
    FocusService focusService = FocusService(taskService);
    StudentTask task = taskService.createTask('Quiz', 'Math', now, 5);
    FocusSession session = focusService.startSession(task.id);

    for (int i = 0; i < 300; i++) {
      focusService.tick();
    }

    expect(session.status, SessionStatus.ended);
    expect(focusService.remainingSeconds(session), 0);
  });

  test('Finish early, answer Yes completes the task', () {
    TaskService taskService = TaskService();
    FocusService focusService = FocusService(taskService);
    StudentTask task = taskService.createTask('Quiz', 'Math', now, 30);
    focusService.startSession(task.id);

    focusService.endSession();
    focusService.answerFinish(true, now);

    expect(task.status, TaskStatus.completed);
    expect(focusService.activeSession, null);
  });

  test('answer No keeps the task pending', () {
    TaskService taskService = TaskService();
    FocusService focusService = FocusService(taskService);
    StudentTask task = taskService.createTask('Quiz', 'Math', now, 30);
    focusService.startSession(task.id);

    focusService.endSession();
    focusService.answerFinish(false, now);

    expect(task.status, TaskStatus.pending);
    expect(focusService.activeSession, null);
  });

  test('cannot answer before the session ends', () {
    TaskService taskService = TaskService();
    FocusService focusService = FocusService(taskService);
    StudentTask task = taskService.createTask('Quiz', 'Math', now, 30);
    focusService.startSession(task.id);

    expect(() => focusService.answerFinish(true, now), throwsStateError);
  });

  test('timer is not stuck if the task was deleted', () {
    TaskService taskService = TaskService();
    FocusService focusService = FocusService(taskService);
    StudentTask task = taskService.createTask('Quiz', 'Math', now, 30);
    focusService.startSession(task.id);
    taskService.deleteTask(task.id);

    focusService.endSession();
    expect(() => focusService.answerFinish(true, now), throwsArgumentError);
    expect(focusService.activeSession, null);
  });
}