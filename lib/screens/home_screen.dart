import 'package:flutter/material.dart';

import '../service/task_service.dart';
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
    Widget screen = TaskListScreen(taskService: widget.taskService);
    if (selectedTab == 1) {
      screen = const Center(child: Text('Focus screen coming soon'));
    }

    return Scaffold(
      body: screen,
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedTab,
        onDestinationSelected: (int index) {
          setState(() {
            selectedTab = index;
          });
        },
        destinations: const [
          NavigationDestination(icon: Icon(Icons.checklist), label: 'Tasks'),
          NavigationDestination(icon: Icon(Icons.timer), label: 'Focus'),
        ],
      ),
    );
  }
}