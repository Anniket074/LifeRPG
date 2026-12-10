import 'package:flutter/material.dart';
import '../models/models.dart';
import '../data/database_helper.dart';
import '../services/ai_service.dart';

class TaskProvider extends ChangeNotifier {
  List<UserTask> _pendingTasks = [];
  List<UserTask> get pendingTasks => _pendingTasks;

  final db = DatabaseHelper.instance;

  Future<void> fetchTasks(int userId) async {
    _pendingTasks = await db.getPendingUserTasks(userId);
    notifyListeners();
  }

  Future<void> createNewTask({
    required int userId,
    required String title,
    required String type,
    required double difficulty,
    required int estimatedTime,
    required int baseXp,
  }) async {
    // 1. Create the AppTask
    int taskId = await db.createTask(AppTask(
      title: title,
      type: type,
      difficulty: difficulty,
      estimatedTime: estimatedTime,
      baseXp: baseXp,
    ));

    // 2. Assign to User
    await db.createUserTask(UserTask(
      userId: userId,
      taskId: taskId,
      status: 'pending',
      timeSpent: 0,
      xpEarned: 0,
    ));

    // Refresh list
    await fetchTasks(userId);
  }

  Future<void> generateAndAddAITasks({
    required int userId,
    required String apiKey,
    required String careerTitle,
    required int level,
    int count = 3,
    String? type,
  }) async {
    final generatedTasks = await AIService.generateTasks(
      apiKey: apiKey,
      careerTitle: careerTitle,
      level: level,
      count: count,
      type: type,
    );

    for (final task in generatedTasks) {
      await createNewTask(
        userId: userId,
        title: task.title,
        type: task.type,
        difficulty: task.difficulty,
        estimatedTime: task.estimatedTime,
        baseXp: task.baseXp,
      );
    }
  }

  Future<void> completeTask(
      UserTask userTask, int actualMinutes, int earnedXp) async {
    final updated = UserTask(
      id: userTask.id,
      userId: userTask.userId,
      taskId: userTask.taskId,
      status: 'completed',
      timeSpent: actualMinutes,
      xpEarned: earnedXp,
    );
    await db.updateUserTask(updated);
    await fetchTasks(userTask.userId);
  }

  Future<void> failTask(UserTask userTask, int actualMinutes) async {
    final updated = UserTask(
      id: userTask.id,
      userId: userTask.userId,
      taskId: userTask.taskId,
      status: 'failed',
      timeSpent: actualMinutes,
      xpEarned: 0,
    );
    await db.updateUserTask(updated);
    await fetchTasks(userTask.userId);
  }

  Future<void> deleteTask(UserTask userTask) async {
    if (userTask.id == null) return;
    await db.deleteUserTask(userTask.id!);
    await fetchTasks(userTask.userId);
  }
}
