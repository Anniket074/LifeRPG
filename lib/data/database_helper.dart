import 'dart:io';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path_provider/path_provider.dart';
import 'package:flutter/foundation.dart';
import '../models/models.dart';

class DatabaseHelper {
  static const _databaseName = "LifeRPG.db";
  static const _databaseVersion = 1;

  // Singleton class
  DatabaseHelper._privateConstructor();
  static final DatabaseHelper instance = DatabaseHelper._privateConstructor();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  _initDatabase() async {
    String path;
    if (kIsWeb) {
      path = _databaseName;
    } else {
      Directory documentsDirectory = await getApplicationDocumentsDirectory();
      path = join(documentsDirectory.path, _databaseName);
    }
    return await openDatabase(
      path,
      version: _databaseVersion,
      onCreate: _onCreate,
    );
  }

  Future _onCreate(Database db, int version) async {
    // Careers
    await db.execute('''
      CREATE TABLE Careers (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL
      )
    ''');

    // CareerLevels
    await db.execute('''
      CREATE TABLE CareerLevels (
        career_id INTEGER NOT NULL,
        min_level INTEGER NOT NULL,
        max_level INTEGER NOT NULL,
        title TEXT NOT NULL,
        FOREIGN KEY (career_id) REFERENCES Careers (id)
      )
    ''');

    // Users
    await db.execute('''
      CREATE TABLE Users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        career_id INTEGER NOT NULL,
        level INTEGER NOT NULL,
        current_xp INTEGER NOT NULL,
        streak_days INTEGER NOT NULL,
        last_active TEXT NOT NULL,
        FOREIGN KEY (career_id) REFERENCES Careers (id)
      )
    ''');

    // Tasks
    await db.execute('''
      CREATE TABLE Tasks (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        type TEXT NOT NULL,
        difficulty REAL NOT NULL,
        estimated_time INTEGER NOT NULL,
        base_xp INTEGER NOT NULL
      )
    ''');

    // UserTasks
    await db.execute('''
      CREATE TABLE UserTasks (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        task_id INTEGER NOT NULL,
        status TEXT NOT NULL,
        time_spent INTEGER NOT NULL,
        xp_earned INTEGER NOT NULL,
        FOREIGN KEY (user_id) REFERENCES Users (id),
        FOREIGN KEY (task_id) REFERENCES Tasks (id)
      )
    ''');

    // Sessions
    await db.execute('''
      CREATE TABLE Sessions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_task_id INTEGER NOT NULL,
        start_time TEXT NOT NULL,
        end_time TEXT NOT NULL,
        duration INTEGER NOT NULL,
        FOREIGN KEY (user_task_id) REFERENCES UserTasks (id)
      )
    ''');

    await _seedInitialData(db);
  }

  // Clears the entire database by deleting the DB file and resetting the singleton.
  Future<void> clearDatabase() async {
    if (kIsWeb) return; // No file system on web.
    try {
      final dir = await getApplicationDocumentsDirectory();
      final path = join(dir.path, _databaseName);
      await deleteDatabase(path);
    } catch (e) {
      // Log or ignore errors during deletion.
    }
    _database = null;
  }

  Future _seedInitialData(Database db) async {
    // Seed Careers and levels for MVP
    await db.insert('Careers', {'id': 1, 'name': 'Game Developer'});
    await db.insert('Careers', {'id': 2, 'name': 'Fitness'});
    await db.insert('Careers', {'id': 3, 'name': 'Student'});
    await db.insert('Careers', {'id': 4, 'name': 'Freelancer'});

    // Career Levels
    // Tech / Developer
    await db.insert('CareerLevels', {
      'career_id': 1,
      'min_level': 1,
      'max_level': 5,
      'title': 'Junior Developer'
    });
    await db.insert('CareerLevels', {
      'career_id': 1,
      'min_level': 6,
      'max_level': 10,
      'title': 'Mid-Level Developer'
    });
    await db.insert('CareerLevels', {
      'career_id': 1,
      'min_level': 11,
      'max_level': 50,
      'title': 'Senior Developer'
    });

    // Fitness
    await db.insert('CareerLevels', {
      'career_id': 2,
      'min_level': 1,
      'max_level': 5,
      'title': 'Beginner Athlete'
    });
    await db.insert('CareerLevels', {
      'career_id': 2,
      'min_level': 6,
      'max_level': 10,
      'title': 'Amateur Athlete'
    });
    await db.insert('CareerLevels', {
      'career_id': 2,
      'min_level': 11,
      'max_level': 50,
      'title': 'Pro Athlete'
    });

    // Student
    await db.insert('CareerLevels', {
      'career_id': 3,
      'min_level': 1,
      'max_level': 5,
      'title': 'Dedicated Student'
    });
    await db.insert('CareerLevels',
        {'career_id': 3, 'min_level': 6, 'max_level': 20, 'title': 'Scholar'});

    // Freelancer
    await db.insert('CareerLevels', {
      'career_id': 4,
      'min_level': 1,
      'max_level': 5,
      'title': 'Solo Hustler'
    });
    await db.insert('CareerLevels', {
      'career_id': 4,
      'min_level': 6,
      'max_level': 20,
      'title': 'Business Owner'
    });
  }

