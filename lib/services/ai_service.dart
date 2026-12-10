import 'dart:convert';
import 'package:google_generative_ai/google_generative_ai.dart';
import '../models/models.dart';
import 'package:http/http.dart' as http;

class AIService {
  static Future<List<AppTask>> generateTasks({
    required String apiKey,
    required String careerTitle,
    required int level,
    int count = 3,
    String? type,
  }) async {
    if (apiKey.isEmpty) throw Exception("API Key is empty");

    final model = GenerativeModel(
      model: 'gemini-flash-latest',
      apiKey: apiKey,
    );

    final typePrompt = type != null && type.isNotEmpty
        ? 'The type MUST be exactly "$type" and tasks should fit this category.'
        : 'The type should be a short one-word category like "Code", "Study", "Fitness", "Design", "Writing", etc.';

    final prompt = """
You are an AI Quest Master in a gamified productivity app called LifeRPG.
The user is currently playing as a '$careerTitle' and is at Level $level.
Generate $count distinct, actionable real-world tasks (quests) that are suitable for this career and level.
The difficulty should range between 1.0 (Low Priority) and 2.0 (High Priority).
The estimatedTime should be in minutes, typically between 15 and 120.
The baseXp should be roughly 50 * difficulty.
$typePrompt

Respond ONLY with a valid JSON array of objects. No markdown formatting, no code blocks, just raw JSON.
Example JSON structure:
[
  {
    "title": "Refactor Login Module",
    "type": "Code",
    "difficulty": 1.5,
    "estimated_time": 60,
    "base_xp": 75
  }
]
""";

    try {
      final content = [Content.text(prompt)];
      final response = await model.generateContent(content);
      
      String text = response.text ?? "[]";
      // Clean up markdown if the model still returns it
      text = text.replaceAll('```json', '').replaceAll('```', '').trim();
      
      final List<dynamic> jsonList = jsonDecode(text);
      
      return jsonList.map((map) {
        return AppTask(
          title: map['title'] ?? 'Generated Quest',
          type: map['type'] ?? 'Task',
          difficulty: (map['difficulty'] as num?)?.toDouble() ?? 1.0,
          estimatedTime: (map['estimated_time'] as num?)?.toInt() ?? 30,
          baseXp: (map['base_xp'] as num?)?.toInt() ?? 50,
        );
      }).toList();
      
    } catch (e) {
      String availableModelsMsg = "";
      try {
        final url = Uri.parse('https://generativelanguage.googleapis.com/v1beta/models?key=$apiKey');
        final response = await http.get(url);
        if (response.statusCode == 200) {
          final data = jsonDecode(response.body);
          final models = (data['models'] as List).map((m) => m['name']).toList();
          availableModelsMsg = "\nAvailable models: $models";
          print("AVAILABLE MODELS: $models");
        }
      } catch (_) {}
      
      throw Exception("Failed to generate AI tasks: $e$availableModelsMsg");
    }
  }
}
