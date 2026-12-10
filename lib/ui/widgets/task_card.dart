import 'package:flutter/material.dart';
import '../../models/models.dart';
import '../../core/theme.dart';
import '../screens/focus_timer_screen.dart';

class TaskCard extends StatelessWidget {
  final UserTask userTask;

  const TaskCard({Key? key, required this.userTask}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final appTask = userTask.appTask;
    if (appTask == null) return const SizedBox.shrink();

    // Map difficulty/type to color
    final Color accentColor =
        appTask.type == 'Code' ? AppTheme.primary : AppTheme.outline;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
      child: GestureDetector(
        onTap: () {
          Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (_) => FocusTimerScreen(userTask: userTask)));
        },
        child: Container(
          clipBehavior: Clip.hardEdge,
          decoration: BoxDecoration(
            color: AppTheme.surfaceContainerHighest.withOpacity(0.5),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white.withOpacity(0.05)),
          ),
          child: IntrinsicHeight(
            child: Row(
              children: [
                // Left Vertical Bar
                Container(
                  width: 4,
                  color: accentColor,
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        // Icon Box
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: AppTheme.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                                color: Colors.white.withOpacity(0.05)),
                          ),
                          child: Icon(
                            appTask.type == 'Code'
                                ? Icons.code
                                : Icons.design_services,
                            color: accentColor,
                            size: 24,
                          ),
                        ),
                        const SizedBox(width: 16),

                        // Text Info
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                appTask.title,
                                style: Theme.of(context)
                                    .textTheme
                                    .titleMedium
                                    ?.copyWith(fontWeight: FontWeight.w800),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${appTask.type} • ${appTask.estimatedTime} min',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(
                                        color: AppTheme.onSurface
                                            .withOpacity(0.5)),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(width: 12),

                        // XP Pill
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.4),
                            borderRadius: BorderRadius.circular(9999),
                            border: Border.all(
                                color: Colors.white.withOpacity(0.1)),
                          ),
                          child: Text(
                            '+${appTask.baseXp} XP',
                            style: Theme.of(context)
                                .textTheme
                                .labelSmall
                                ?.copyWith(
                                  color: AppTheme.primaryFixed,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 11,
                                ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
