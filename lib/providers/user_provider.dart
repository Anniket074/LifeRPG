import 'package:flutter/material.dart';
import '../models/models.dart';
import '../data/database_helper.dart';
import '../core/constants.dart';
import 'package:shared_preferences/shared_preferences.dart';

class UserProvider extends ChangeNotifier {
  User? _user;
  String _careerTitle = "Novice";
  String? _geminiApiKey;
  String? _email;
  bool _notificationsEnabled = false;
  bool _taskReminders = false;
  TimeOfDay _reminderTime = const TimeOfDay(hour: 9, minute: 0);
  bool _isLoaded = false;

  User? get user => _user;
  String get careerTitle => _careerTitle;
  int get level => _user?.level ?? 1;
  String? get geminiApiKey => _geminiApiKey;
  String? get email => _email;
  bool get notificationsEnabled => _notificationsEnabled;
  bool get taskReminders => _taskReminders;
  TimeOfDay get reminderTime => _reminderTime;
  bool get isLoaded => _isLoaded;

  // XP needed for the NEXT level
  int get xpForNextLevel => AppConstants.xpRequiredForLevel(level);

  // Progress towards the next level (0.0 to 1.0)
  double get xpProgress {
    if (_user == null) return 0.0;
    int required = xpForNextLevel;
    return required > 0 ? (_user!.currentXp / required).clamp(0.0, 1.0) : 0.0;
  }

  // Returns formatted string like "320 / 500 XP"
  String get xpStatusString {
    if (_user == null) return "0 / 100 XP";
    return "${_user!.currentXp} / $xpForNextLevel XP";
  }

  final db = DatabaseHelper.instance;

  Future<void> loadUser() async {
    _user = await db.getUser();
    final prefs = await SharedPreferences.getInstance();
    _geminiApiKey = prefs.getString('gemini_api_key');
    _email = prefs.getString('email');
    _notificationsEnabled = prefs.getBool('notifications_enabled') ?? false;
    _taskReminders = prefs.getBool('task_reminders') ?? false;
    
    final reminderHour = prefs.getInt('reminder_hour');
    final reminderMinute = prefs.getInt('reminder_minute');
    if (reminderHour != null && reminderMinute != null) {
      _reminderTime = TimeOfDay(hour: reminderHour, minute: reminderMinute);
    }
    
    if (_user != null) {
      await _updateCareerTitle();
      _checkAndUpdateStreak();
    }
    _isLoaded = true;
    notifyListeners();
  }

  Future<void> saveGeminiApiKey(String key) async {
    final prefs = await SharedPreferences.getInstance();
    if (key.trim().isEmpty) {
      await prefs.remove('gemini_api_key');
      _geminiApiKey = null;
    } else {
      await prefs.setString('gemini_api_key', key.trim());
      _geminiApiKey = key.trim();
    }
    notifyListeners();
  }

  Future<void> updateProfile(String name, String emailStr) async {
    if (_user != null) {
      _user = _user!.copyWith(name: name.trim());
      await db.updateUser(_user!);
    }
    
    final prefs = await SharedPreferences.getInstance();
    if (emailStr.trim().isEmpty) {
      await prefs.remove('email');
      _email = null;
    } else {
      await prefs.setString('email', emailStr.trim());
      _email = emailStr.trim();
    }
    notifyListeners();
  }

  Future<void> updateNotificationSettings(bool enabled, bool taskReminders, TimeOfDay time) async {
    _notificationsEnabled = enabled;
    _taskReminders = taskReminders;
    _reminderTime = time;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('notifications_enabled', enabled);
    await prefs.setBool('task_reminders', taskReminders);
    await prefs.setInt('reminder_hour', time.hour);
    await prefs.setInt('reminder_minute', time.minute);

    // Note: The actual scheduling will be called from the UI or a helper 
    // to avoid coupling the provider directly to the NotificationService 
    // unless we import it. Since this is an MVP, we'll let the UI call the service 
    // right after this provider method, OR we can import it here.
    
    notifyListeners();
  }

  Future<void> createUser(String name, int careerId) async {
    final newUser = User(
      id: null, // SQLite autoincrement handles this
      name: name,
      careerId: careerId,
      level: 1,
      currentXp: 0,
      streakDays: 1,
      lastActive: DateTime.now().toIso8601String(),
    );
    await db.createUser(newUser);
    await loadUser();
  }

  Future<void> addXP(int gainedXp) async {
    if (_user == null) return;

    int newXp = _user!.currentXp + gainedXp;
    int currentLevel = _user!.level;
    int xpRequired = AppConstants.xpRequiredForLevel(currentLevel);

    // Level up logic
    while (newXp >= xpRequired) {
      newXp -= xpRequired;
      currentLevel++;
      xpRequired = AppConstants.xpRequiredForLevel(currentLevel);
    }

    _user = _user!.copyWith(currentXp: newXp, level: currentLevel);
    await db.updateUser(_user!);
    await _updateCareerTitle();
    notifyListeners();
  }

  Future<void> _updateCareerTitle() async {
    if (_user == null) return;
    _careerTitle = await db.getCareerTitle(_user!.careerId, _user!.level);
  }

  /// Wipes all stored data (DB + prefs) and resets in-memory state.
  Future<void> resetApp() async {
    // Clear database
    await db.clearDatabase();

    // Clear shared preferences
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();

    // Reset in-memory state
    _user = null;
    _careerTitle = 'Novice';
    _geminiApiKey = null;
    _email = null;
    _notificationsEnabled = false;
    _taskReminders = false;
    _reminderTime = const TimeOfDay(hour: 9, minute: 0);

    notifyListeners();
  }

  void _checkAndUpdateStreak() async {
    if (_user == null) return;

    DateTime lastActive = DateTime.parse(_user!.lastActive);
    DateTime now = DateTime.now();

    int daysDifference = now.difference(lastActive).inDays;

    int newStreak = _user!.streakDays;
    if (daysDifference == 1) {
      newStreak += 1;
    } else if (daysDifference > 1) {
      newStreak = 1; // reset streak if missed a day
    }

    if (daysDifference >= 1) {
      _user = _user!
          .copyWith(streakDays: newStreak, lastActive: now.toIso8601String());
      await db.updateUser(_user!);
      notifyListeners();
    }
  }
}
