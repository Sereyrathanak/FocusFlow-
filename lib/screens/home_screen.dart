import 'package:flutter/material.dart';

import '../service/task_service.dart';
import '../widgets/hard_shadow.dart';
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
      backgroundColor: const Color(0xFFFFF6EA),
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
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: HardShadow(
            radius: 30,
            child: Container(
              padding: const EdgeInsets.all(5),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: Colors.black, width: 1.5),
                borderRadius: BorderRadius.circular(30),
              ),
              child: Row(
                children: [
                  buildTab(0, Icons.checklist, 'Tasks'),
                  buildTab(1, Icons.timer_outlined, 'Focus'),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget buildTab(int index, IconData icon, String label) {
    Color tabColor = Colors.white;
    if (selectedTab == index) {
      tabColor = const Color(0xFFFFD60A);
    }

    return Expanded(
      child: Semantics(
        selected: selectedTab == index,
        child: TextButton.icon(
          style: TextButton.styleFrom(
            backgroundColor: tabColor,
            foregroundColor: Colors.black,
            minimumSize: const Size(0, 48),
            shape: const StadiumBorder(),
          ),
          onPressed: () {
            setState(() {
              selectedTab = index;
            });
          },
          icon: Icon(icon),
          label: Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
      ),
    );
  }
}
