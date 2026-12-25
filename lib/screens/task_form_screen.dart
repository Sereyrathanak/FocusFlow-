import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../model/student_task.dart';
import '../service/task_service.dart';
import '../widgets/hard_shadow.dart';

class TaskFormScreen extends StatefulWidget {
  final TaskService taskService;
  final StudentTask? task;

  const TaskFormScreen({super.key, required this.taskService, this.task});

  @override
  State<TaskFormScreen> createState() {
    return TaskFormScreenState();
  }
}

class TaskFormScreenState extends State<TaskFormScreen> {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final TextEditingController titleController = TextEditingController();
  final TextEditingController courseController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();
  final TextEditingController minutesController = TextEditingController();
  DateTime? deadline;
  String? deadlineError;

  @override
  void initState() {
    super.initState();
    StudentTask? task = widget.task;
    if (task != null) {
      titleController.text = task.title;
      courseController.text = task.courseName;
      descriptionController.text = task.description;
      minutesController.text = task.estimatedMinutes.toString();
      deadline = task.deadline;
    }
  }

  @override
  void dispose() {
    titleController.dispose();
    courseController.dispose();
    descriptionController.dispose();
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
      StudentTask? task = widget.task;
      if (task == null) {
        widget.taskService.createTask(
          titleController.text,
          courseController.text,
          pickedDeadline,
          int.parse(minutesController.text),
          descriptionController.text,
        );
      } else {
        widget.taskService.editTask(
          task.id,
          titleController.text,
          courseController.text,
          pickedDeadline,
          int.parse(minutesController.text),
          descriptionController.text,
        );
      }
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
      OutlinedButton(
        style: OutlinedButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: Colors.black,
          side: const BorderSide(color: Colors.black, width: 1.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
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

    String screenTitle = 'Add Task';
    if (widget.task != null) {
      screenTitle = 'Edit Task';
    }

    return Scaffold(
      backgroundColor: const Color(0xFFFFF6EA),
      appBar: AppBar(
        title: Text(screenTitle),
      ),
      body: Form(
        key: formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: titleController,
              decoration: const InputDecoration(
                labelText: 'Task title',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(),
              ),
              validator: checkTitle,
            ),
            const SizedBox(height: 16),

            TextFormField(
              controller: courseController,
              decoration: const InputDecoration(
                labelText: 'Course name',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(),
              ),
              validator: checkCourse,
            ),
            const SizedBox(height: 16),

            TextFormField(
              controller: descriptionController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Description (optional)',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),

            TextFormField(
              controller: minutesController,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: const InputDecoration(
                labelText: 'Estimated time (minutes)',
                helperText: '5 to 240 minutes',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(),
              ),
              validator: checkMinutes,
            ),
            const SizedBox(height: 16),

            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: deadlineWidgets,
            ),
            const SizedBox(height: 16),

            HardShadow(
              radius: 14,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFFD60A),
                  foregroundColor: Colors.black,
                  elevation: 0,
                  minimumSize: const Size(200, 52),
                  side: const BorderSide(color: Colors.black, width: 1.5),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: save,
                child: const Text('Save'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}