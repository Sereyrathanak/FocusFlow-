import 'package:flutter/material.dart';

import '../service/task_service.dart';
import 'focus_plan_screen.dart';
import 'task_lists_screen.dart';

class HomeScreen extends StatefulWidget {
  final TaskService taskService;

  const HomeScreen({super.key, required this.taskService});

  @override
  State<HomeScreen> createState() {
    return HomeScreenState();
  }
}

class HomeScreenState extends State<HomeScreen> {
  int selectedTab = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: selectedTab,
        children: [
          TaskListScreen(taskService: widget.taskService),
          FocusPlanScreen(
            taskService: widget.taskService,
            onFinished: () {
              setState(() {
                selectedTab = 0;
              });
            },
          ),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: selectedTab,
        backgroundColor: Colors.white,
        selectedItemColor: Colors.black,
        onTap: (int index) {
          setState(() {
            selectedTab = index;
          });
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.checklist), label: 'Tasks'),
          BottomNavigationBarItem(icon: Icon(Icons.timer), label: 'Focus'),
        ],
      ),
    );
  }
}
