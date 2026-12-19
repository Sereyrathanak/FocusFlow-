import 'package:flutter/material.dart';

import '../model/student_task.dart';
import '../service/task_service.dart';
import 'task_form_screen.dart';

class TaskListScreen extends StatefulWidget {
  final TaskService taskService;

  const TaskListScreen({super.key, required this.taskService});

  @override
  State<TaskListScreen> createState() {
    return TaskListScreenState();
  }
}

class TaskListScreenState extends State<TaskListScreen> {
  Future<void> openAddForm() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) {
        return TaskFormScreen(taskService: widget.taskService);
      }),
    );
    // Rebuild so the new task shows in the list.
    setState(() {});
  }

  Future<void> confirmDelete(StudentTask task) async {
    bool? yes = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete task?'),
          content: Text(task.title),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (yes == true) {
      setState(() {
        widget.taskService.deleteTask(task.id);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    List<StudentTask> tasks = widget.taskService.taskList(null);

    return Scaffold(
      appBar: AppBar(title: const Text('My Tasks')),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Add task',
        onPressed: openAddForm,
        child: const Icon(Icons.add),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Wrap(
              spacing: 8,
              children: [
                ChoiceChip(
                  label: const Text('All'),
                  selected: true,
                  onSelected: (bool value) {},
                ),
                ChoiceChip(
                  label: const Text('Pending'),
                  selected: false,
                  onSelected: (bool value) {},
                ),
                ChoiceChip(
                  label: const Text('Completed'),
                  selected: false,
                  onSelected: (bool value) {},
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
              itemCount: tasks.length,
              itemBuilder: (context, index) {
                return buildTaskRow(tasks[index]);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget buildTaskRow(StudentTask task) {
    DateTime deadline = task.deadline;
    String dueText = 'Due ${deadline.day}/${deadline.month}/${deadline.year}';
    if (widget.taskService.isOverdue(task, DateTime.now())) {
      dueText = 'Overdue: ${deadline.day}/${deadline.month}/${deadline.year}';
    }

    return ListTile(
      leading: Checkbox(
        value: task.status == TaskStatus.completed,
        onChanged: (bool? value) {},
      ),
      title: Text(task.title),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('${task.courseName} - ${task.estimatedMinutes} min'),
          Text(dueText),
        ],
      ),
      trailing: IconButton(
        tooltip: 'Delete task',
        icon: const Icon(Icons.delete),
        onPressed: () {
          confirmDelete(task);
        },
      ),
    );
  }
}