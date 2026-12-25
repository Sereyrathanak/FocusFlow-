import 'student_task.dart';

class FocusPlan {
  final int availableMinutes;
  final List<StudentTask> tasks;
  final int totalMinutes;

  FocusPlan({
    required this.availableMinutes,
    required this.tasks,
    required this.totalMinutes,
  });
}