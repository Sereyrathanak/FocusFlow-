import 'package:flutter/material.dart';

import 'screens/home_screen.dart';
import 'service/task_service.dart';

void main() {
  TaskService taskService = TaskService();

  DateTime now = DateTime.now();
  DateTime today = DateTime(now.year, now.month, now.day);
  taskService.createTask('Read chapter 4', 'Database',
      today.subtract(const Duration(days: 1)), 20);
  taskService.createTask(
      'Layout homework', 'Mobile Development', today, 30);
  taskService.createTask('Write report', 'Software Engineering',
      today.add(const Duration(days: 3)), 60);

  runApp(FocusFlowApp(taskService: taskService));
}

class FocusFlowApp extends StatelessWidget {
  final TaskService taskService;

  const FocusFlowApp({super.key, required this.taskService});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FocusFlow',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFFFD60A),
          primary: Colors.black,
        ),
      ),
      home: HomeScreen(taskService: taskService),
    );
  }
}
