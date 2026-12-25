import '../model/focus_plan.dart';
import '../model/student_task.dart';
import 'task_service.dart';


class RecommendationService {
  final TaskService taskService;

  RecommendationService(this.taskService);

  FocusPlan planTasks(int availableMinutes, List<String> skippedIds) {
    List<StudentTask> chosen = [];
    int timeLeft = availableMinutes;


    for (StudentTask task in taskService.taskList(TaskStatus.pending)) {
      if (!skippedIds.contains(task.id) && task.estimatedMinutes <= timeLeft) {
        chosen.add(task);
        timeLeft = timeLeft - task.estimatedMinutes;
      }
    }

    return FocusPlan(
      availableMinutes: availableMinutes,
      tasks: chosen,
      totalMinutes: availableMinutes - timeLeft,
    );
  }
}