  // USER OPERATIONS
  Future<User?> getUser() async {
    Database db = await instance.database;
    var res = await db.query('Users', limit: 1);
    if (res.isNotEmpty) {
      return User.fromMap(res.first);
    }
    return null;
  }

  Future<int> createUser(User user) async {
    Database db = await instance.database;
    return await db.insert('Users', user.toMap());
  }

  Future<int> updateUser(User user) async {
    Database db = await instance.database;
    return await db
        .update('Users', user.toMap(), where: 'id = ?', whereArgs: [user.id]);
  }

  // CAREER OPERATIONS
  Future<List<Career>> getCareers() async {
    Database db = await instance.database;
    var careers = await db.query('Careers');
    return careers.map((c) => Career.fromMap(c)).toList();
  }

  Future<String> getCareerTitle(int careerId, int level) async {
    Database db = await instance.database;
    var res = await db.query(
      'CareerLevels',
      where: 'career_id = ? AND min_level <= ? AND max_level >= ?',
      whereArgs: [careerId, level, level],
    );
    if (res.isNotEmpty) {
      return res.first['title'] as String;
    }
    return "Novice";
  }

  // TASK OPERATIONS
  Future<int> createTask(AppTask task) async {
    Database db = await instance.database;
    return await db.insert('Tasks', task.toMap());
  }

  Future<AppTask?> getTask(int id) async {
    Database db = await instance.database;
    var res = await db.query('Tasks', where: 'id = ?', whereArgs: [id]);
    if (res.isNotEmpty) return AppTask.fromMap(res.first);
    return null;
  }

  Future<List<AppTask>> getAllTasks() async {
    Database db = await instance.database;
    var res = await db.query('Tasks');
    return res.map((t) => AppTask.fromMap(t)).toList();
  }

  // USER TASKS OPERATIONS
  Future<int> createUserTask(UserTask ut) async {
    Database db = await instance.database;
    return await db.insert('UserTasks', ut.toMap());
  }

  Future<int> updateUserTask(UserTask ut) async {
    Database db = await instance.database;
    return await db
        .update('UserTasks', ut.toMap(), where: 'id = ?', whereArgs: [ut.id]);
  }

  Future<List<UserTask>> getPendingUserTasks(int userId) async {
    Database db = await instance.database;
    var res = await db.query('UserTasks',
        where: 'user_id = ? AND status = ?', whereArgs: [userId, 'pending']);
    List<UserTask> combined = [];
    for (var r in res) {
      var appTask = await getTask(r['task_id'] as int);
      combined.add(UserTask.fromMap(r, appTask: appTask));
    }
    return combined;
  }

  Future<int> deleteUserTask(int id) async {
    Database db = await instance.database;
    return await db.delete('UserTasks', where: 'id = ?', whereArgs: [id]);
  }

  // ANALYTICS OPERATIONS
  Future<int> getCompletedTaskCount(int userId) async {
    Database db = await instance.database;
    var res = await db.rawQuery(
      'SELECT COUNT(*) as cnt FROM UserTasks WHERE user_id = ? AND status = ?',
      [userId, 'completed'],
    );
    return res.first['cnt'] as int? ?? 0;
  }

  Future<int> getTotalFocusMinutes(int userId) async {
    Database db = await instance.database;
    var res = await db.rawQuery(
      'SELECT COALESCE(SUM(time_spent), 0) as total FROM UserTasks WHERE user_id = ? AND status = ?',
      [userId, 'completed'],
    );
    return res.first['total'] as int? ?? 0;
  }

  Future<int> getTotalXpEarned(int userId) async {
    Database db = await instance.database;
    var res = await db.rawQuery(
      'SELECT COALESCE(SUM(xp_earned), 0) as total FROM UserTasks WHERE user_id = ? AND status = ?',
      [userId, 'completed'],
    );
    return res.first['total'] as int? ?? 0;
  }
}
