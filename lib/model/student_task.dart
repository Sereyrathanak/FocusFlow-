enum TaskStatus { pending, completed }


class StudentTask {
  final String id;
  String title;
  String courseName;
  String description;
  DateTime deadline; 
  int estimatedMinutes; 
  TaskStatus status;
  DateTime? completedAt;

  StudentTask({
    required this.id,
    required this.title,
    required this.courseName,
    this.description = '',
    required this.deadline,
    required this.estimatedMinutes,
    this.status = TaskStatus.pending,
    this.completedAt,
  });
}