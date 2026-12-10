import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/task_provider.dart';
import '../../providers/user_provider.dart';
import '../../core/theme.dart';

class AddTaskScreen extends StatefulWidget {
  const AddTaskScreen({Key? key}) : super(key: key);

  @override
  _AddTaskScreenState createState() => _AddTaskScreenState();
}

class _AddTaskScreenState extends State<AddTaskScreen> {
  final _titleController = TextEditingController();
  final _aiTypeController = TextEditingController();
  String _selectedType = 'Daily';
  double _difficulty = 1.0;
  double _estimatedTime = 25.0;

  bool _isAiMode = false;
  double _aiQuestCount = 3.0;
  bool _isGenerating = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('New Quest')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 32.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Toggle for Mode
            Center(
              child: SegmentedButton<bool>(
                segments: const [
                  ButtonSegment(value: false, label: Text('Manual')),
                  ButtonSegment(value: true, label: Text('Generate with AI')),
                ],
                selected: {_isAiMode},
                onSelectionChanged: (Set<bool> newSelection) {
                  setState(() => _isAiMode = newSelection.first);
                },
                style: SegmentedButton.styleFrom(
                  selectedBackgroundColor: AppTheme.primaryContainer,
                  selectedForegroundColor: AppTheme.onPrimary,
                ),
              ),
            ),
            const SizedBox(height: 32),

            if (!_isAiMode) ...[
              Text('Quest Title', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 12),
              TextField(
                controller: _titleController,
                style: Theme.of(context).textTheme.bodyLarge,
                decoration: InputDecoration(
                  filled: true,
                  fillColor: AppTheme.surfaceContainerHighest,
                  enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide(
                          color: AppTheme.outlineVariant.withOpacity(0.2))),
                  focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: const BorderSide(color: AppTheme.primary)),
                ),
              ),
              const SizedBox(height: 32),
              Text('Type', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _selectedType,
                decoration: InputDecoration(
                  filled: true,
                  fillColor: AppTheme.surfaceContainerHighest,
                  enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide(
                          color: AppTheme.outlineVariant.withOpacity(0.2))),
                  focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: const BorderSide(color: AppTheme.primary)),
                ),
                dropdownColor: AppTheme.surfaceContainerHigh,
                items: ['Daily', 'Progress', 'Milestone']
                    .map((t) => DropdownMenuItem(
                        value: t,
                        child: Text(t,
                            style: Theme.of(context).textTheme.bodyLarge)))
                    .toList(),
                onChanged: (val) {
                  if (val != null) setState(() => _selectedType = val);
                },
              ),
              const SizedBox(height: 32),
              Text('Difficulty: ${_difficulty.toInt()}',
                  style: Theme.of(context).textTheme.titleMedium),
              Slider(
                value: _difficulty,
                min: 1,
                max: 5,
                divisions: 4,
                label: _difficulty.toInt().toString(),
                activeColor: AppTheme.primary,
                inactiveColor: AppTheme.surfaceContainerHighest,
                onChanged: (val) => setState(() => _difficulty = val),
              ),
              const SizedBox(height: 32),
              Text('Estimated Time (min): ${_estimatedTime.toInt()}',
                  style: Theme.of(context).textTheme.titleMedium),
              Slider(
                value: _estimatedTime,
                min: 5,
                max: 120,
                divisions: 23,
                label: _estimatedTime.toInt().toString(),
                activeColor: AppTheme.secondary,
                inactiveColor: AppTheme.surfaceContainerHighest,
                onChanged: (val) => setState(() => _estimatedTime = val),
              ),
              const SizedBox(height: 64),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () async {
                    if (_titleController.text.trim().isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                            content: Text('Please enter a quest title')),
                      );
                      return;
                    }
                    final userId = context.read<UserProvider>().user?.id;
                    if (userId == null) return;

                    final baseXp = (_estimatedTime * _difficulty * 2).toInt();

                    await context.read<TaskProvider>().createNewTask(
                          userId: userId,
                          title: _titleController.text.trim(),
                          type: _selectedType,
                          difficulty: _difficulty,
                          estimatedTime: _estimatedTime.toInt(),
                          baseXp: baseXp,
                        );

                    Navigator.pop(context);
                  },
                  child: const Text('Add Quest'),
                ),
              )
            ] else ...[
              Text('How many quests?', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 12),
              Slider(
                value: _aiQuestCount,
                min: 1,
                max: 5,
                divisions: 4,
                label: _aiQuestCount.toInt().toString(),
                activeColor: AppTheme.primary,
                inactiveColor: AppTheme.surfaceContainerHighest,
                onChanged: (val) => setState(() => _aiQuestCount = val),
              ),
              const SizedBox(height: 32),
              Text('Quest Theme / Type (Optional)', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 12),
              TextField(
                controller: _aiTypeController,
                style: Theme.of(context).textTheme.bodyLarge,
                decoration: InputDecoration(
                  hintText: 'e.g. Coding, Fitness, Study...',
                  filled: true,
                  fillColor: AppTheme.surfaceContainerHighest,
                  enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide(
                          color: AppTheme.outlineVariant.withOpacity(0.2))),
                  focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: const BorderSide(color: AppTheme.primary)),
                ),
              ),
              const SizedBox(height: 64),
              SizedBox(
                width: double.infinity,
                child: _isGenerating
                  ? const Center(child: CircularProgressIndicator())
                  : ElevatedButton.icon(
                      onPressed: () async {
                        final userProvider = context.read<UserProvider>();
                        final apiKey = userProvider.geminiApiKey;
                        if (apiKey == null || apiKey.isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Please configure your Gemini API Key in Settings first.')),
                          );
                          return;
                        }
                        final userId = userProvider.user?.id;
                        if (userId == null) return;
                        
                        setState(() => _isGenerating = true);
                        try {
                          await context.read<TaskProvider>().generateAndAddAITasks(
                            userId: userId,
                            apiKey: apiKey,
                            careerTitle: userProvider.careerTitle,
                            level: userProvider.level,
                            count: _aiQuestCount.toInt(),
                            type: _aiTypeController.text.trim(),
                          );
                          if (mounted) Navigator.pop(context);
                        } catch (e) {
                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Failed to generate tasks: $e')),
                            );
                            setState(() => _isGenerating = false);
                          }
                        }
                      },
                      icon: const Icon(Icons.auto_awesome),
                      label: const Text('Generate Quests'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primary,
                        foregroundColor: AppTheme.onPrimary,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                    ),
              )
            ],
          ],
        ),
      ),
    );
  }
}
