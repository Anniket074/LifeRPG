class User {
  final int? id;
  final String name;
  final int careerId;
  final int level;
  final int currentXp;
  final int streakDays;
  final String lastActive; // ISO8601 string

  User({
    this.id,
    required this.name,
    required this.careerId,
    required this.level,
    required this.currentXp,
    required this.streakDays,
    required this.lastActive,
  });

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'career_id': careerId,
      'level': level,
      'current_xp': currentXp,
      'streak_days': streakDays,
      'last_active': lastActive,
    };
  }

  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      id: map['id'],
      name: map['name'],
      careerId: map['career_id'],
      level: map['level'],
      currentXp: map['current_xp'],
      streakDays: map['streak_days'],
      lastActive: map['last_active'],
    );
  }

  User copyWith({
    int? id,
    String? name,
    int? careerId,
    int? level,
    int? currentXp,
    int? streakDays,
    String? lastActive,
  }) {
    return User(
      id: id ?? this.id,
      name: name ?? this.name,
      careerId: careerId ?? this.careerId,
      level: level ?? this.level,
      currentXp: currentXp ?? this.currentXp,
      streakDays: streakDays ?? this.streakDays,
      lastActive: lastActive ?? this.lastActive,
    );
  }
}

class Career {
  final int id;
  final String name;

  Career({required this.id, required this.name});

  factory Career.fromMap(Map<String, dynamic> map) {
    return Career(id: map['id'], name: map['name']);
  }
}

class CareerLevel {
  final int careerId;
  final int minLevel;
  final int maxLevel;
  final String title;

  CareerLevel({
    required this.careerId,
    required this.minLevel,
    required this.maxLevel,
    required this.title,
  });

  factory CareerLevel.fromMap(Map<String, dynamic> map) {
    return CareerLevel(
      careerId: map['career_id'],
      minLevel: map['min_level'],
      maxLevel: map['max_level'],
      title: map['title'],
    );
  }
}

class AppTask {
  final int? id;
  final String title;
  final String type; // Daily, Progress, Milestone
  final double difficulty;
  final int estimatedTime; // in minutes
  final int baseXp;

  AppTask({
    this.id,
    required this.title,
    required this.type,
    required this.difficulty,
    required this.estimatedTime,
    required this.baseXp,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'type': type,
      'difficulty': difficulty,
      'estimated_time': estimatedTime,
      'base_xp': baseXp,
    };
  }

  factory AppTask.fromMap(Map<String, dynamic> map) {
    return AppTask(
      id: map['id'],
      title: map['title'],
      type: map['type'],
      difficulty: map['difficulty'],
      estimatedTime: map['estimated_time'],
      baseXp: map['base_xp'],
    );
  }
}

class UserTask {
  final int? id;
  final int userId;
  final int taskId;
  final String status; // 'pending', 'completed', 'failed'
  final int timeSpent; // in minutes
  final int xpEarned;

  // Custom joined field for convenience
  final AppTask? appTask;

  UserTask({
    this.id,
    required this.userId,
    required this.taskId,
    required this.status,
    required this.timeSpent,
    required this.xpEarned,
    this.appTask,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'task_id': taskId,
      'status': status,
      'time_spent': timeSpent,
      'xp_earned': xpEarned,
    };
  }

  factory UserTask.fromMap(Map<String, dynamic> map, {AppTask? appTask}) {
    return UserTask(
      id: map['id'],
      userId: map['user_id'],
      taskId: map['task_id'],
      status: map['status'],
      timeSpent: map['time_spent'],
      xpEarned: map['xp_earned'],
      appTask: appTask,
    );
  }
}
