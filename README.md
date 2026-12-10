# LifeRPG

A gamified productivity app built with Flutter: real-world tasks become quests that award XP, level up a career path and unlock badges.

![LifeRPG home screen showing level, XP progress and today's quests](screenshots/01_home.png)

## Features

- Career paths with level titles and progression
- Quests with difficulty, XP reward and estimated time
- Optional AI quest generation using your own Google Gemini API key
- Focus timer and focus dashboard
- Badges, battles, leaderboard and profile
- Local-first storage with SQLite
- Timezone-aware daily reminders (exact alarms on Android)
- Runs on Android, Windows and web

## Architecture

```
lib/data/database_helper.dart   singleton database layer, schema and migrations
lib/models/models.dart          typed models
lib/providers/                  Provider state (user, tasks)
lib/services/ai_service.dart    Gemini call with a strict JSON response contract
lib/services/notification_service.dart  timezone scheduling
lib/ui/screens/                 14 screens
lib/ui/widgets/                 shared widgets
```

The SQLite schema uses six tables (Careers, CareerLevels, Users, Tasks, UserTasks, Sessions) with foreign keys between them. State is held in `ChangeNotifier` providers and the UI never queries the database directly.

## Run

```bash
flutter pub get
flutter run
```

## Stack

Flutter, Dart, Provider, sqflite, path_provider, shared_preferences, google_generative_ai, flutter_local_notifications, timezone.

## Notes

No API keys are stored in this repository. The Gemini key is entered by the user in Settings and saved locally on the device.
