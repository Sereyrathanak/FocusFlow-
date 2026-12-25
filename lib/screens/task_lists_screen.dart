import 'package:flutter/material.dart';

import '../model/student_task.dart';
import '../service/task_service.dart';
import '../widgets/hard_shadow.dart';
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
  TaskStatus? selectedStatus;

  Future<void> openForm(StudentTask? task) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) {
        return TaskFormScreen(taskService: widget.taskService, task: task);
      }),
    );
    
    setState(() {});
  }

  Future<void> confirmDelete(StudentTask task) async {
    bool? yes = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: const Color(0xFFFFF6EA),
          shape: RoundedRectangleBorder(
            side: const BorderSide(color: Colors.black, width: 1.5),
            borderRadius: BorderRadius.circular(22),
          ),
          title: const Text(
            'Delete task?',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          content: Text(task.title),
          actions: [
            Row(
              children: [
                Expanded(
                  child: TextButton(
                    style: TextButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: Colors.black,
                      minimumSize: const Size(0, 48),
                      side: const BorderSide(color: Colors.black, width: 1.5),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () {
                      Navigator.pop(dialogContext, false);
                    },
                    child: const Text('Cancel'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextButton(
                    style: TextButton.styleFrom(
                      backgroundColor: const Color(0xFFFF9A9E),
                      foregroundColor: Colors.black,
                      minimumSize: const Size(0, 48),
                      side: const BorderSide(color: Colors.black, width: 1.5),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () {
                      Navigator.pop(dialogContext, true);
                    },
                    child: const Text('Delete'),
                  ),
                ),
              ],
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
    List<StudentTask> tasks = widget.taskService.taskList(selectedStatus);
    int leftCount = widget.taskService.taskList(TaskStatus.pending).length;

    return Scaffold(
      backgroundColor: const Color(0xFFFFF6EA),
      appBar: AppBar(
        title: const Text('My Tasks'),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 16),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xFF7CC9DF),
              border: Border.all(color: Colors.black, width: 1.5),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              '$leftCount left',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
      floatingActionButton: HardShadow(
        radius: 28,
        child: FloatingActionButton(
          backgroundColor: const Color(0xFFFFD60A),
          foregroundColor: Colors.black,
          elevation: 0,
          shape: const CircleBorder(
            side: BorderSide(color: Colors.black, width: 1.5),
          ),
          tooltip: 'Add task',
          onPressed: () {
            openForm(null);
          },
          child: const Icon(Icons.add, size: 32),
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Wrap(
              spacing: 8,
              children: [
                ChoiceChip(
                  label: const Text('All'),
                  selectedColor: const Color(0xFFFFD60A),
                  backgroundColor: Colors.white,
                  selected: selectedStatus == null,
                  onSelected: (bool value) {
                    setState(() {
                      selectedStatus = null;
                    });
                  },
                ),
                ChoiceChip(
                  label: const Text('Pending'),
                  selectedColor: const Color(0xFFFFD60A),
                  backgroundColor: Colors.white,
                  selected: selectedStatus == TaskStatus.pending,
                  onSelected: (bool value) {
                    setState(() {
                      selectedStatus = TaskStatus.pending;
                    });
                  },
                ),
                ChoiceChip(
                  label: const Text('Completed'),
                  selectedColor: const Color(0xFFFFD60A),
                  backgroundColor: Colors.white,
                  selected: selectedStatus == TaskStatus.completed,
                  onSelected: (bool value) {
                    setState(() {
                      selectedStatus = TaskStatus.completed;
                    });
                  },
                ),
              ],
            ),
          ),
          Expanded(
            child: buildTaskList(tasks),
          ),
        ],
      ),
    );
  }

  Widget buildTaskList(List<StudentTask> tasks) {
    if (tasks.isEmpty) {
      String emptyText = 'No tasks yet. Tap + to add one.';
      if (selectedStatus == TaskStatus.pending) {
        emptyText = 'No pending tasks';
      } else if (selectedStatus == TaskStatus.completed) {
        emptyText = 'No completed tasks';
      }
      return Center(child: Text(emptyText));
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
      itemCount: tasks.length,
      itemBuilder: (context, index) {
        return buildTaskRow(tasks[index]);
      },
    );
  }

  Widget buildTaskRow(StudentTask task) {
    DateTime deadline = task.deadline;
    String dueText = 'Due ${deadline.day}/${deadline.month}/${deadline.year}';
    Widget dueLabel = Text(
      dueText,
      style: const TextStyle(
        color: Colors.black,
        fontWeight: FontWeight.w600,
      ),
    );
    if (widget.taskService.isOverdue(task, DateTime.now())) {
      dueText = 'Overdue: ${deadline.day}/${deadline.month}/${deadline.year}';
      dueLabel = Container(
        margin: const EdgeInsets.only(top: 4),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
        decoration: BoxDecoration(
          color: const Color(0xFFFF9A9E),
          border: Border.all(color: Colors.black, width: 1.5),
          borderRadius: BorderRadius.circular(20),          
        ),
        child: Text(
          dueText,
          style: const TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.w600,
          ),
        ),
      );
    }

    List<Widget> subtitleWidgets = [
      Text('${task.courseName} - ${task.estimatedMinutes} min'),
    ];
    
    if (task.description.isNotEmpty) {
      subtitleWidgets.add(
        Text(
          task.description,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
      );
    }
    subtitleWidgets.add(dueLabel);

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: HardShadow(
        radius: 18,
        child: Card(
          margin: EdgeInsets.zero,
          elevation: 0,
          color: Colors.white,
          shape: RoundedRectangleBorder(
            side: const BorderSide(color: Colors.black, width: 1.5),
            borderRadius: BorderRadius.circular(18),
          ),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 4),
            horizontalTitleGap: 4,
            onTap: () {
              openForm(task);
            },
            leading: Checkbox(
              activeColor: const Color(0xFFFFD60A),
              checkColor: Colors.black,
              side: const BorderSide(color: Colors.black, width: 2),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(5),
              ),
              value: task.status == TaskStatus.completed,
              onChanged: (bool? value) {
                setState(() {
                  widget.taskService.toggleTask(task.id, DateTime.now());
                });
              },
            ),
            title: Text(
              task.title,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: subtitleWidgets,
            ),
            trailing: IconButton(
              tooltip: 'Delete task',
              icon: const Icon(Icons.delete_outline, color: Colors.black),
              onPressed: () {
                confirmDelete(task);
              },
            ),
          ),
        ),
      ),
    );
  }
}