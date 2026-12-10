import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/models.dart';
import '../../providers/task_provider.dart';
import '../../providers/user_provider.dart';
import '../../core/theme.dart';
import 'task_completion_screen.dart';

class FocusTimerScreen extends StatefulWidget {
  final UserTask userTask;

  const FocusTimerScreen({Key? key, required this.userTask}) : super(key: key);

  @override
  _FocusTimerScreenState createState() => _FocusTimerScreenState();
}

class _FocusTimerScreenState extends State<FocusTimerScreen> {
  late int _initialSeconds;
  late int _remainingSeconds;
  Timer? _timer;
  bool _isRunning = false;

  @override
  void initState() {
    super.initState();
    _initialSeconds = widget.userTask.appTask!.estimatedTime * 60;
    _remainingSeconds = _initialSeconds;
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _toggleTimer() {
    if (_isRunning) {
      _timer?.cancel();
      setState(() => _isRunning = false);
    } else {
      setState(() => _isRunning = true);
      _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
        if (_remainingSeconds > 0) {
          setState(() => _remainingSeconds--);
        } else {
          _timer?.cancel();
          _finishTask(true);
        }
      });
    }
  }

  void _finishTask(bool success) async {
    _timer?.cancel();
    // Elapsed seconds = total initial seconds minus remaining
    final elapsedSeconds = _initialSeconds - _remainingSeconds;
    // Convert to minutes, rounding up (minimum 1 minute if timer was started)
    final actualMinutes = elapsedSeconds > 0 ? ((elapsedSeconds + 59) ~/ 60) : 0;

    int earnedXp = 0;
    if (success) {
      earnedXp = widget.userTask.appTask!.baseXp;
      await context
          .read<TaskProvider>()
          .completeTask(widget.userTask, actualMinutes, earnedXp);
      await context.read<UserProvider>().addXP(earnedXp);
    } else {
      await context
          .read<TaskProvider>()
          .failTask(widget.userTask, actualMinutes);
    }

    if (!mounted) return;

    if (success) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
            builder: (_) => TaskCompletionScreen(
                task: widget.userTask.appTask!, xpEarned: earnedXp)),
      );
    } else {
      Navigator.of(context).popUntil((route) => route.isFirst);
    }
  }

  double get _progress => 1.0 - (_remainingSeconds / _initialSeconds);

  @override
  Widget build(BuildContext context) {
    final appTask = widget.userTask.appTask!;
    int minutes = _remainingSeconds ~/ 60;
    int seconds = _remainingSeconds % 60;
    String timeString =
        '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Ambient Glow Layer behind Timer
          Center(
            child: Container(
              width: MediaQuery.of(context).size.width * 0.8,
              height: MediaQuery.of(context).size.width * 0.8,
              decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppTheme.primary.withOpacity(0.05),
                  boxShadow: [
                    BoxShadow(
                        color: AppTheme.primary.withOpacity(0.1),
                        blurRadius: 120),
                  ]),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                // Header Section
                Padding(
                  padding:
                      const EdgeInsets.only(top: 32.0, left: 24, right: 24),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.sports_martial_arts,
                              color: AppTheme.primary, size: 16),
                          const SizedBox(width: 8),
                          Text(
                            'ACTIVE QUEST',
                            style: Theme.of(context)
                                .textTheme
                                .labelSmall
                                ?.copyWith(
                                  color: AppTheme.primary,
                                  letterSpacing: 2.0,
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        appTask.title,
                        textAlign: TextAlign.center,
                        style:
                            Theme.of(context).textTheme.displaySmall?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -1.0,
                                ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Focus mode active. Eliminate all distractions.',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                              color: AppTheme.onSurfaceVariant.withOpacity(0.7),
                            ),
                      ),
                    ],
                  ),
                ),

                // Central Timer Section
                Expanded(
                  child: Center(
                    child: SizedBox(
                      width: 280,
                      height: 280,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          CircularProgressIndicator(
                            value: 1.0,
                            strokeWidth: 4,
                            color: AppTheme.outlineVariant.withOpacity(0.2),
                          ),
                          CircularProgressIndicator(
                            value: _progress,
                            strokeWidth: 6,
                            color: AppTheme.primary,
                            backgroundColor: Colors.transparent,
                            strokeCap: StrokeCap.round,
                          ),
                          Center(
                            child: Text(
                              timeString,
                              style: Theme.of(context)
                                  .textTheme
                                  .displayLarge
                                  ?.copyWith(
                                      fontSize: 72,
                                      fontWeight: FontWeight.w900,
                                      letterSpacing: -2.0,
                                      color: AppTheme.primary,
                                      shadows: [
                                    Shadow(
                                      color: AppTheme.primary.withOpacity(0.4),
                                      blurRadius: 20,
                                    ),
                                  ]),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                // Action Buttons Bottom Section
                Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 24.0, vertical: 32.0),
                  child: Row(
                    children: [
                      // Pause/Play Button
                      Expanded(
                        child: InkWell(
                          onTap: _toggleTimer,
                          borderRadius: BorderRadius.circular(9999),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 20),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(9999),
                              border: Border.all(
                                  color:
                                      AppTheme.outlineVariant.withOpacity(0.3)),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                    _isRunning ? Icons.pause : Icons.play_arrow,
                                    color: AppTheme.primary),
                                const SizedBox(width: 8),
                                Text(
                                  _isRunning ? 'Pause' : 'Resume',
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleMedium
                                      ?.copyWith(
                                        color: AppTheme.primary,
                                        fontWeight: FontWeight.bold,
                                      ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      // End Quest Button
                      Expanded(
                        child: InkWell(
                          onTap: () => _finishTask(true),
                          borderRadius: BorderRadius.circular(9999),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 20),
                            decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(9999),
                                gradient: const LinearGradient(
                                  colors: [
                                    AppTheme.primary,
                                    AppTheme.primaryContainer
                                  ],
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppTheme.primary.withOpacity(0.2),
                                    blurRadius: 24,
                                    offset: const Offset(0, 8),
                                  ),
                                ]),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.stop_circle,
                                    color: AppTheme.onPrimary),
                                const SizedBox(width: 8),
                                Text(
                                  'End Quest',
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleMedium
                                      ?.copyWith(
                                        color: AppTheme.onPrimary,
                                        fontWeight: FontWeight.bold,
                                      ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
