import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../service/task_service.dart';

class TaskFormScreen extends StatefulWidget {
  final TaskService taskService;

  const TaskFormScreen({super.key, required this.taskService});

  @override
  State<TaskFormScreen> createState() {
    return TaskFormScreenState();
  }
}

class TaskFormScreenState extends State<TaskFormScreen> {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final TextEditingController titleController = TextEditingController();
  final TextEditingController courseController = TextEditingController();
  final TextEditingController minutesController = TextEditingController();
  DateTime? deadline;
  String? deadlineError;

  @override
  void dispose() {
    titleController.dispose();
    courseController.dispose();
    minutesController.dispose();
    super.dispose();
  }

  String? checkTitle(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter a task title';
    }
    return null;
  }

  String? checkCourse(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter a course name';
    }
    return null;
  }

  String? checkMinutes(String? value) {
    int? minutes = int.tryParse(value ?? '');
    if (minutes == null || minutes < 5 || minutes > 240) {
      return 'Estimated time must be 5 to 240 minutes';
    }
    return null;
  }

  Future<void> pickDeadline() async {
    DateTime now = DateTime.now();
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: deadline ?? now,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 5),
    );
    if (picked != null) {
      setState(() {
        deadline = picked;
        deadlineError = null;
      });
    }
  }

  void save() {
    bool fieldsOk = formKey.currentState!.validate();

    setState(() {
      if (deadline == null) {
        deadlineError = 'Please pick a deadline';
      } else {
        deadlineError = null;
      }
    });

    DateTime? pickedDeadline = deadline;
    if (fieldsOk && pickedDeadline != null) {
      widget.taskService.createTask(
        titleController.text,
        courseController.text,
        pickedDeadline,
        int.parse(minutesController.text),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    String deadlineText = 'Pick a deadline';
    DateTime? picked = deadline;
    if (picked != null) {
      deadlineText = 'Deadline: ${picked.day}/${picked.month}/${picked.year}';
    }

    List<Widget> deadlineWidgets = [
      ElevatedButton(
        onPressed: pickDeadline,
        child: Text(deadlineText),
      ),
    ];
    if (deadlineError != null) {
      deadlineWidgets.add(
        Text(
          deadlineError!,
          style: TextStyle(color: Theme.of(context).colorScheme.error),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Add Task')),
      body: Form(
        key: formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: titleController,
              decoration: const InputDecoration(labelText: 'Task title'),
              validator: checkTitle,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: courseController,
              decoration: const InputDecoration(labelText: 'Course name'),
              validator: checkCourse,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: minutesController,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: const InputDecoration(
                labelText: 'Estimated time (minutes)',
                helperText: '5 to 240 minutes',
              ),
              validator: checkMinutes,
            ),
            const SizedBox(height: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: deadlineWidgets,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: save,
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }
}