import 'dart:math';

class AppConstants {
  // XP Formula: XP = Base XP * Difficulty * Time spent * Streak
  // For simplicity: timeSpentHours is normalized. Streak multiplier is custom based on days.
  static int calculateXP({
    required int baseXP,
    required double difficulty, // e.g. 1.0 (easy), 1.5 (medium), 2.0 (hard)
    required int expectedDurationMinutes,
    required int actualDurationMinutes,
    required int streakDays,
  }) {
    // Reward for time spent, but capped near the expected duration to avoid idle farming
    int evaluatedMinutes = min(actualDurationMinutes, expectedDurationMinutes);
    double timeFactor = evaluatedMinutes > 0 ? (evaluatedMinutes / 60.0) : 0.1;

    // Streak multiplier (e.g., +5% per day, capped at 2.0x)
    double streakMultiplier = 1.0 + min(streakDays * 0.05, 1.0);

    double totalXp = baseXP * difficulty * timeFactor * streakMultiplier;
    return totalXp.round();
  }

  // Level System: XP required = 100 * (Level ^ 1.5)
  static int xpRequiredForLevel(int level) {
    if (level < 1) return 100;
    return (100 * pow(level, 1.5)).toInt();
  }

  // Focus mode completion threshold
  static const double focusModeSuccessThreshold = 0.8; // >= 80% time
}

// Task Difficulty constants for the Database
class TaskDifficulty {
  static const double easy = 1.0;
  static const double medium = 1.5;
  static const double hard = 2.0;
}

// Task Types
class TaskType {
  static const String daily = 'Daily';
  static const String progress = 'Progress';
  static const String milestone = 'Milestone';
}
