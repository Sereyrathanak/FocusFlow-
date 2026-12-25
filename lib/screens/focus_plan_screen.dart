import 'package:flutter/material.dart';

import '../model/focus_plan.dart';
import '../model/student_task.dart';
import '../service/focus_service.dart';
import '../service/recommendation_service.dart';
import '../service/task_service.dart';
import '../widgets/hard_shadow.dart';
import 'timer_screen.dart';

class FocusPlanScreen extends StatefulWidget {
  final TaskService taskService;
  final void Function() onFinished;

  const FocusPlanScreen({
    super.key,
    required this.taskService,
    required this.onFinished,
  });

  @override
  State<FocusPlanScreen> createState() {
    return FocusPlanScreenState();
  }
}

class FocusPlanScreenState extends State<FocusPlanScreen> {
  int? selectedMinutes;
  List<String> skippedIds = [];

  void pickTime(int minutes) {
    setState(() {
      selectedMinutes = minutes;
      skippedIds = [];
    });
  }

  void skipTask(StudentTask task) {
    setState(() {
      skippedIds.add(task.id);
    });
  }

  Future<void> startFocus(StudentTask task) async {
    int? minutes = selectedMinutes;
    if (minutes == null) {
      return;
    }

    FocusService focusService = FocusService(widget.taskService);
    focusService.startSession(task.id);

    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) {
        return TimerScreen(
          focusService: focusService,
          task: task,
          selectedMinutes: minutes,
        );
      }),
    );

    widget.onFinished();
  }

  @override
  Widget build(BuildContext context) {
    List<Widget> chips = [];
    for (int minutes in [15, 30, 60, 120]) {
      chips.add(
        ChoiceChip(
          label: Text('$minutes min'),
          selectedColor: const Color(0xFFFFD60A),
          backgroundColor: Colors.white,
          selected: selectedMinutes == minutes,
          onSelected: (bool value) {
            pickTime(minutes);
          },
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFFFF6EA),
      appBar: AppBar(
        title: const Text('Plan for My Time'),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Wrap(spacing: 8, children: chips),
          ),
          Expanded(child: buildPlan()),
        ],
      ),
    );
  }

  Widget buildPlan() {
    int? minutes = selectedMinutes;
    if (minutes == null) {
      return const Center(child: Text('How much time do you have?'));
    }

    RecommendationService service = RecommendationService(widget.taskService);
    FocusPlan plan = service.planTasks(minutes, skippedIds);
    if (plan.tasks.isEmpty) {
      return const Center(child: Text('No tasks fit in this time'));
    }

    double planProgress = plan.totalMinutes / plan.availableMinutes;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                  'Planned: ${plan.totalMinutes} of ${plan.availableMinutes} min'),
              const SizedBox(height: 8),
              Container(
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.black, width: 1.5),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: LinearProgressIndicator(
                  value: planProgress,
                  minHeight: 12,
                  borderRadius: BorderRadius.circular(20),
                  color: const Color(0xFF7CC9DF),
                  backgroundColor: Colors.white,
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: plan.tasks.length,
            itemBuilder: (context, index) {
              return buildPlanRow(plan.tasks[index]);
            },
          ),
        ),
      ],
    );
  }

  Widget buildPlanRow(StudentTask task) {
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
            title: Text(
              task.title,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: subtitleWidgets,
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextButton(
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.black,
                    side: const BorderSide(color: Colors.black, width: 1.5),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () {
                    skipTask(task);
                  },
                  child: const Text('Skip'),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFFD60A),
                    foregroundColor: Colors.black,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    side: const BorderSide(color: Colors.black, width: 1.5),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () {
                    startFocus(task);
                  },
                  child: const Text('Start'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
