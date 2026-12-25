import 'dart:async';

import 'package:flutter/material.dart';

import '../model/focus_session.dart';
import '../model/student_task.dart';
import '../service/focus_service.dart';
import '../widgets/hard_shadow.dart';

class TimerScreen extends StatefulWidget {
  final FocusService focusService;
  final StudentTask task;
  final int selectedMinutes;

  const TimerScreen({
    super.key,
    required this.focusService,
    required this.task,
    required this.selectedMinutes,
  });

  @override
  State<TimerScreen> createState() {
    return TimerScreenState();
  }
}

class TimerScreenState extends State<TimerScreen> {
  Timer? timer;

  @override
  void initState() {
    super.initState();
    // shortcut: may stop counting while the app is in the background,
    // save the start time if that must work.
    timer = Timer.periodic(const Duration(seconds: 1), onTick);
  }

  @override
  void dispose() {
    stopTimer();
    super.dispose();
  }

  void stopTimer() {
    Timer? current = timer;
    if (current != null) {
      current.cancel();
    }
  }

  void onTick(Timer current) {
    setState(() {
      widget.focusService.tick();
    });

    FocusSession? session = widget.focusService.activeSession;
    if (session != null && session.status == SessionStatus.ended) {
      finish("Time's up!");
    }
  }

  void pauseOrResume(bool isPaused) {
    setState(() {
      if (isPaused) {
        widget.focusService.resumeSession();
      } else {
        widget.focusService.pauseSession();
      }
    });
  }

  // Used by Stop, Back and Time's up.
  Future<void> finish(String title) async {
    stopTimer();
    widget.focusService.endSession();

    bool taskDone = await askYesNo(title, 'Did you finish this task?');
    if (!mounted) {
      return;
    }
    widget.focusService.answerFinish(taskDone, DateTime.now());
    Navigator.pop(context);
  }

  Future<void> confirmBack() async {
    FocusSession? session = widget.focusService.activeSession;
    if (session == null) {
      return;
    }

    // Pause so the time cannot end while the dialog is open.
    bool wasRunning = session.status == SessionStatus.running;
    setState(() {
      widget.focusService.pauseSession();
    });

    bool stop = await askYesNo('Stop focus?', widget.task.title);
    if (!mounted) {
      return;
    }
    if (stop) {
      finish('Focus stopped');
    } else if (wasRunning) {
      setState(() {
        widget.focusService.resumeSession();
      });
    }
  }

  Future<bool> askYesNo(String title, String message) async {
    bool? answer = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: const Color(0xFFFFF6EA),
          shape: RoundedRectangleBorder(
            side: const BorderSide(color: Colors.black, width: 1.5),
            borderRadius: BorderRadius.circular(22),
          ),
          title: Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          content: Text(message),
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
                    child: const Text('No'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextButton(
                    style: TextButton.styleFrom(
                      backgroundColor: const Color(0xFFFFD60A),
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
                    child: const Text('Yes'),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
    return answer == true;
  }

  String formatTime(int totalSeconds) {
    int minutes = totalSeconds ~/ 60;
    int seconds = totalSeconds % 60;
    String minutesText = minutes.toString().padLeft(2, '0');
    String secondsText = seconds.toString().padLeft(2, '0');
    return '$minutesText:$secondsText';
  }

  @override
  Widget build(BuildContext context) {
    int secondsLeft = 0;
    double progress = 0;
    bool isPaused = false;
    FocusSession? session = widget.focusService.activeSession;
    if (session != null) {
      secondsLeft = widget.focusService.remainingSeconds(session);
      progress = session.elapsedSeconds / session.plannedSeconds;
      isPaused = session.status == SessionStatus.paused;
    }

    String gifPath = 'assets/images/focus.gif';
    if (widget.selectedMinutes <= 30) {
      gifPath = 'assets/images/bear.gif';
    } else if (widget.selectedMinutes == 60) {
      gifPath = 'assets/images/chicken.gif';
    }

    String pauseText = 'Pause';
    if (isPaused) {
      pauseText = 'Resume';
    }

    Widget descriptionLabel = const SizedBox();
    if (widget.task.description.isNotEmpty) {
      descriptionLabel = Padding(
        padding: const EdgeInsets.symmetric(horizontal: 28),
        child: Text(
          widget.task.description,
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
      );
    }

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (bool didPop, Object? result) {
        if (!didPop) {
          confirmBack();
        }
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFFFF6EA),
        appBar: AppBar(
          title: const Text('Focus'),
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TickerMode(
                enabled: !isPaused,
                child: Image.asset(gifPath, width: 200),
              ),
              const SizedBox(height: 16),
              Text(widget.task.title, style: const TextStyle(fontSize: 20)),
              Text(widget.task.courseName),
              descriptionLabel,
              const SizedBox(height: 16),
              
              Text(
                formatTime(secondsLeft),
                style: const TextStyle(
                  fontSize: 64,
                  fontWeight: FontWeight.bold,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
              const SizedBox(height: 16),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 28),
                child: Container(
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.black, width: 1.5),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 16,
                    borderRadius: BorderRadius.circular(20),
                    color: const Color(0xFFF2545B),
                    backgroundColor: Colors.white,
                  ),
                ),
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
                  onPressed: () {
                    pauseOrResume(isPaused);
                  },
                  child: Text(pauseText),
                ),
              ),
              const SizedBox(height: 8),

              TextButton(
                style: TextButton.styleFrom(foregroundColor: Colors.black),
                onPressed: () {
                  finish('Focus stopped');
                },
                child: const Text('Stop'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
