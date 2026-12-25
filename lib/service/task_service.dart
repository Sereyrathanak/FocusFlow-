import '../model/student_task.dart';


class TaskService {
  final List<StudentTask> tasks = [];
  int nextId = 1;

  StudentTask createTask(
      String title, String courseName, DateTime deadline, int estimatedMinutes,
      [String description = '']) {
    checkTask(title, courseName, estimatedMinutes);

    StudentTask task = StudentTask(
      id: 'task-$nextId',
      title: title.trim(),
      courseName: courseName.trim(),
      description: description.trim(),
      deadline: deadline,
      estimatedMinutes: estimatedMinutes,
    );
    nextId++;
    tasks.add(task);
    return task;
  }

  void editTask(String id, String title, String courseName, DateTime deadline,
      int estimatedMinutes, [String description = '']) {
    StudentTask? task = findById(id);
    if (task == null) {
      throw ArgumentError('Task not found');
    }
    
    checkTask(title, courseName, estimatedMinutes);

    task.title = title.trim();
    task.courseName = courseName.trim();
    task.description = description.trim();
    task.deadline = deadline;
    task.estimatedMinutes = estimatedMinutes;
  }

  
  void toggleTask(String id, DateTime now) {
    StudentTask? task = findById(id);
    if (task == null) {
      throw ArgumentError('Task not found');
    }
    if (task.status == TaskStatus.completed) {
      task.status = TaskStatus.pending;
      task.completedAt = null;
    } else {
      task.status = TaskStatus.completed;
      task.completedAt = now;
    }
  }

  void completeTask(String id, DateTime now) {
    StudentTask? task = findById(id);
    if (task == null) {
      throw ArgumentError('Task not found');
    }
    task.status = TaskStatus.completed;
    task.completedAt = now;
  }

  void deleteTask(String id) {
    StudentTask? task = findById(id);
    if (task == null) {
      throw ArgumentError('Task not found');
    }
    tasks.remove(task);
  }

  StudentTask? findById(String id) {
    for (StudentTask task in tasks) {
      if (task.id == id) {
        return task;
      }
    }
    return null;
  }

  
  List<StudentTask> taskList(TaskStatus? status) {
    List<StudentTask> result = [];
    for (StudentTask task in tasks) {
      if (status == null || task.status == status) {
        result.add(task);
      }
    }
    result.sort((a, b) {
      if (a.deadline != b.deadline) {
        return a.deadline.compareTo(b.deadline);
      }
      return a.estimatedMinutes.compareTo(b.estimatedMinutes);
    });
    return result;
  }

  bool isOverdue(StudentTask task, DateTime now) {
    DateTime today = DateTime(now.year, now.month, now.day);
    return task.status == TaskStatus.pending && task.deadline.isBefore(today);
  }

  void checkTask(String title, String courseName, int estimatedMinutes) {
    if (title.trim().isEmpty) {
      throw ArgumentError('Please enter a task title');
    }
    if (courseName.trim().isEmpty) {
      throw ArgumentError('Please enter a course name');
    }
    if (estimatedMinutes < 5 || estimatedMinutes > 240) {
      throw ArgumentError('Estimated time must be 5 to 240 minutes');
    }
  }
}