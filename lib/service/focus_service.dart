import '../model/focus_session.dart';
import '../model/student_task.dart';
import 'task_service.dart';

class FocusService {
  final TaskService taskService;
  FocusSession? activeSession;
  int nextId = 1;

  FocusService(this.taskService);

  FocusSession startSession(String taskId) {
    if (activeSession != null) {
      throw StateError('Another session is already active');
    }
    StudentTask? task = taskService.findById(taskId);
    if (task == null) {
      throw ArgumentError('Task not found');
    }
    if (task.status == TaskStatus.completed) {
      throw StateError('Cannot focus on a completed task');
    }

    FocusSession session = FocusSession(
      id: 'session-$nextId',
      taskId: taskId,
      plannedSeconds: task.estimatedMinutes * 60,
    );
    nextId++;
    activeSession = session;
    return session;
  }


  void tick() {
    FocusSession? session = activeSession;
    if (session == null || session.status != SessionStatus.running) {
      return; 
    }
    session.elapsedSeconds++;
    if (session.elapsedSeconds >= session.plannedSeconds) {
      session.status = SessionStatus.ended; 
    }
  }

  void pauseSession() {
    FocusSession? session = activeSession;
    if (session != null && session.status == SessionStatus.running) {
      session.status = SessionStatus.paused;
    }
  }

  void resumeSession() {
    FocusSession? session = activeSession;
    if (session != null && session.status == SessionStatus.paused) {
      session.status = SessionStatus.running;
    }
  }


  void endSession() {
    FocusSession? session = activeSession;
    if (session != null) {
      session.status = SessionStatus.ended;
    }
  }


  void answerFinish(bool taskDone, DateTime now) {
    FocusSession? session = activeSession;
    if (session == null || session.status != SessionStatus.ended) {
      throw StateError('Session has not ended');
    }
    activeSession = null; 
    if (taskDone) {
      taskService.completeTask(session.taskId, now);
    }
  }

  int remainingSeconds(FocusSession session) {
    return session.plannedSeconds - session.elapsedSeconds;
  }
}