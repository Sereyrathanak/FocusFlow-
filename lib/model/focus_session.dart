enum SessionStatus { running, paused, ended }


class FocusSession {
  final String id;
  final String taskId;
  final int plannedSeconds;
  int elapsedSeconds;
  SessionStatus status;

  FocusSession({
    required this.id,
    required this.taskId,
    required this.plannedSeconds,
    this.elapsedSeconds = 0,
    this.status = SessionStatus.running,
  });
}