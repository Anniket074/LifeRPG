import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/task_provider.dart';
import '../../providers/user_provider.dart';
import '../../core/theme.dart';
import '../../models/models.dart';
import 'focus_timer_screen.dart';
import 'add_task_screen.dart';

class TaskListScreen extends StatefulWidget {
  const TaskListScreen({Key? key}) : super(key: key);

  @override
  State<TaskListScreen> createState() => _TaskListScreenState();
}

class _TaskListScreenState extends State<TaskListScreen> {
  bool _isGeneratingTasks = false;

  @override
  Widget build(BuildContext context) {
    final taskProvider = context.watch<TaskProvider>();
    final userProvider = context.watch<UserProvider>();
    final tasks = taskProvider.pendingTasks;
    final user = userProvider.user;

    if (tasks.isEmpty && user != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        taskProvider.fetchTasks(user.id!);
      });
    }

    if (user == null) {
      return const Center(child: CircularProgressIndicator());
    }

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 120),
        child: Column(
          children: [
            // Header / Player Status Section
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Level ${userProvider.level}',
                      style: Theme.of(context).textTheme.displaySmall?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -1.0,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      userProvider.careerTitle,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: AppTheme.onSurfaceVariant,
                            fontWeight: FontWeight.w500,
                          ),
                    ),
                  ],
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: AppTheme.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(9999),
                    border: Border.all(color: Colors.white.withOpacity(0.05)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.4),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.local_fire_department,
                          color: AppTheme.tertiary, size: 20),
                      const SizedBox(width: 8),
                      Text(
                        '${user.streakDays} day streak',
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                              color: AppTheme.tertiary,
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),

            // XP Bar Section
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppTheme.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: Colors.white.withOpacity(0.05)),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'CURRENT QUEST RANK',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: AppTheme.onSurfaceVariant,
                              letterSpacing: 2.0,
                              fontWeight: FontWeight.w900,
                            ),
                      ),
                      RichText(
                        text: TextSpan(
                          children: [
                            TextSpan(
                              text: '${user.currentXp} ',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(
                                    color: AppTheme.primary,
                                    fontWeight: FontWeight.bold,
                                  ),
                            ),
                            TextSpan(
                              text: '/ ${userProvider.xpForNextLevel} XP',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(
                                    color: AppTheme.onSurfaceVariant,
                                  ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Container(
                    height: 10,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: AppTheme.surfaceContainerHigh,
                      borderRadius: BorderRadius.circular(9999),
                    ),
                    child: Row(
                      children: [
                        Flexible(
                          flex: (userProvider.xpProgress * 100)
                              .toInt()
                              .clamp(1, 100),
                          child: Container(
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
                                  color: AppTheme.primary.withOpacity(0.4),
                                  blurRadius: 12,
                                ),
                              ],
                            ),
                          ),
                        ),
                        Flexible(
                          flex: ((1.0 - userProvider.xpProgress) * 100)
                              .toInt()
                              .clamp(0, 100),
                          child: Container(),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 32),

            // Primary Action Card
            if (tasks.isNotEmpty)
              InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => FocusTimerScreen(userTask: tasks.first),
                    ),
                  );
                },
                borderRadius: BorderRadius.circular(24),
                child: Container(
                  width: double.infinity,
                  padding:
                      const EdgeInsets.symmetric(vertical: 20, horizontal: 24),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(24),
                    gradient: const LinearGradient(
                      colors: [AppTheme.primary, AppTheme.primaryContainer],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.primaryContainer.withOpacity(0.35),
                        blurRadius: 40,
                        offset: const Offset(0, 20),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        tasks.first.appTask?.title ?? 'Start Quest',
                        style: const TextStyle(
                          color: AppTheme.onPrimary,
                          fontWeight: FontWeight.w900,
                          fontSize: 18,
                        ),
                      ),
                      const Icon(Icons.arrow_forward,
                          color: AppTheme.onPrimary),
                    ],
                  ),
                ),
              ),

            const SizedBox(height: 48),

            // Today's Quests List
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Today's Quests",
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        letterSpacing: -0.5,
                      ),
                ),
                TextButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const AddTaskScreen()),
                    );
                  },
                  child: const Text('Add Task',
                      style: TextStyle(
                          color: AppTheme.primary,
                          fontWeight: FontWeight.bold)),
                ),
              ],
            ),

            const SizedBox(height: 24),

            if (tasks.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 48.0),
                child: Column(
                  children: [
                    Icon(Icons.auto_awesome,
                        size: 64,
                        color: AppTheme.primary.withOpacity(0.5)),
                    const SizedBox(height: 16),
                    Text(
                      'No active quests.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            color: AppTheme.onSurfaceVariant,
                            height: 1.5,
                          ),
                    ),
                    const SizedBox(height: 24),
                    _buildGenerateButton(user, userProvider, taskProvider),
                  ],
                ),
              )
            else ...[
              ...tasks.map((task) => _buildQuestCard(context, task)).toList(),
              const SizedBox(height: 24),
              _buildGenerateButton(user, userProvider, taskProvider),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildQuestCard(BuildContext context, UserTask task) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: AppTheme.surfaceContainerLow.withOpacity(0.5),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: InkWell(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => FocusTimerScreen(userTask: task),
              ),
            );
          },
          child: Stack(
            children: [
              Positioned(
                left: 0,
                top: 0,
                bottom: 0,
                width: 4,
                child: Container(
                  color: (task.appTask?.difficulty ?? 1.0) >= 2.0
                      ? AppTheme.tertiary
                      : AppTheme.primary,
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    const SizedBox(width: 8),
                    Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        color: AppTheme.surfaceContainerHigh,
                        borderRadius: BorderRadius.circular(16),
                        border:
                            Border.all(color: Colors.white.withOpacity(0.05)),
                      ),
                      child: Icon(
                        _getIconForTask(task.appTask?.type ?? ""),
                        color: (task.appTask?.difficulty ?? 1.0) >= 2.0
                            ? AppTheme.tertiary
                            : AppTheme.primary,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            task.appTask?.title ?? 'Untitled Quest',
                            overflow: TextOverflow.ellipsis,
                            maxLines: 1,
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${task.appTask?.type ?? 'Mission'} • ${_getDifficultyLabel(task.appTask?.difficulty ?? 1.0)}',
                            style:
                                Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: AppTheme.onSurfaceVariant,
                                    ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.4),
                        borderRadius: BorderRadius.circular(9999),
                        border:
                            Border.all(color: Colors.white.withOpacity(0.05)),
                      ),
                      child: Text(
                        '+${_calculateExpectedXP(task)} XP',
                        style: const TextStyle(
                          color: AppTheme.primary,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      icon: const Icon(Icons.delete_outline,
                          color: Colors.redAccent, size: 20),
                      onPressed: () async {
                        final confirmed = await showDialog<bool>(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            title: const Text('Delete Quest?'),
                            content: const Text(
                                'Are you sure you want to abandon this quest?'),
                            actions: [
                              TextButton(
                                  onPressed: () => Navigator.pop(ctx, false),
                                  child: const Text('Cancel')),
                              TextButton(
                                onPressed: () => Navigator.pop(ctx, true),
                                child: const Text('Delete',
                                    style: TextStyle(color: Colors.redAccent)),
                              ),
                            ],
                          ),
                        );
                        if (confirmed == true) {
                          context.read<TaskProvider>().deleteTask(task);
                        }
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  IconData _getIconForTask(String type) {
    switch (type.toLowerCase()) {
      case 'code':
      case 'development':
        return Icons.code;
      case 'fitness':
      case 'workout':
        return Icons.fitness_center;
      case 'study':
      case 'research':
        return Icons.school;
      case 'design':
        return Icons.design_services;
      default:
        return Icons.auto_awesome;
    }
  }

  String _getDifficultyLabel(double difficulty) {
    if (difficulty >= 2.0) return 'High Priority';
    if (difficulty >= 1.5) return 'Medium';
    return 'Low Priority';
  }

  int _calculateExpectedXP(UserTask task) {
    // Quick estimation for display
    return (50 * (task.appTask?.difficulty ?? 1.0)).round();
  }

  Widget _buildGenerateButton(User? user, UserProvider userProvider, TaskProvider taskProvider) {
    if (_isGeneratingTasks) {
      return const Center(child: CircularProgressIndicator());
    }
    return ElevatedButton.icon(
      onPressed: () async {
        final apiKey = userProvider.geminiApiKey;
        if (apiKey == null || apiKey.isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Please configure your Gemini API Key in Settings first.')),
          );
          return;
        }
        
        setState(() => _isGeneratingTasks = true);
        try {
          await taskProvider.generateAndAddAITasks(
            userId: user!.id!,
            apiKey: apiKey,
            careerTitle: userProvider.careerTitle,
            level: userProvider.level,
          );
        } catch (e) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Failed to generate tasks: $e')),
            );
          }
        } finally {
          if (mounted) {
            setState(() => _isGeneratingTasks = false);
          }
        }
      },
      icon: const Icon(Icons.auto_awesome),
      label: const Text('Generate Quests with AI'),
      style: ElevatedButton.styleFrom(
        backgroundColor: AppTheme.surfaceContainerHigh,
        foregroundColor: AppTheme.primary,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9999)),
        side: BorderSide(color: AppTheme.primary.withOpacity(0.3)),
      ),
    );
  }
}
